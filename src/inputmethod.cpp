/*
    SPDX-FileCopyrightText: 2021 Aleix Pol Gonzalez <aleixpol@kde.org>

    SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL
*/

#include "inputmethod_p.h"
#include "logging.h"

#include <QDateTime>
#include <QDebug>
#include <QGuiApplication>
#include <QHash>
#include <QInputMethod>
#include <QKeyEvent>
#include <QStandardPaths>

#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <wayland-client-protocol.h>

InputMethod::InputMethod()
    : QWaylandClientExtensionTemplate<InputMethod>(1)
{
    // A kwin_wayland restart drops the connection; without this the keyboard
    // lingers and leaves a dead keys entry in the tray beside the new one.
    connect(
        this,
        &InputMethod::activeChanged,
        this,
        [this]() {
            if (!isActive()) {
                qCDebug(PlasmaKeyboard) << "Connection to the Wayland compositor has been lost; exiting Shuffle Keyboard.";
                QCoreApplication::quit();
            }
        },
        Qt::QueuedConnection);

    // This object lives until the process ends, past the application and its
    // connection to the compositor. A context still held is let go while the
    // connection is there to be told.
    connect(qGuiApp, &QObject::destroyed, this, [this]() {
        m_current.reset();
    });
}

InputMethod::~InputMethod() = default;

void InputMethod::zwp_input_method_v1_activate(struct ::zwp_input_method_context_v1 *id)
{
    setCurrentContext(new InputMethodContext(id));
}

void InputMethod::zwp_input_method_v1_deactivate(struct ::zwp_input_method_context_v1 *context)
{
    Q_ASSERT(m_current->object() == context);
    setCurrentContext(nullptr);
}

void InputMethod::setCurrentContext(InputMethodContext *context)
{
    if (m_current.get() == context) {
        return;
    }
    m_current.reset(context);
    Q_EMIT activityChanged(m_current.use_count());

    if (m_current)
        Q_EMIT activate();
    else
        Q_EMIT deactivate();
}

namespace
{
/**
 * The modifier keys of the real keyboard, kept from one text field to the next.
 *
 * The compositor takes the modifiers the Keyboard sends back as the state of
 * its own keys. Shift let go before "Shift is on" has been sent back is
 * switched on again by it, and would then stay on: each side repeats the other.
 * So a modifier whose last key was let go is sent back as off until the
 * compositor is known to have heard so. It hears nothing from a field already
 * left, and then the next field tells it. Any other modifier is believed, since
 * its key may have gone down where it wasn't seen.
 */
class RealModifiers
{
public:
    void key(uint32_t key, quint32 turnsOn, bool down)
    {
        if (down) {
            m_held.insert(key, turnsOn);
            m_letGo &= ~turnsOn;
            return;
        }
        // Its press may have come before the field.
        m_held.remove(key);
        for (const quint32 held : std::as_const(m_held)) {
            turnsOn &= ~held;
        }
        m_letGo |= turnsOn;
    }

    quint32 believed(quint32 depressed)
    {
        // Let go where it wasn't seen.
        m_held.removeIf([depressed](const auto &held) {
            return !(held.value() & depressed);
        });
        return depressed & ~m_letGo;
    }

    /// Asks the compositor to answer once it has heard all that was sent.
    void sentBack()
    {
        auto *wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
        if (!m_letGo || !wayland) {
            return;
        }
        static constexpr wl_callback_listener listener = {.done = heard};
        wl_callback_add_listener(wl_display_sync(wayland->display()), &listener, reinterpret_cast<void *>(++m_asked));
    }

    /// An answer still to come says nothing of what a field left has sent.
    void fieldLeft()
    {
        ++m_asked;
    }

private:
    static void heard(void *asked, wl_callback *callback, uint32_t);

    /// The keys seen to go down and not yet up, with what each turns on.
    QHash<uint32_t, quint32> m_held;
    /// Let go, and the compositor may not have heard so.
    quint32 m_letGo = 0;
    quintptr m_asked = 0;
};
Q_GLOBAL_STATIC(RealModifiers, realModifiers)

void RealModifiers::heard(void *asked, wl_callback *callback, uint32_t)
{
    wl_callback_destroy(callback);
    if (realModifiers.exists() && realModifiers->m_asked == reinterpret_cast<quintptr>(asked)) {
        realModifiers->m_letGo = 0;
    }
}
}

