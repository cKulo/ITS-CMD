         PRINT ON,GEN                                                   00010000
CMDSS    TITLE 'CMDSS      SETUP CMD SUBSYSTEM COMPONENT'               00020000
CMDSS    AMODE 24                                                       00030000
CMDSS    RMODE 24                                                       00040000
CMDSS    CSECT                                                          00050000
         SAVE  (14,12),,CMDSS-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS      00060000
         LR    10,15                   LOAD FIRST BASE REGISTER         00070000
         USING CMDSS,10                                                 00080000
         LA    15,LSA                                                   00090000
         ST    15,8(13)                SAVE IN HSA                      00100000
         ST    13,4(15)                SAVE IN LSA                      00110000
         LR    13,15                                                    00120000
*                                                                       00130000
         LR    8,1                                                      00140000
         USING CPPL,8                                                   00150000
         L     9,CPPLECT                                                00160000
         USING ECT,9                                                    00170000
         L     9,ECTUSER                                                00180000
         USING $ECT,9                  ESTABLISH PERM. BASE FOR $ECT    00190000
         LTR   9,9                     $ECT AVAILABLE ?                 00200000
         BZ    RC20                    NO ...                           00210000
*                                                                       00220000
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?                  00230000
         BNO   RC20                    NO ...                           00240000
*                                                                       00250000
         BALR  1,0                                                      00260000
         LTR   1,1                     TEST AMODE INIDICATOR            00270000
         BM    AMODE31                 AMODE=31                         00280000
AMODE24  DS    0H                                                       00290000
         L     1,=A(AMODE31+X'80000000')                                00300000
         BSM   0,1                     SET AMODE=31                     00310000
AMODE31  DS    0H                                                       00320000
*                                                                       00330000
         CLC   $ECTPCMD,=CL8'SSINIT'                                    00340000
         BE    SSINIT                                                   00350000
         CLC   $ECTPCMD,=CL8'SSTERM'                                    00360000
         BE    SSTERM                                                   00370000
         B     RC20                                                     00380000
*                                                                       00390000
SSINIT   DS    0H                                                       00400000
*                                                                       00410000
         CLC   $ECTSSID,=CL4' '                                         00420000
         BNE   SSI000                                                   00430000
         WTO   'CMD049I  SUBSYSTEM INITIALISATION NOT REQUESTED'        00440000
         B     RC00                                                     00450000
*                                                                       00460000
SSI000   DS    0H                                                       00470000
         $APF  ON                                                       00480002
         MODESET MODE=SUP,KEY=ZERO                                      00490000
*                                                                       00500000
         GETMAIN R,LV=$CSASIZE,SP=241,LOC=ANY                           00510000
         ST    1,$ECT$CSA                                               00520000
         LR    8,1                                                      00530000
         USING $CSA,8                                                   00540000
         LR    0,1                                                      00550000
         L     1,=A($CSASIZE)                                           00560000
         SR    14,14                                                    00570000
         SR    15,15                                                    00580000
         MVCL  0,14                                                     00590000
*                                                                       00600000
SSI010   DS    0H                                                       00610000
         MVC   $CSAID,=C'$CSA'         INIT $CSA                        00620000
         MVC   $CSALNG,=A($CSASIZE)                                     00630000
         MVI   $CSASP,241                                               00640000
         LA    1,$CSAV                                                  00650000
         ST    1,$CSASSVT              SET A(SSVT)                      00660000
         LA    1,SSVTSIZE(,1)                                           00670000
         ST    1,$CSASCS               SET A(SCS)                       00680000
         LA    1,SCSLEN(,1)                                             00690000
         ST    1,$CSA$CVT              SET A($CVT)                      00700000
         LA    1,$CVTSIZE(,1)                                           00710000
         ST    1,$CSA$RBB              SET A($RBB)                      00720000
         MVC   $CSAQNAM,=CL8'CMDZENQ'                                   00730000
         MVC   $CSARNAM,=CL22'....-SUBSYSTEM-CONSOLE'                   00740000
         MVC   $CSARNAM(4),$ECTSSID    SET SUBSYSTEM IDENTIFIER         00750000
         LA    0,22                                                     00760000
         STH   0,$CSARNML                                               00770000
