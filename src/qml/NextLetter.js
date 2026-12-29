// SPDX-FileCopyrightText: 2026 Shuffle Project
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

// Written by nextletter/make.py; not edited by hand. How likely each English
// letter is after the two before it, as steps of the natural logarithm: one
// character for each of 26 letters, for each pair before it.
.pragma library

const STEP = 0.16;

// a to z as 1 to 26; anything else, or nothing, as 0.
function place(ch) {
    const at = ch ? ch.toLowerCase().charCodeAt(0) - 96 : 0;
    return at >= 1 && at <= 26 ? at : 0;
}
// How much likelier one letter is than another after these characters: the
// natural logarithm of how many times.
function likelier(before, letter, than) {
    const last = place(before[before.length - 1]);
    const start = (last ? place(before[before.length - 2]) : 0) * 702 + last * 26 - 1;
    return (TABLE.charCodeAt(start + place(than)) - TABLE.charCodeAt(start + place(letter))) * STEP;
}

const TABLE =
    "264677;45CB95:76F822=@4T>[[646[67IB[Y16+[6[612>B<[I[3[[['[[[:[[7[[3[[2[[0[[[4[.[[[9[[0;[[6[['[[4[[;[[[[[" +
    "0[[[*[[[+[[[[[.[[4[[:[D[L[3RB8[=M[<Q[05-[J<@8FS/[,;[-[[[/[[[0[[9[[+[[/[[8[[[[[1[[[/[[S0[[4[U,[[+[[6[[[[[" +
    "*[[[*[[[.[[[[[/[[[[[7[[[J[[ZT<[7D[M[[=1'[[[>2.[O[T[[.[[[1[[[E[[[[[+[[[[[)[[[[[[[[[/[[[,[[Z[&[[[[S[[[[[N[" +
    "-[[[-[[[+[[K[[+[[[[[8[[[<[,[[[/[[[.[[[[[.[[2[[2[[[4[2[ZO,[T[7[[[[Q&[[[[V<[[[[[J38B[*[<Y[[>I.[5[3K6476IY[" +
    "-[[[/[[@9[[1[[1[[*W[5[[[T[[[[[[[[[[[[[[[[[[[[[#[[[[[2[[R%[[J4[[[[[2[[[[[6[[[[[1[:[/[[/2[H>;H04K[[1/[A[D[" +
    "6[[[6[['7[[[[[-[[5[[>[;[R[[[YF[[I[Z[[HH&[/[</;[[[[[[.[[[([[[+[[[[[1[[[[[?[[[[[,[[[.[[,,[[[[[/[[:[[[[[[[[" +
    "@[:[>O[K,[[/[[K8O[[<J.[*W[:[[[-[[[?[[[X[%[[[RX[[[[[[0XTR%WUR4[[=UNIV[OONHP@[;8264677;45CB95:76F822=@4T>[" +
    "[876T>9P6[=28.R9[02/>:>L9LD<[O2[[C4[[&[[0[[>5[>[[[F[BT/[/[[.7[1C[[G[4:[,@[[[9[8JJ0-:QI0C[>1B:[RE<R?1L[.[" +
    ":R>6>DGLCTQ*56PCK43+W@GBD[H[[[1([[H[[D[L<[[3[*O[[[[[.[[Q'[:H0[[WJ?8[[1G[?[[[[[+G[T+Q[Y2[[JGJ+[[BK9?[G[G[" +
    "[[[.C[H[[[[47'W[[066[I[[[I,ZUS*YWTH[[SVP-X[QQP,[Y[X[E[[[%6[L-[[L[=[[[[;[[[[[[[:WBK99R[5[2'6Q8G[<85<Q7[N[" +
    "47[@([[[-[[M<[32[X;K5[[[G[@[/*:[5M9[:H[2<[E[70KNJ?3WLGHDP@NOG[HA=6@D[%A?3D?VM[4[[[3[[@:[Q>H[9'[>40[[[[[[" +
    "NXSQJVUQN[[QTNNU[NNN#YW[V[6F9//G;[3[:66;>DZ16/[CZ[6[8[>[0[[42[6GF[5@[[-,4[[[;[K[9[+S[1)[YDHKB[[?C06[[[I[" +
    "UL@9UM*[T[[4W0[T[=-,[[[A[[9[[[&[[[.[[[[[/[[[[[[[[[<[)9[?9,[E2[4:[3A[[V<[[[[[@[2[2X+G[D+[[I[UD0HVV4BE5BO[" +
    "WV[X/:[[-[[7AJ>[[['8[[[[[[-[[[([[[+[[9[WR[[XXWQXI[6<264677;45CB95:76F822=@4T>[[0/3[[CMA[?2V0[V[.7-[WM[I[" +
    "8Q[[&[[[5L[7W[0[[>?MC[[[1[2[:W-[[05[88[[,[B7M17[[[=[:ZZA1NCK1X[@CG:[[>=Z&FI[6[5[6904474[[1[5[[L070[[C[9[" +
    "0[[[.2[[0[[8[T,[[2L63[[[A[2H[M,S?-2[[6D;3[[07B7[[[D[0J[W/T[[5[[MJM&[[EN<B[J[J[:CB4HUE[[[[*Q,?[[7>+[S[[[[" +
    "F[[[#[[[[[[[[[?[[[[[@[[[[[@PPX(=J=,[[;O.D[[R4UTVA[@[8[[X%[[[0[[S[[;[[[[[9[[[0[9E[[6L[[$[[SCP<=[BEWA[[[D[" +
    "9R300>-J7F>?N:3JFG4/A@HJ<[7N[-[U[[A[[;=95Y[3D2*98;8[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[" +
    ".[YT-[[[,[[YXW*[[UPP6[[[S[L[<[&Z[J7[[WW[0N[[I/5[Z[[[/[T[*2[>1[[8XX6[[3/IJ[R[J[VYIXVNT[7[N@X>[V[20%[[[[>H" +
    "6[[[)[[['[[[[[9[[T[[O[[[H[-MUI+@[/.[H?U61U[<>S[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[GF[:)L[X<[[E@I3U[5(@[[L[[[" +
    "*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[@>RT[[[Z[H02.[2[.2/3H[[J[5B[L([[N8<[.H[3[[5:=3S[[7[" +
    "/[V[+[[K7[T@[[*[[H[M-[[[Y[6VV=-J?G0TY<?C([[:9V;BE[;[7[H/5A[[1[[5A2[3[.-JT[[[F[0[[[.2[[0[[8[T,[[2L63[[[A[" +
    "2H[M,S?-2[[6D;3[[07B7[[[D[*R[[+D[[.[[C7K3[[>GX5[J[R[4GW3/AY[[[[8C103[24/[5[[[[0XTR+WURF[[QUN+V[OON*ZW[V[" +
    "CJ[[+W>10[[0[.8[[J4[[J?[4[+[[R+X[[/[[M[[.[[[[X1[[[E[.:[Q+A[Z/[[H8E12[8:L6[[[9[:S401?.J/F?@O;4KGH50A@HK=[" +
    "@KPT[LKRN[[4+)BHQ9G>-<JH[Y0J[[-[[?5[[1NY03[.=69[Y[@[[[[[[[[[[[[[[[[[[[[[#[[[[[.[[V*[[[+[[ZYX/[[VRR3[[[=[" +
    ":P?Q3GL76[IDDL9<SW6&9[G[I[4[[[,B[N([[2[E:[[D5Y3[[[Z[VYLMFNT[C[[*1AK6[*05[[[[[[2[[[&[[[.[[[[Z5[[PZZK[[[D[" +
    "-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[BAZC4G[T&[[A<E/Q[L6<[[H[[[*RMK*POL4[W7NHBP[IIHBI9[41" +
    "264677;45CB95:76F822=@4T>[[;BVP[G[9[[7:.[B[-432I@[+P*E[P.[[Q;@[2K[/[[9>A7V[[/[6[>[1[[,9[<,[[0[F2Q5;[[[A[" +
    "5[[R)[U[-[[.TX;[[/A[PWZ[B[1A5/7:>[OI[5?1S7L-08I>XR[X.[[[;?[[=[[E[[5[[?YC%[[[N[=[[[%[VD1[[M/RK[[GNZN[[[[[" +
    "6S[[2[[[>[[WSV$[[NWE?[T[S[5G8463<[[[[>C,@[[7*6P<[D[V6[YW0[[WL[[WZT'[[TTT+[[[[[CSS[&@M@/[[>R1G[[U7WWYD[B[" +
    "A[[N*T[[8[YI[[@[[[WTU[[[&[9R[[9X[[&[[[O[8I[OQ[+[[[P[M[GC#RA[<YRS[NG[Z[HCTS[[P[C[;Y3UB[5[[:5+3?[<H>/I.E[?" +
    ")L[[/[[A7[[3Q[25[0@8<[[[B[OXTRKWURO[[RUNOV[OON#ZW[V[,[XS'[[[0[[XWV2[[TOO;Z[[;[I[:[=V[*E[XSA[)K[[E.<[V[X[" +
    "7[F[1I['/[[=JJ6[[:=;<[D[<X6>(U3[I[>[F/BD@<[0<3[[[[[['[[[0[[[*[[[[[;[[[[[[[[[Y['[[Z,P[@0[YP[G7[[7N[[[[[[[" +
    "3Z-S2BW>0[[DVP?+BPP/=@P=J[GF;H6L[Y+[[:9J4V[Q'A[[M[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[" +
    "[;81[F>[[[73B6[G[+./=7[[[P.A[[1[[[@M[2Y[-[[/@.;[[[9[7[CK0[[<4[:8[[0[[<G'7[[[F[A[L:1D0[*[[038@[[D=F5[5[<[" +
    "8G<.[T[Q9[602+[4[8=2[J[[[G=[[[02[[3[[3[[+[[9N2-[[[C[)[[[7[7I/[[5[K>[[-C[1[[[F[*[[[([[[0[[[Z[0[[U[LR[[[Z[" +
    "O[KXU[0[[[[DH,SF[+;0[.[[[=5[[[+[[[V[[[[[([[[[[,[[[[[P[[[+MZM/[[7[=T[[['[[[Q[O[7Q?650[[-[[-I[;=[[:5D:[[/[" +
    "00[[*[[[7[[[3<3/[[6[B[[[I[>[0/2M8I8APB[<=[H?5(DFH[IXVQCCZJCYQ[RK>3J([0BI-2I[W[/[[[-[[97[[/[[7>[0:-<[[[[[" +
    "[[[[[[[[[[[[[[[[[[[[#[[[[[5F;D,8D>2YL<;8?A[9.3L6@[1[M[9D2N[@5[STOU:6J[(+?[[[M[9I7[0F[-2[[?TB9T[87,4[8[4[" +
    "DGB;DNB[C[[628W8[*1-[2[[[[9[[[$[[[1[[[[[7[[[[[[[[[[[1G>@.G[1-[D@G57[[S+G[[[[[[2[,[3[[>4[[[[[L*A[[/@[[[Q[" +
    "CR[:'X[[9[[F8;,[[[0L[[Y[[[/WRP&UTQ9[[<SMGU[NNMG5>[96264677;45CB95:76F822=@4T>[[C1G[[F[/[[61/[[[14094[8Z[" +
    "4A[L*[[M7<[-G[2[[49=3R[[6[2[:W-[[05[88[[,[B7M17[[[=[3SS:*G<D-QV9<@2X[76S8?B[8[4E-B/[O[B[[1?7[[[+5<SB6[[[" +
    "7[[[&Q[[-[[9[I4[[=DU;[[[N[2H[M,S?-2[[6D;3[[07B7[[[D[-D[Q)M[V/[[GCF0[[>G5<[D[C[C[-6.<=[[[[:Y-T[[.:5[9[7[[" +
    "0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[/[[M,S[[-[XH[[0[[[VS-[[[3[.:[Q+A[Z/[[H8E12[8:L6[[[9[" +
    ";T62)A/L9H@AQ<6LHJ61CBJM>[[[[[U[P[N[[5X;:T[$[Z4[OM[[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[" +
    "/[[V.[[[+[[[ZY)[[WSR=[[[U[7M<N/DI43[FAAH6+PT305[D[F[M[[[$[[>=[[?[@=[[O9PR[Z[7[VYTXV[G[U[[%M>[U[407[[[[[[" +
    "2[[[&[[[.[[[[Z5[[PZZK[[[D[-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[GF[H9L[Y$[[FAI4U[Q:A[[M[[[" +
    "*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[H?J[[/[+[[5;0[G[.L3J4[[=A>K[V4[[WAE[7Q[%[[>CF<[[[5[" +
    "2[:W-[[05[88[[,[B7M17[[[=[0YZ@-MBJ3X[@BF'[[><Y>EH[>[FRY-J[[[[[[A3,<[[-2/[[[[[[3[[[15[['[[<[X0[[6P:7[[[D[" +
    "9[[[&[Q?3[[.WM<[[4:UI[[[B[@3[[7N[[<[[9[OD[[[E$[[[[[[@7FF@?A[[[[B>)=D[2=5O+[[[C0XTR+WURF[[QUN+V[OON*ZW[V[" +
    "@PPX(=J=,[[;O.D[[R4UTVA[@[,[[O+V[[4[ZJ[[1[[[XUJ[[[+[8H[[$N[[=[[VES>?[EGZC[[[G[-[CE,TC[*[TUFP/[[[5EVU[[R[" +
    "[Y[4;R[[/[Z?P/)W[>A0:78[[[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[*[[X([[[6[[[[[/[[YTTB[[[;[" +
    ">TCU7KP;:[MHHP=@W[:%=[6[M[B[Q[<T[$=[[HUU4[[EHFG[O[G[0UPT,[P[+[[185=Q[53G[[[[[[2[[[&[[[.[[[[Z5[[PZZK[[[D[" +
    "-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[ED[F7J[W:[[5&G2S[38>[[K[[[)SNL*QPL5[X8OICP[IIICJ:[52" +
    "264677;45CB95:76F822=@4T>[[>L0J[O[>[D690[2[06-F0F[FGGT[[:[[[AO[AZ[)[[GLP,[[[*[2[:W-[[05[88[[,[B7M17[[[=[" +
    "5Z[B2NDK4Y[ADG:[[%>Z?FJ[@[2[E4=Z[[6[[=52OKX'7@QT?[5[6[[[8=[[:[[9[[7[[=WA%[[[K[2H[M,S?-2[[6D;3[[07B7[[[D[" +
    "1H[U(R[Z3[[KHK+[[CL:@[H[H[OF2H=J9[[[[20*A:[9,=[P[[[Q0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[" +
    "B[XD/JY[9[N?RTCW[XMJKRT[%[2N[[$T[[C[[[KY5E[KM[I[[[M[C[>:$I7TAPHJYD>TQR59KJRUF[LU?BE[N[A[U42883[15B)[0[[[" +
    "2L[[/[[A*[[3Q[25[0@9<[[[B[NXSQJVUQN[[QTNNU[NNN#YW[V[;[UP*XX[1[ZTSR(Z[PEL2W[[N[+QAR4HN87[JEEM:=TX7(:[H[K[" +
    "N[K[(0[@;[[-[>:[[Q0RS[[[=[RJI@BK<[R[[G,0[R[*,7[[[[[[2[[[&[[[.[[[[Z5[[PZZK[[[D[4[[[@R[A@[ZQ[H$[[NP[[[[[[[" +
    "3Z-S2BW>0[[DVP?+BPP/=@P=J[1F[H9L[Y<[[:4.4/[Q)A[[M[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[" +
    "[3UTE[0[U[[,3-KX[5<-[X[[W[>=[[.[[[/W['[[M[[:JX3[[[R[0[[[,[[-/[1?[TD[[[B32[[[N[7[[4%[:[2[[8OI>[[W8P>[[[G[" +
    "X[:-[7[[[[[5[-[[[:-0A29[[[M[[[.*[[,[[7[[>[[P[24[[[2[<[[O3[E%5[[XR0B[[DK[8[[[OR2I[V.R[[,[[LHK([[CL:A[I[H[" +
    "CG>?=C@[%[J=?2:J[>98WA[O[K0XTR+WURF[[QUN+V[OON*ZW[V[Y[[[$V[V2[[T[F[[[[M[[[Z[X[>JR4.F[[0[J(L;@[[[><IIU[0[" +
    "/A[[+[[[5[[R3H<*[Y2[H[[[[[<[743='J;F:BO@@[D[72=?[[R[[[RC[[Q[[[[A[$[W[;A<1[[[[[+[[[8[[<4[[/=[F2[>./<[B[V[" +
    "U[ZXQ[[YU[[X[UV[[VVU#[[[[[4[3>*8[[1[C48Q>[[7/5Q[[[<[4K5F/8?.3XC?@[=5LE1-@[[[I[3[B[/N[,1[[C[C?[[V416[P[.G" +
    "CGAFDNA[B[[<&;VC[9,=[[[[[[3[[[%[[[-[[[[[A[[[[[[[[[H[-MUI.@[/+[H?U61U[<>S[[[[T[D[>[)S[O0[[U[[.6S[[,NQ[N[[" +
    "<;T=.A[N1[[;6?)K[F06Z[B[[['[[[*[[[:[[N[[B[[[[[?[Q[K1264677;45CB95:76F822=@4T>[[K5=[RM[J[QF.%[>[9FCQMR[L[" +
    "4A[L*[[M7<[-G[2[[49=3R[[6[2[:W-[[05[88[[,[B7M17[[[=[3SS:*G<D-QV9<@2X[76S8?B[8[4[%HPDZ[V[[FB/[V[F=P[S>UW[" +
    "0[[[.2[[0[[8[T,[[2L63[[[A[2H[M,S?-2[[6D;3[[07B7[[[D[-D[Q)M[V/[[GCF0[[>G5<[D[C[>B9:8>1[Q[E+:-5EX943S<[J[F" +
    "0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[2QH4-;I[/[?/BD3G[H=:;BE[/[.:[Q+A[Z/[[H8E12[8:L6[[[9[" +
    "9R300>-J7F>?N:3JFG4/A@HJ<[[@WS[O[.*[7GL>OS[HPF1CN[*[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[" +
    "2G=7+@@F1[B<;:2A[843;?F[6[5K:L-BG21[D??F47NR1.4[B[D[3XB[-EZ,/[[9FF2Z[6978[@[8TQUO+R[@[Q[[286[Q[2(L[J[[[[" +
    "2[[[&[[[.[[[[Z5[[PZZK[[[D[-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[<;T=.A[N1[[;6?)K[F06Z[B[[[" +
    "*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[%B9[I6[A[H=C9[D[;=0IEIWDW*C[N,[[O9>[/I[4[[6;?5T[[8[" +
    "+[;Y/[[17[:9[[.[D9O39[[[?[3SS:*G<D-QV9<@2X[76S8?B[8[S[V)2K[[[[[2X-[9[537[Y;[<['[[[<@[[=[[F[[2[[@ZD*[[[O[" +
    "+L[Q0WC16[[:H?7[[-;F0[[[H[$Q[[0[[[<[[TQT=[[LUCI[Q[Q[Y[CVEYV[[[[7U$PM[L=7[W[[[[0XTR+WURF[[QUN+V[OON*ZW[V[" +
    "@PPX(=J=,[[;O.D[[R4UTVA[@[/[XD*JY[-[N?RTCW[XMJJRT[*[0=[S(C[[2[[J:G34[:<N8[[[;[B[PL.[J[/[[[[W&[[[QL[[[[X[" +
    "JEFBN>LME[F?;%>B[7?=3B=TK[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[3H=8+AAG2[C=<;-B[944<?G[7[" +
    "=SBT/JO-4[LG8O)?VZ92<[J[L[3XB[-EZ,/[[9FF2Z[6978[@[8T8<6;9C6[7[[-;0K8[/03[W[PQP3[[[&[[[+[[[[[5[[Q[ZL[[[E[" +
    "$W[S8I[98[RI[@:[[FG[[[[[[[3Z-S2BW>0[[DVP?+BPP/=@P=J[)?XA2E[R5[[?2B-N[J39[[F[[[*RMK*POL4[W7NHBP[IIHBI9[41" +
    "264677;45CB95:76F822=@4T>[[>21[E?[2[IW8/[C[/4/9C<Q4I<I[T*[[U6D[2O[)[[<AE5Z[[>[A[I[9[[9D[GG[[&[QG[A+[[[L[" +
    "B[[Q)[SA-[[4S65[[.4[OVA[O[-J5/?;;SB[[H91WL[7.2[<EA5[0[[[2@[['[[G[[8[[;Z</[[[O[-W[[&[M;2[[DRIB[[>EQE[[[S[" +
    "-D[Q)M[V/[[GCF0[[>G5<[D[C[5<5B191LT[3P;-<@PE5/X7[[[70XTR+WURF[[QUN+V[OON*ZW[V[=[[['S[S)[[QFDZ[[[2[[[W[B[" +
    "5[[Y-S[[,[[S[?/[[E6[?[[[+[6O[[+U[[@[[6L3'F[L?[J[[[C[L[GC#R@[JYQS[MG[Z[GB=S[[O[EJ:?[K:[E[[SQ-/?D63912.[9[" +
    "1V[[0[[,-[[/9[<?[76CF[[[M[NXSQJVUQN[[QTNNU[NNN#YW[V[BWLG&PPV4[RKKJ2Q[HCCKNV[.[A[N[%V[@8[WSSZ,J[[E;G[V[X[" +
    "7[[[+[[01[[?[[,[[=5QB[[[0F:?,1.[J[D[[M72[T[<0.[[[<[[H[[[$[[[1[[[[[J[[[[[[[[[Y[#[[[@R[A=[ZR[H>[[NP[[[[[[[" +
    "3Z-S2BW>0[[DVP?+BPP/=@P=J[NN[*@T[B,[[>-.;[[XBH[[T[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[" +
    "[G?4[[7O6V46?+[E[-71[[[L5>2Z[[([[[6U[,[[>[[1??L[[[P[2[:W-[[05[88[[,[B7M17[[[=[9YY@%MBJ2W[?BE8[[=<Y=EH[>[" +
    "3DM/:I[J[[V:8(M[[234[[C[[[C[[[AE[[?[[L[[#[[F[JG[[[T[2H[M,S?-2[[6D;3[[07B7[[[D[.E[R*O[W0[[IEH*[[@I7=[F[E[" +
    "=[B7L[3[[[[/L+N[[5+3[[[@[T0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[>[UA/GV[<[K<OP?T[UJGGOQ[%[" +
    "*W[[*[[[5[[[T[-N[TV[3[[[U[0[@<'K:V.RK3[G@WSTA<MLTWH[OLL6[Z[SM[JR4.?[[+/135Y[[[-<[[2R[;E[[+[O/T[/A1<[[[[[" +
    "NXSQJVUQN[[QTNNU[NNN#YW[V[J[TOBXX[I[ZTSRJY[P#KSV[[N[L[Q[&Y@CA[ZVV[:>[[H+J[Y[G[<[K[3N[%7[[BOO;[[>A?A[I[@[" +
    "VY+HVFT[U[[9M/[V[9(9[[[[[[3[[[%[[[.[[[[[5[[Q[ZL[[[E[-MUI+@[/.[H?U61U[<>S[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[" +
    ":L[N?R[[B[[LGP:[[A$?[[S[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[0;BPA6ME[[032[E[4>)[<D[=[" +
    "6J[U*[[V0E[0P[1[[.BF3[[[?[D[[[&[[94[[5[[3[[;[:A[[[7[5OQ[(J[J.[K8A:4N[=0U4[G[J[8X7-<C?X:[[;B@GDE0+7[5688[" +
    "3[[[-M[[+[[1[[,[[>[R1[[[[[3=[D+H[B6[[/[@M[[5,75[[[[[%T[[,[[[9[[XTW<[[OXF=[U[T[<R6[482L[[[M9)2ISZ21D@[[[H" +
    "E[[[.[[[Z[[[[[)[[[[[([[[[[V[[[/1[S([[6[2Z[[[-[[[W[U[=[[O6U[[2[YJ[[;[[[XU8[[[$[,G[['M[[2[[UDR2>[DFXB[[[E[" +
    "=[SO'[M[1[O[[Z/[[[FO>[[[/[[:@FKD[[@[[EB;DQ[0I(3>,OO[0Z[[3[[O6[[*[[:C[*MF;[[[P[[[[[[[[[[[[[[[[[[[[[#[[[[[" +
    ":ZOJ+SSY-[UONM9T[KFFNQY[([9[6K.8I9+[[RJ[7:[[S-3[4[[[2[[[+I[:-[[2<I6[[21[>[>[<[/HOS.A=[2[[J1><C[26+[[[[[[" +
    "4[[[([[[)[[[[[4[[[[[[[[[9[9[[[*Q[0)[ZQ[H0[[NO[[[[[[[C[=[AR[?$[[T[[N;R[[?MP[MZ[P-[QAU[>3[[N;R2[[YC([[2[[[" +
    "(UPN,SQN0[Y9QJER[KKJDL<[74264677;45CB95:76F822=@4T>[[O*.[VP[M[7DP<[P[02.UQVCP[.9[[3[[M?.[-[[3[[H-7GAM[S[" +
    "6[*[0[[G0[+>[[E[[<[76[[[X[7H[30H725[[KI<G[[T5[.[?[+[F[J8J?TYP[[G<B[PX8%384SOQ[:[[[2([[8[[D[[7[[M=+@[[[[[" +
    "8[[['[=B0[[KY7I[[29X7[[[3[<S[[4[[[4[[VS$?[[?WDK[S[R[XI.3KXE[[[[5T&O[[F5A[V[[[[7[[Y%[[YM[[X[U2[[VVU1[[[[[" +
    "Y[D[&V[W-[[T[GI[[[/[[[Z[Y[:I[-.G[[0[C-MI2D[OGB26R[>[3>[[)5[[3[[U1[=,[[<U[[U[C[6[42/82[;CK6S<;QH[,3N6G[@[" +
    "[[[+L:[[J[,600Y@[2>6Q[X[[[J[[[([[:0[[3G[3/[7=9@[[[D[U[ZXQ[[YU[[X[UU[[UUU#[[[[[;A=0.G9[9[;846??[46,IX>[;[" +
    "=R[[)[[U/[[[[[@8R[-,<O[[N[;[H[1[[&0[[EG[GK[K>2Z[H[Y[[9A?[[0[D[[.[0[C[,.1[[[[[[:[[[$[[[2[[[[[;[[[[[[[[[[[" +
    "3[[>+C[F2[[3K)QH[L4H[[[[[[>[.[+*[:3[[O[ZI6M[[:HJ[H5[8O[Q+3[[2[[O*R7[[Z0J[[V[[[1YUS$XVS;[[>VOJW[PPOIPA[;9" +
    "264677;45CB95:76F822=@4T>[[;9K[[A[3[[6O4[9[(02;H[[;[>L[V$[[XBF[8R[7[[3DG=[[[A[2[:W-[[05[88[[,[B7M17[[[=[" +
    "3SS:*G<D-QV9<@2X[76S8?B[8[/[/5;K[[U[[>A.:[[)<;[[N[[[0[[[/3[[0[[9[U-[[3M7.[[[B[2H[M,S?-2[[6D;3[[07B7[[[D[" +
    ".X[[)[[[,[[AWZ3[[8DIP[X[2[;[041MI[[[F9M*HJC/=/[W[[[[0XTR+WURF[[QUN+V[OON*ZW[V[APQY)>K>*[[<P.E[[S5UUWB[@[" +
    "*[[W)[[[.[[R[[6[[[[[E[[[4['A[X*H[[6[[O?L89[?AS=[[[@[:S51+@.K8G?@P;5KGI50BAIL=[S[A[BY[[1[66I26@[/)=:D6[[[" +
    ";[[[+[[[0[[3[[+S[/[WZ[[[2[NXSQJVUQN[[QTNNU[NNN#YW[V[7[[[)[[[/[[[[[([[[YY<[[[T[;XGY)OT41[=LLT2D[[>,A[O[:[" +
    "-[[[+[[G*[[>[C4[[Q<R5[[[A[Q3H9RE=[Q[[/:2[<[+9,[[[[[82[[[&[[[.[[[[Z5[[PZZK[[[D[,NVK0A[0/[JAV72W[-?T[[[[V[" +
    "3Z-S2BW>0[[DVP?+BPP/=@P=J[A@XB3F[S([[@:C.O[.4:[[G[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[" +
    "[876T>9P6[=28.R9[02/>:>L9L4A[L*[[M7<[-G[2[[49=3R[[6[2[:W-[[05[88[[,[B7M17[[[=[3SS:*G<D-QV9<@2X[76S8?B[8[" +
    "3L7/7>AF=NJ49/I=E-17P:A<>[0[[[.2[[0[[8[T,[[2L63[[[A[2H[M,S?-2[[6D;3[[07B7[[[D[-D[Q)M[V/[[GCF0[[>G5<[D[C[" +
    ";?686;8YN[B67*3BV711P9[H[D0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[2QH4-;I[/[?/BD3G[H=:;BE[/[" +
    ".:[Q+A[Z/[[H8E12[8:L6[[[9[9R300>-J7F>?N:3JFG4/A@HJ<[C=?:G6EF=U>83-7;U075/:5LDU0J[[-[[?5[[1NY03[.=69[Y[@[" +
    "NXSQJVUQN[[QTNNU[NNN#YW[V[2G=7+@@F1[B<;:2A[843;?F[6[5K:L-BG21[D??F47NR1.4[B[D[3XB[-EZ,/[[9FF2Z[6978[@[8T" +
    "+[VZ,[V[([[QZPCX[NOR[[[[K[2[[[&[[[.[[[[Z5[[PZZK[[[D[-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[" +
    "<;T=.A[N1[[;6?)K[F06Z[B[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[42:[L8L3[V29-B;[:;-G84[;R" +
    "-R[[+[[[.M[:Y[.[[:@ND[[[2[9[V[+[[,4[U9[[5[[8[I0[[[0[4[[W,MY[-[[1Y=6[[E*[E[[[A[/I4068:>JB[766J5>@-5T:@[I[" +
    "/[[[)K[[4[[=[[0[[K[O+[[[Z[5[[['[W70[[O[S0[[@O[5[[[3[&W[[0[[[>[[ZVY-[[QZHB[W[C[3:68-=6[[[B=?-5A[[31D5X[[@" +
    "2ZUS,XVSG[[SVO)W[PPO+[X[W[.?[[*P[Q.[[6>9X[[[,[[[T[S[2C[0/W[[5[[L[[1[[[5WW[[[)[/W[[+[[G*[[6TA5N[T29>[[[>[" +
    "3JPM(CJ[*[[M>F=E[[67J[M[Y[7698S9BMCE@?/443[=55/23RDR8[[[,[[@C[[4[[,J[)=NQ[[[X[OXTRKWURO[[RUNOV[OON#ZW[V[" +
    "0[[X/[[[)[[[[[0[[YNT9[[[.[5[[D([[>8[[[PQ2D[[R+2[Q[[[.T[[19T/-[[<@:7[[86[2[T[4[@8321I7[6[[753M1[H,5[[[[[[" +
    ",[[[([[[,[[[[[8[[[[[[[[[[[%[[[@R[>-[ZR[HC[[OP[[[[[[[3Z-S2BW>0[[DVP?+BPP/=@P=J[S/[=AX[[)[[C4C;[[[:*[[8[[[" +
    "*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[7<;[87[/[<651[6[7D/C<5[0[$O[Z3[[[<J[;U[9[[BGK6[[[D[" +
    "/[X[.[[11[V=[[-[[-[O7[[[[[%[[G5TIQ:[[FIM0[[DC[ELO[E[;I8-1CXGF[E.;/[?=047T;HFF[,[[[<H[[([[N[[/[[H[L4[[[2[" +
    "9Z[[=[P>>[[GULD[[%HT,[[[U[0[[[(O[[0[[I:B.[[>[Z@[6[D[I3<2BR6[[[[8<-/C[52/[9[?[D1YTR,XVSG[[RUO*W[PPO+[X[W[" +
    "R[[['O[O*[[<[<V[[[6[B[S[8[5[[M/T[[+[XH[[3[[[VS=[[[([*S[[4Y[['[[[P[1K[P<[F[[[R[=[EB%P?[=XPQ[L1[XYFA5RZ[N[" +
    "[?8RI:[[L[[.+,1@[2Z@5RX[[[3[[[([[F.[[7[[-T[6[X>[[[Q[Y[[[U[[[Y[[[[YY[[YYY#[[[[[:OE?$HHN9[JDCB:I[@<;CGN[>[" +
    "3[[[*A[U([[>@=:K[[SP3[O[G[,XL[,WNS.[[:EF0Q[.?[:[P[=[43/<?5>[8[[96:[0[+4V[[[[[[4[[[%[[[/[[[[[6[[R[[L[[[E[" +
    "5[[[$U[D3[[U[K9[[RS[[[[[[[3Z-S2BW>0[[DVP?+BPP/=@P=J[JI[K<O[[:[[,'87Y[T1D[[P[[[*RMK*POL4[W7NHBP[IIHBI9[41" +
    "264677;45CB95:76F822=@4T>[[27T[U7[/[21D-[F[7;/BUUI9[9F[Q/[[R<A[2L[*[[0>B,W[[;[@[Q[D[[#E[OO[[7[YE[HN[[[A[" +
    "5UU<,I>E.SX;>A*Z[98T9@D[:[:[E+;CK[[[[48.NA[*6JVCNP[[D[[[;G[[,[[M[[1[[G[K&[[[U[)L[Q0WC16[[:H>7[[.;F;[[[H[" +
    "0Y[J'J[O/[[K[S1U[9B[D[P[D[=D5G79B[[[[64-(JN<:<[8[[[Z0XTR+WURF[[QUN+V[OON*ZW[V[APQY)>K>*[[<P.E[[S5UUWB[@[" +
    "B[[U'[[[>[[O[[K[[[[Z[[[[([0N[[%T[[;[[[KX/E[KM[I[[[L[?[GC%R@[/YRS[NG[Z[HC=S[[O[NFCDJJ5[C[E37+.7[/L<8N2SO[" +
    "+N[[1[[C9[[0R[+6[1A:=[[[D[NXSQJVUQN[[QTNNU[NNN#YW[V[+[[[-[[[/[[[[[0[[[WW/[[[4[F[;[)TY/7[UQ-X:H[[C0E[=[=[" +
    "1[[['[[N1[[.[[>[[9[YQ[[[5[0HJ2<EW[J[[:=0A;['H>[[[[[[2[[[&[[[.[[[[Z5[[PZZK[[[D[7[[[)X[H3[[X[O'[[HV[[[[[[[" +
    "3Z-S2BW>0[[DVP?+BPP/=@P=J[HG[I:M[Z1[[%BK5W[1<B[[N[[[1YTR-XVS;[[>UOJW[PPOIP&[;8264677;45CB95:76F822=@4T>[" +
    "[:T2[[:[/[[)V<[W[/:0[M[[W[H5[9?[[[;,[-3[C[[N3+M[[[Q[6[4[1[['=[2X[[L[[W[1N[[[7[>[[1([-[/[[>WG=[[R?[RZ[[:[" +
    "A[S-;Y[[X[[4T*[X[9*<[U[WY[=[[[>#[[C[[L[[@[[F[JG[[[T[B[[PF[5$L[[CCIS[[PN[@[[[[[-D[Q)M[V/[[GCF0[[>G5<[D[C[" +
    "Z[593ZW[[[[2V2IC[/0*[?[[[C0XTR+WURF[[QUN+V[OON*ZW[V[BRSZ&?L@/[[=Q0F[[T6WVXC[B[0PS'=E9[8[I1S:=J[[?1[S[[?[" +
    "5/[[-K[[5[[[2:10[R.[?K[[T[6B3+583>4D<;C<G:F>7/DM:[Q[OIK8SBQRI[JD?9CF[.:1'FAXP[=D[[1[[L4[[3H[.)[<:3>[M[=[" +
    "NXSQJVUQN[[QTNNU[NNN#YW[V[2@7>*N<A4[JFB0H6[708UD[[;[7;F[+[<50[O5[;X6[[9,:[N[?[;JBH+[K.-[[<;IF[[@934[=[3[" +
    "7;5:8B5[7[[1:0J7[./2[W[PPP6[[[([[[1[[[[[8[[)[[O[[[H[-LTI.?[.-[H?T50U[<=R[[[[T[9[4Z8H[E2[[J[VE2IWW6&FWDQ[" +
    "?>V@0D[P)[[=8A+M[H28[[E[[[2ZUS1XWS<[[?VPJW[PPPJQA[<%264677;45CB95:76F822=@4T>[[=9D[[:[2[Z,U+[V[19/BV[[V[" +
    "4A[L*[[M7<[-G[2[[49=3R[[6[2[:W-[[05[88[[,[B7M17[[[=[3SS:*G<D-QV9<@2X[76S8?B[8[H[R/[[WLN[[5=.[[['4H[[[@@[" +
    "0[[[.2[[0[[8[T,[[2L63[[[A[2H[M,S?-2[[6D;3[[07B7[[[D[-D[Q)M[V/[[GCF0[[>G5<[D[C[>[345[A[@[[0Y*4[[>03[<[[[R" +
    "0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[2QH4-;I[/[?/BD3G[H=:;BE[/[.:[Q+A[Z/[[H8E12[8:L6[[[9[" +
    "9R300>-J7F>?N:3JFG4/A@HJ<[[X8U[QJ[,[8-N;QU[=R7)U7[G[0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[" +
    "5J@;(CDI-[E?>=5E[;77?BJ[9[5K:L-BG21[D??F47NR1.4[B[D[3XB[-EZ,/[[9FF2Z[6978[@[8T>B<A?I<[=[[%A6Q>[468[[[VWV" +
    "2[[[&[[[.[[[[Z5[[PZZK[[[D[-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[?>V@0D[P)[[=8A+M[H28[[E[[[" +
    "*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[H[K[PG[8[A1[3[[[-)9[H[P/[)H[S)[[T>C[5N[9[[5@D4Y[[>[" +
    "+[=Z0[[28[;;[[+[E:P4:[[[@[:Z[A)NCK4X[+C7:[[>1Z?FI[?[4OZ21[[[?[[-[3[G[*4C[4[[E[B[[[AE[[B[[K[[$[[E[I/[[[T[" +
    "2H[M,S?-2[[6D;3[[07B7[[[D[.[[[+[[[+[[[[[,[[[[X[[[[9[[[6?Z9L[[[[,H/WK[[/)[I[T[[0XTR+WURF[[QUN+V[OON*ZW[V[" +
    "K[[[3HU7,[[FZ9O[[[?[[[&[K[<[[G%M[[5[QBUWFZ[[;MMUW[/[-=[S(C[[2[[K:H34[:<O8[[[<[G[9>(L;W2TLM[HAXT6*=ONVX9[" +
    "[[[[FK[[[[FH230[[)XV+[V[[[2L[[([[A8[[4Q[35[0@9<[[[C[NXSQJVUQN[[QTNNU[NNN#YW[V[9[RM.VV['[XRQP+W[NJIEU[[L[" +
    "=SBT28O59[LGGO2'VZ96<[J[8[6[F[1H[(2[[<JI0[[9<:;[C[;W7;5:8B5[7[[1:0J7[./2[W[PPP2[[[&[[[.[[[[Z5[[PZZK[[[D[" +
    "-LTI.?[.-[H?T50U[<=R[[[[T[3Z-S2BW>0[[DVP?+BPP/=@P=J[?>W@'D[Q4[[>9B,N[I39[[E[[[*RMK*POL4[W7NHBP[IIHBI9[41" +
    "264677;45CB95:76F822=@4T>[[J(H[Q8[H[O?*A[L[B<.PLQ[K[4A[L*[[M7<[-G[2[[49=3R[[6[J[R['[[81[P/[[<[ZP[J/[[[U[" +
    "3SS:*G<D-QV9<@2X[76S8?B[8[G[4)KRUZQ[[A9?[QY)57[NTPR[6[[[48[[6[[?[[%[[8R<9[[[G[2H[M,S?-2[[6D;3[[07B7[[[D[" +
    "*L[Y1V[[([[PLO2[[GP>D[M[L[PECM/Q>[7[W@<3(X[L05[:[=[Y0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[" +
    "6UM91?N[*[C3GH7L[LB>?,I[4[.:[Q+A[Z/[[H8E12[8:L6[[[9[9R300>-J7F>?N:3JFG4/A@HJ<[KEGBO?MNF[F@<%?C[1@=7C>TL[" +
    "A[[['[[Y?[[.[[5M[,XQT[[[[[T[YWP[[WT[[WZTT[[TTT#[[[[[2G=7+@@F1[B<;:2A[843;?F[6[5K:L-BG21[D??F47NR1.4[B[D[" +
    "A[W[*Y[<7[[M[Z8[['CK5[T[<[A3?DBL?[@[[)D9TA[)9;[[[YZY9[[[,[[[%[[[[[;[[W[[R[[[K[-MUI+@[/.[H?U61U[<>S[[[[T[" +
    "<[7[;K[H*[[M[YH4LZZ9F,Z+T[<;T=.A[N1[[;6?)K[F06Z[B[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[" +
    "[=5D[M:[D[K8G5[G[)@*LH4[GZCP[[9[[[FK[<V[$[[CHLB[[[E[2[:X+[[06[99[[-[C8N28[[[>[0[[G7TIQ%[[FIM:[[D;[ELO[E[" +
    "-HR-SY[[C[[?TKGX[6*.[UFWY[:[[[2<[[:[[B[[6[[<V@%[[[K[2H[M,S?-2[[6D;3[[07B7[[[D[/F[S)O[X1[[IFH+[[AI7>[F[E[" +
    "TXOP5TQ[[[[NP$K[[O>J[R[[[[0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[<[XD)JY[4[N-<S,W[XMIJRT[6[" +
    "1O[['U[[=[[[CZ1+[LN[J[[[N[E[(<,J9VCRJKZF.VRS9;MLTVH[[[[[[W[[[[[YT5W[[AXV#[V[[[4N[[.[[B9[[5R[(6[1A:=[[[D[" +
    "NXSQJVUQN[[QTNNU[NNN#YW[V[*NC>.FGM/[HBA@/H[>:3BEM[<[H[N['V[-7[WSSZGJ[[@-A[V[X[H[W[2Y[%C[[M[Z1[[JMKM[T[L[" +
    "7;5:8B5[7[[1:0J7[./2[W[PPP2[[[&[[[.[[[[Z5[[PZZK[[[D[6V[R7H[%3[QH[?2[[EF[[[[[[[3Z-S2BW>0[[DVP?+BPP/=@P=J[" +
    "<;T=.A[N1[[;6?)K[F06Z[B[[[*RMK*POL4[W7NHBP[IIHBI9[41264677;45CB95:76F822=@4T>[[$JA[QB[I[PEKA[L[2@>QMQ[L[" +
    "4A[L*[[M7<[-G[2[[49=3R[[6[2[:W-[[05[88[[,[B7M17[[[=[3SS:*G<D-QV9<@2X[76S8?B[8[1[H'IORWN[[?0/[NV92H[KRMO[" +
    "0[[[.2[[0[[8[T,[[2L63[[[A[2H[M,S?-2[[6D;3[[07B7[[[D[-D[Q)M[V/[[GCF0[[>G5<[D[C[FJAB5F9[Y[M@B$=M[A<<[D[R[N" +
    "0XTR+WURF[[QUN+V[OON*ZW[V[@PPX(=J=,[[;O.D[[R4UTVA[@[:YQ=&CR[.[G7KL;P[PFBCJM[8[.:[Q+A[Z/[[H8E12[8:L6[[[9[" +
    "9R300>-J7F>?N:3JFG4/A@HJ<[D?@<H8FG?W@95)8<W1970<7NEW0J[[-[[?5[[1NY03[.=69[Y[@[NXSQJVUQN[[QTNNU[NNN#YW[V[" +
    "2G=7+@@F1[B<;:2A[843;?F[6[5K:L-BG21[D??F47NR1.4[B[D[3XB[-EZ,/[[9FF2Z[6978[@[8T:=8<:D8[9[[3<2L:[(14[Y[RSR" +
    "3[[[&[[[.[[[[[.[[Q[ZL[[[E[3S[O4F[5%[NEZ<6[[BDY[[[[Z[3Z-S2BW>0[[DVP?+BPP/=@P=J[<;T=.A[N1[[;6?)K[F06Z[B[[[" +
    "7[ZX3[[X:[[*[UO[[UUUOVF['>";