InputMethodContext::InputMethodContext(struct ::zwp_input_method_context_v1 *id)
    : QtWayland::zwp_input_method_context_v1(id)
{
}

InputMethodContext::~InputMethodContext()
{
    // Events already on their way must not reach this object once it is gone.
    destroy();
}

void InputMethodContext::zwp_input_method_context_v1_reset()
{
    Q_EMIT reset();
}

void InputMethodContext::zwp_input_method_context_v1_commit_state(uint32_t serial)
{
    m_latestSerial = serial;
    Q_EMIT receivedCommit();
}

void InputMethodContext::zwp_input_method_context_v1_content_type(uint32_t hint, uint32_t purpose)
{
    m_contentHint = InputPlugin::ContentHint(hint);
    m_contentPurpose = InputPlugin::ContentPurpose(purpose);
    Q_EMIT contentTypeChanged();
}

void InputMethodContext::zwp_input_method_context_v1_preferred_language(const QString &language)
{
    Q_EMIT preferredLanguageChanged(language);
}

void InputMethodContext::zwp_input_method_context_v1_surrounding_text(const QString &text, uint32_t cursor, uint32_t anchor)
{
    m_text = text;
    m_cursor = cursor;
    m_anchor = anchor;
    Q_EMIT surroundingTextChanged(text, cursor, anchor);
}

void InputMethodContext::zwp_input_method_context_v1_invoke_action(uint32_t button, uint32_t index)
{
}

std::shared_ptr<Keyboard> InputMethodContext::keyboard()
{
    if (auto existing = m_keyboard.lock()) {
        return existing;
    }

    auto wlKeyboard = grab_keyboard();
    auto keyboard = std::make_shared<Keyboard>(wlKeyboard, this);
    m_keyboard = keyboard;
    return keyboard;
}

Keyboard::Keyboard(::wl_keyboard *keyboard, InputMethodContext *parent)
    : wl_keyboard(keyboard)
    , m_parent(parent)
{
    mXkbContext.reset(xkb_context_new(XKB_CONTEXT_NO_FLAGS));
}

Keyboard::~Keyboard()
{
    if (realModifiers.exists()) {
        realModifiers->fieldLeft();
    }
    // As above, but on this side only: release() needs a version the grabbed
    // keyboard does not reliably report.
    wl_keyboard_destroy(object());
}

std::optional<quint32> Keyboard::keycodeForKeysym(xkb_keysym_t keysym) const
{
    if (!mXkbKeymap) {
        return std::nullopt;
    }

    const xkb_keycode_t minimum = xkb_keymap_min_keycode(mXkbKeymap.get());
    const xkb_keycode_t maximum = xkb_keymap_max_keycode(mXkbKeymap.get());
    for (xkb_keycode_t code = minimum; code <= maximum; ++code) {
        const xkb_layout_index_t layouts = xkb_keymap_num_layouts_for_key(mXkbKeymap.get(), code);
        for (xkb_layout_index_t layout = 0; layout < layouts; ++layout) {
            const xkb_level_index_t levels = xkb_keymap_num_levels_for_key(mXkbKeymap.get(), code, layout);
            for (xkb_level_index_t level = 0; level < levels; ++level) {
                const xkb_keysym_t *symbols = nullptr;
                const int count = xkb_keymap_key_get_syms_by_level(mXkbKeymap.get(), code, layout, level, &symbols);
                for (int index = 0; index < count; ++index) {
                    if (symbols[index] == keysym && code >= 8) {
                        return code - 8;
                    }
                }
            }
        }
    }
    return std::nullopt;
}

quint32 Keyboard::modifierMask(const char *name) const
{
    if (!mXkbKeymap) {
        return 0;
    }
    const xkb_mod_index_t index = xkb_keymap_mod_get_index(mXkbKeymap.get(), name);
    return index == XKB_MOD_INVALID || index >= 32 ? 0 : quint32(1) << index;
}

quint32 Keyboard::depressedModifiers() const
{
    return m_depressedModifiers;
}