*                                                                       00780000
SSI020   DS    0H                                                       00790000
         GETMAIN R,LV=SSCTSIZE,SP=241,LOC=ANY                           00800000
         USING SSCT,1                  INIT SSCT                        00810000
         ST    1,$CSASSCD              SET A(DYNAMIC SSCT)              00820000
         XC    SSCT(SSCTSIZE),SSCT                                      00830000
         MVC   SSCTID,=C'SSCT'                                          00840000
         MVC   SSCTSNAM,$ECTSSID                                        00850000
         MVC   SSCTSSVT,$CSASSVT                                        00860000
         MVC   SSCTSUSE,$CSA$CVT       SET A($CVT)                      00870000
         ST    8,SSCTSUS2              SET A($CSA)                      00880000
         DROP  1                                                        00890000
*                                                                       00900000
SSI030   DS    0H                                                       00910000
         L     2,$CSASSVT              INIT SSVT                        00920000
         USING SSVT,2                                                   00930000
         LA    0,1                                                      00940000
         STH   0,SSVTFNUM                                               00950000
         MVI   SSVTFCOD-1+SSOBWTO,1                                     00960000
         LA    3,$ECTSS09                                               00970000
         LOAD  EPLOC=(3),GLOBAL=(YES,P),EOM=YES,ERRET=SSI030L           00980000
         ST    0,SSVTFRTN+0                                             00990000
         B     SSI040                                                   01000000
SSI030L  DS    0H                                                       01010000
         OI    $ECTFLG3,$ECT3SSM                                        01020000
         B     NOTINIT                                                  01030000
*                                                                       01040000
SSI040   DS    0H                                                       01050000
         L     7,$CSA$CVT              INIT $CVT                        01060000
         USING $CVT,7                                                   01070000
         MVC   $CVTID,=C'$CVT'                                          01080000
         MVC   $CVTLNG,=A($CVTSIZE)                                     01090000
         MVI   $CVTSP,241                                               01100000
         MVC   $CVTSSCT,$CSASSCT                                        01110000
         MVC   $CVTSSVT,$CSASSVT                                        01120000
         MVC   $CVT$RBB,$CSA$RBB       SET A($RBB)                      01130000
*                                                                       01140000
         L     2,$CSA$RBB              INIT $RBB                        01150000
         USING $RBB,2                                                   01160000
         MVC   $RBBID,=C'$RBB'                                          01170000
         MVC   $RBBLNG,=A($RBBSIZE)                                     01180000
         MVI   $RBBSP,241                                               01190000
         L     1,16                    A(CVT)                           01200000
         L     1,0(,1)                 A(TCB WORDS)                     01210000
         L     1,12(,1)                A(CURRENT ASCB)                  01220000
         ST    1,$RBBASCB                                               01230000
         LA    0,$RBBABUF                                               01240000
         ST    0,$RBBFBUF              SET A(FREE BUFFER)               01250000
*                                                                       01260000
         L     2,$CSASCS               INIT SCSR                        01270000
         USING SCSRPLST,2                                               01280000
         MVC   SCSACRO,=C'SCSR'                                         01290000
         MVI   SCSVER,SCSVERSN                                          01300000
         MVI   SCSFUNC1,SCSOBTAN+SCSBRDON                               01310000
         MVI   SCSFUNC2,SCSAUTH                                         01320000
         MVC   SCSNAME(4),$ECTSSID                                      01330000
         MVC   SCSNAME+4(4),=CL4' '                                     01340000
         MVI   SCSFLGS1,SCSTYPE1                                        01350000
*        MVI   SCSFLGS2,SCSPMSTR                                        01360000
         MVC   SCSPJESN,=C'JES2'                                        01370000
         LA    1,$CSASCS               POINT TO A(SCSR)                 01380000
         LINK  EP=IEAVG700             INVOKE SUBSYS CONSOLE SERVICE    01390000
         ST    15,$CSASCSR             SAVE RETURN CODE                 01400000
*                                                                       01410000
         CH    15,=AL2(SCSROK)                                          01420000
         BNE   NOTINIT                                                  01430000
         OI    $ECTFLG3,$ECT3SSC       SUBSYSTEM CONSOLE AQUIRED        01440000
         MVC   $CVTCNID,SCSCNID        GET CONSOLE ID                   01450000
         MVC   $CVTAUTH,SCSAUTHF       GET CONSOLE COMMAND AUTHORITY    01460000
         DROP  2                                                        01470000
*                                                                       01480000
UCMLOOK  DS    0H                                                       01490000
         L     1,16                    A(CVT)                           01500000
         USING CVT,1                                                    01510000
         L     1,CVTCUCB               A(UCM PREFIX)                    01520000
         USING UCM,1                                                    01530000
         LM    1,3,UCMVEA              A(1ST UCM), L'UCM, A(LAST UCM)   01540000
         DROP  1                                                        01550000
UCML010  DS    0H                                                       01560000
         USING UCMLIST,1                                                01570000
         CLC   UCMID,$CVTCNID+1        COMPARE UCM IDS                  01580000
         BE    UCML020                                                  01590000
         BXLE  1,2,UCML010                                              01600000
*                                                                       01610000
         WTO   'CMD050E  UCM LOOKUP FOR SUBSYSTEM CONSOLE FAILED'       01620000
         B     NOTINIT                                                  01630000
*                                                                       01640000
UCML020  DS    0H                                                       01650000
         ST    1,$CVTUCM               STORE UCM OF SUBSYS CONSOLE      01660000
         DROP  1                                                        01670000
*                                                                       01680000
CONNECT  DS    0H                                                       01690000
         L     2,16                                                     01700000
         USING CVT,2                                                    01710000
         L     2,CVTJESCT                                               01720000
         USING JESCT,2                                                  01730000
         L     2,JESSSCT                                                01740000
         USING SSCT,2                                                   01750000
         L     3,$CSASSCD              A(DYNAMIC SSCT)                  01760000
CON010   DS    0H                                                       01770000
         CLC   SSCTSNAM,$ECTSSID       DEFINED SUBSYSTEM ?              01780000
         BE    CON030                  YES ...                          01790000
         SR    1,1                                                      01800000
         CS    1,3,SSCTSCTA            TRY TO CHAIN DYNAMIC SSCT        01810000
         BE    CON020                                                   01820000
         LR    2,1                                                      01830000
         B     CON010                                                   01840000
*                                                                       01850000
CON020   DS    0H                      INCREASE JESNRSS                 01860000
         OI    $ECTFLG3,$ECT3DYN                                        01870000
         ST    3,$CSASSCT              SET A(SSCT)                      01880000
         L     14,16                                                    01890000
         L     14,CVTJESCT-CVT(14)                                      01900000
         L     1,JESNRSS-JESCT(14)                                      01910000
CON020A  DS    0H                                                       01920000
         LR    0,1                                                      01930000
         A     0,=X'00010000'          JESNRSS IS AN HALFWORD           01940000
         CS    1,0,JESNRSS-JESCT(14)                                    01950000
         BNE   CON020A                                                  01960000
         B     CON040                                                   01970000
*                                                                       01980000
CON030   DS    0H                      SETUP STATIC SSCT                01990000
*                                                                       02000000
         SR    0,0                                                      02010000
         C     0,SSCTSSVT              SSCT FOR INACTIVE SUBSYSTEM ?    02020000
         BE    CON030B                 YES ...                          02030000
*                                                                       02040000
         XC    WTORECB,WTORECB                                          02050000
         MVI   REPLY,C' '                                               02060000
         MVC   SSWTOR+31(4),$ECTSSID                                    02070000
         WTOR  MF=(E,SSWTOR)                                            02080000
         WAIT  ECB=WTORECB                                              02090000
         CLI   REPLY,C'Y'              REUSE SSCT ?                     02100000
         BE    CON030Y                 YES ...                          02110000
         CLI   REPLY,C'S'              USE ACTIVE SUBSYSTEM             02120000
         BE    CON030S                 YES ...                          02130000
         CLI   REPLY,C'N'              DONT REUSE SSCT ?                02140000
         BE    NOTINIT                 YES ...                          02150000
         B     CON030                  BAD REPLY                        02160000
*                                                                       02170000
CON030S  DS    0H                                                       02180000
         WTO   'CMD052I  SHARING ACTIVE SUBSYSTEM'                      02190000
         MVC   $ECT$CSA,SSCTSUS2       GET A($CSA)                      02200000
         OI    $ECTFLG3,$ECT3SSS+$ECT3SSI   SHARE CMD SUBSYSTEM         02210000
         B     NOTINIT                                                  02220000
*                                                                       02230000
CON030Y  DS    0H                                                       02240000
         WTO   'CMD053I  REUSING ACTIVE SSCT FOR SUBSYSTEM INITIALISATIX02250000
               ON'                                                      02260000