quint32 Keyboard::latchedModifiers() const
{
    return m_latchedModifiers;
}

quint32 Keyboard::lockedModifiers() const
{
    return m_lockedModifiers;
}

quint32 Keyboard::currentLayout() const
{
    return m_currentLayout;
}

void Keyboard::keyboard_keymap(uint32_t format, int32_t fd, uint32_t size)
{
    mKeymapFormat = format;
    if (format != WL_KEYBOARD_KEYMAP_FORMAT_XKB_V1) {
        close(fd);
        return;
    }

    char *map_str = static_cast<char *>(mmap(nullptr, size, PROT_READ, MAP_PRIVATE, fd, 0));
    if (map_str == MAP_FAILED) {
        close(fd);
        return;
    }

    mXkbKeymap.reset(xkb_keymap_new_from_string(mXkbContext.get(), map_str, XKB_KEYMAP_FORMAT_TEXT_V1, XKB_KEYMAP_COMPILE_NO_FLAGS));
    QXkbCommon::verifyHasLatinLayout(mXkbKeymap.get());

    munmap(map_str, size);
    close(fd);

    if (mXkbKeymap)
        mXkbState.reset(xkb_state_new(mXkbKeymap.get()));
    else
        mXkbState.reset(nullptr);
}

void Keyboard::keyboard_key(uint32_t serial, uint32_t time, uint32_t key, uint32_t state)
{
    // Store the serial and time from the compositor so they can be used later
    // by InputPlugin::key() for synthetic key event forwarding.
    m_parent->m_lastKeyboardSerial = serial;
    m_parent->m_lastKeyboardTime = time;

    auto code = key + 8; // map to wl_keyboard::keymap_format::keymap_format_xkb_v1

    xkb_keysym_t sym = xkb_state_key_get_one_sym(mXkbState.get(), code);

    auto modifiers = QXkbCommon::modifiers(mXkbState.get());
    int qtkey = QXkbCommon::keysymToQtKey(sym, modifiers, mXkbState.get(), code);
    QString text = QXkbCommon::lookupString(mXkbState.get(), code);

    // wl_keyboard::key_state: 0 = released, 1 = pressed, 2 = repeated (since v10).
    // Repeated is semantically a press with auto-repeat.
    if (state != 2) {
        if (const quint32 turnsOn = modifiersOf(key)) {
            realModifiers()->key(key, turnsOn, state == 1);
        }
    }
    const bool isRepeat = (state == 2);
    QEvent::Type type = (state == 0) ? QEvent::KeyRelease : QEvent::KeyPress;

    QKeyEvent keyEvent(type, qtkey, modifiers, key, sym, 0, text, isRepeat);
    keyEvent.setAccepted(false);

    if (type == QEvent::KeyPress) {
        Q_EMIT keyPressed(&keyEvent);
    } else {
        Q_EMIT keyReleased(&keyEvent);
    }

    if (!keyEvent.isAccepted()) {
        m_parent->key(serial, time, key, state);
    }
}

quint32 Keyboard::modifiersOf(uint32_t key) const
{
    if (!mXkbKeymap) {
        return 0;
    }
    const QXkbCommon::ScopedXKBState state(xkb_state_new(mXkbKeymap.get()));
    xkb_state_update_mask(state.get(), 0, 0, 0, 0, 0, m_currentLayout);
    xkb_state_update_key(state.get(), key + 8, XKB_KEY_DOWN);
    return xkb_state_serialize_mods(state.get(), XKB_STATE_MODS_DEPRESSED);
}

void Keyboard::keyboard_modifiers(uint32_t serial, uint32_t mods_depressed, uint32_t mods_latched, uint32_t mods_locked, uint32_t group)
{
    mods_depressed = realModifiers()->believed(mods_depressed);

    m_depressedModifiers = mods_depressed;
    m_latchedModifiers = mods_latched;
    m_lockedModifiers = mods_locked;
    m_currentLayout = group;
    xkb_state_update_mask(mXkbState.get(), mods_depressed, mods_latched, mods_locked, 0, 0, group);

    // currently not filterable
    m_parent->modifiers(serial, mods_depressed, mods_latched, mods_locked, group);
    realModifiers()->sentBack();
}

#include "moc_inputmethod_p.cpp"