*                                                                       02270000
CON030B  DS    0H                                                       02280000
         ST    2,$CSASSCT              SET A(SSCT)                      02290000
         ST    2,$CVTSSCT              SET A(SSCT)                      02300000
         MVC   SSCTSUSE,$CSA$CVT       SET A($CVT)                      02310000
         ST    8,SSCTSUS2              SET A($CSA)                      02320000
         MVC   SSCTSSVT,$CSASSVT       SET S(SSVT)                      02330000
         DROP  2                                                        02340000
*                                                                       02350000
         LA    0,SSCTSIZE                                               02360000
         ICM   0,B'1000',=AL1(241)                                      02370000
         L     2,$CSASSCD                                               02380000
         FREEMAIN R,LV=(0),A=(2)       DELETE DYNAMIC SSCT              02390000
         SR    0,0                                                      02400000
         ST    0,$CSASSCD                                               02410000
*                                                                       02420000
CON040   DS    0H                                                       02430000
         MODESET MODE=PROB,KEY=NZERO                                    02440000
         $APF  OFF                                                      02450002
*                                                                       02460000
         TM    $ECTFLG3,$ECT3DYN       USING DYNAMIC SSCT ?             02470000
         BNO   CON040A                 NO ...                           02480000
         WTO   'CMD054I  DYNAMIC SSCT BUILT'                            02490000
*                                                                       02500000
CON040A  DS    0H                                                       02510000
         LH    0,$CVTCNID                                               02520000
         CVD   0,DW                                                     02530000
         OI    DW+7,X'0F'                                               02540000
         UNPK  SSCONS+45(2),DW                                          02550000
         WTO   MF=(E,SSCONS)                                            02560000
*                                                                       02570000
         L     1,$CSASSCT                                               02580000
         MVC   SSLOGO+50(4),SSCTSNAM-SSCT(1)                            02590000
         WTO   MF=(E,SSLOGO)                                            02600000
         OI    $ECTFLG3,$ECT3SSI       SUBSYSTEM INTERFACE ACTIVE       02610000
         B     RC00                                                     02620000
*                                                                       02630000
NOTINIT  DS    0H                                                       02640000
*                                                                       02650000
NOT010   DS    0H                                                       02660000
         TM    $ECTFLG3,$ECT3SSM       SUBSYSTEM MODULE LOAD FAILED ?   02670000
         BNO   NOT020                  NO ...                           02680000
         MVC   SSLOAD+46(8),$ECTSS09                                    02690000
         WTO   MF=(E,SSLOAD)                                            02700000
*                                                                       02710000
NOT020   DS    0H                                                       02720000
         L     2,$CSASCS                                                02730000
         USING SCSRPLST,2                                               02740000
         L     3,$CSASCSR                                               02750000
         MVI   SCSFUNC1,0              RESET FUNCTION BYTE1             02760000
         MVI   SCSFUNC2,0              RESET FUNCTION BYTE2             02770000
*                                                                       02780000
         CH    3,=AL2(SCSROK)                                           02790000
         BE    NOT020C                                                  02800000
         CH    3,=AL2(SCSRNTFD)                                         02810000
         BE    NOT021                                                   02820000
         CH    3,=AL2(SCSRNCMP)                                         02830000
         BE    NOT020A                                                  02840000
*                                                                       02850000
         CVD   15,DW                                                    02860000
         OI    DW+7,X'0F'                                               02870000
         UNPK  VG1BAD+47(2),DW                                          02880000
         WTO   MF=(E,VG1BAD)                                            02890000
         B     NOT030                                                   02900000
*                                                                       02910000
NOT020A  DS    0H                                                       02920000
         TM    SCSCOMP2,SCSAUTHC       OBTAIN AUTHORITY OF CONS COMPL.  02930000
         BO    NOT020B                 YES ...                          02940000
         WTO   'CMD055I  OBTAIN AUTHORITY OF CONSOLE FAILED'            02950000
*                                                                       02960000
NOT020B  DS    0H                                                       02970000
         TM    SCSCOMP1,SCSBRDNC       REQ. TO BROADCAST TO SUBSYS C.   02980000
         BO    NOT020B1                YES ...                          02990000
         WTO   'CMD056I  BROADCAST WTOS TO SUBSYSTEMS FAILED'           03000000
         B     NOT020C                                                  03010000
NOT020B1 DS    0H                                                       03020000
         OI    SCSFUNC1,SCSBRDOF                                        03030000
*                                                                       03040000
NOT020C  DS    0H                                                       03050000
         TM    SCSCOMP1,SCSOBTNC       OBTAIN A SUBSYS CONS COMPL. ?    03060000
         BNO   NOT020C1                NO ...                           03070000
         L     1,$CSASCS                                                03080000
         USING SCSRPLST,1                                               03090000
         OI    SCSFUNC1,SCSRELSE                                        03100000
         DROP  1                                                        03110000
         LA    1,$CSASCS                                                03120000
         LINK  EP=IEAVG700             INVOKE SUBSYS CONSOLE SERVICE    03130000
         B     NOT030                                                   03140000
NOT020C1 DS    0H                                                       03150000
         WTO   'CMD057I  ALLOCATION OF SUBSYSTEM CONSOLE FAILED'        03160000
         B     NOT030                                                   03170000
*                                                                       03180000
NOT021   DS    0H                                                       03190000
         WTO   'CMD058I  NO AVAILABLE SUBSYSTEM CONSOLE FOUND'          03200000
*                                                                       03210000
NOT030   DS    0H                                                       03220000
         TM    $ECTFLG3,$ECT3SSS       SUBSYSTEM TO SHARE ?             03230000
         BO    NOT030A                 YES ...                          03240000
*                                                                       03250000
         WTO   'CMD059I  CMD SUBSYSTEM INITIALIZATION FAILED'           03260000
         OI    $ECTFLG3,$ECT3SIF                                        03270000
*                                                                       03280000
NOT030A  DS    0H                                                       03290000
         L     0,$CSALNG                                                03300000
         FREEMAIN R,LV=(0),A=(8)                                        03310000
         TM    $ECTFLG3,$ECT3SSS       SUBSYSTEM TO SHARE ?             03320000
         BO    NOT030B                 YES ...                          03330000
         SR    0,0                                                      03340000
         ST    0,$ECT$CSA              CLEAR A($CSA)                    03350000
*                                                                       03360000
NOT030B  DS    0H                                                       03370000
         TM    $ECTFLG3,$ECT3SSM       LOAD FAILED ?                    03380000
         BO    NOT031                  YES ...                          03390000
         LA    0,$ECTSS09                                               03400000
         DELETE EPLOC=(0)                                               03410000
*                                                                       03420000
NOT031   DS    0H                                                       03430000
         MODESET MODE=PROB,KEY=NZERO                                    03440000
         $APF  OFF                                                      03450002
*                                                                       03460000
         TM    $ECTFLG3,$ECT3SSS       SUBSYSTEM TO SHARE ?             03470000
         BO    RC00                    YES ...                          03480000
*                                                                       03490000
         WTO   MF=(E,SSRCL)                                             03500000
         B     RC08                                                     03510000
*                                                                       03520000
         DROP  8                                                        03530000
*                                                                       03540000
*                                                                       03550000
*                                                                       03560000
         EJECT                                                          03570000
SSTERM   DS    0H                                                       03580000
*                                                                       03590000
         TM    $ECTFLG3,$ECT3SSI       SUBSYS INITIALISED ?             03600000
         BNO   RC04                    NO ...                           03610000
*                                                                       03620000
         TM    $ECTFLG3,$ECT3SSS       SHARED SUBSYSTEM ?               03630000
         BO    SSTRCL                  YES ...                          03640000
*                                                                       03650000
         $APF  ON                                                       03660002
         MODESET MODE=SUP,KEY=ZERO                                      03670000
*                                                                       03680000
         L     8,$ECT$CSA                                               03690000
         USING $CSA,8                                                   03700000
*                                                                       03710000
         L     2,$CSASSCT                                               03720000
         USING SSCT,2                                                   03730000
         SR    0,0                                                      03740000
         ST    0,SSCTSSVT              DISCONNECT SUBSYSTEM             03750000
         ST    0,SSCTSUSE                                               03760000
         ST    0,SSCTSUS2                                               03770000
         WTO   'CMD060I  CMD SUBSYSTEM DISCONNECTED'                    03780000
*                                                                       03790000
SST010   DS    0H                                                       03800000
         L     1,$CSASCS                                                03810000
         USING SCSRPLST,1                                               03820000
         MVI   SCSFUNC1,SCSRELSE+SCSBRDOF                               03830000
         MVI   SCSFUNC2,0                                               03840000
         DROP  1                                                        03850000
         LA    1,$CSASCS                                                03860000
         LINK  EP=IEAVG700             INVOKE SUBSYS CONSOLE SERVICE    03870000
         LTR   15,15                                                    03880000
         BZ    SST010A                                                  03890000
         CVD   15,DW                                                    03900000
         OI    DW+7,X'0F'                                               03910000
         UNPK  VG2BAD+52(2),DW                                          03920000
         WTO   MF=(E,VG2BAD)                                            03930000
         B     SST020                                                   03940000
SST010A  DS    0H                                                       03950000
         WTO   'CMD061I  SUBSYSTEM CONSOLE RELEASED'                    03960000
*                                                                       03970000
SST020   DS    0H                                                       03980000
         L     0,$CSALNG                                                03990000
         FREEMAIN R,LV=(0),A=(8)                                        04000000
*                                                                       04010000
         MODESET MODE=PROB,KEY=NZERO                                    04020000
         $APF  OFF                                                      04030002
*                                                                       04040000
SSTRCL   DS    0H                                                       04050000
         SR    0,0                                                      04060000
         ST    0,$ECT$CSA                                               04070000
         MVI   $ECTFLG3,0                                               04080000
*                                                                       04090000
         WTO   MF=(E,SSRCL)                                             04100000
         B     RC00                                                     04110000
*                                                                       04120000
RC00     DS    0H                                                       04130000
         LA    15,0                                                     04140000
         B     RETURN                                                   04150000
RC04     DS    0H                                                       04160000
         LA    15,4                                                     04170000
         B     RETURN                                                   04180000
RC08     DS    0H                                                       04190000
         LA    15,0                                                     04200000
         B     RETURN                                                   04210000
RC20     DS    0H                                                       04220000
         LA    15,20                                                    04230000
*                                                                       04240000
RETURN   DS    0H                                                       04250000
         LA    1,RSAMODE                                                04260000
         BSM   0,1                     SET AMODE=24                     04270000
RSAMODE  L     13,4(13)                                                 04280000
         RETURN (14,12),T,RC=(15)                                       04290000
         SPACE 5                                                        04300000
*                                                                       04310000
         EJECT                                                          04320000
*---------------------------------------------------------------------* 04330000
*              DECLARATIONS                                             04340000
*---------------------------------------------------------------------* 04350000
*                                                                       04360000
LSA      DS    18A                                                      04370000
DW       DS    D                                                        04380000
WTORECB  DS    F                                                        04390000
REPLY    DS    C                                                        04400000
*                                                                       04410000
SSCONS   WTO   'CMD062I  SUBSYSTEM CONSOLE ALLOCATED, ID=..',          X04420000
               MF=L                                                     04430000
SSLOAD   WTO   'CMD063I  LOAD FAILED FOR SUBSYSTEM MODULE ........',   X04440000
               MF=L                                                     04450000
SSLOGO   WTO   'CMD064I  CMD SUBSYSTEM ACTIVE, SUBSYSTEM NAME=....',   X04460000
               MF=L                                                     04470000
SSWTOR   WTOR  'CMD051A  SUBSYSTEM .... ACTIVE, SHOULD REUSE(Y,N) OR SHX04480000
               ARE(S) ??',REPLY,L'REPLY,WTORECB,MF=L                    04490000
VG1BAD   WTO   'CMD065I  BAD RETURN CODE FROM IEAVG100, RC=..',        X04500000
               MF=L                                                     04510000
VG2BAD   WTO   'CMD066I  RELEASE OF SUBSYSTEM CONSOLE FAILED, RC=..',  X04520000
               MF=L                                                     04530000
SSRCL    WTO   'CMD067I  SUBSYSTEM RESOURCE CLEANUP COMPLETED',        X04540000
               MF=L                                                     04550000
*                                                                       04560000
         $CSA                                                           04570000
         $CVT                                                           04580000
         $RBB                                                           04590000
         $ECT                                                           04600000
         $MTEQU                                                         04610000
*                                                                       04620000
         IKJECT                                                         04630000
         IKJCPPL                                                        04640000
         IKJEFFMT MTDSECT=YES                                           04650000
         CVT   DSECT=YES                                                04660000
         IEECUCM                                                        04670000
         IEFJESCT                                                       04680000
         IEFJSCVT                                                       04690000
         IEFJSSVT                                                       04700000
         IEFJSSOB (WT),CONTIG=YES                                       04710000
         IEZVG100                                                       04720000
         END   CMDSS                                                    04730000
