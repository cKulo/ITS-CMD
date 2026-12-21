CMDSSM09 AMODE 31                                                       00010000
CMDSSM09 RMODE ANY                                                      00020000
CMDSSM09 CSECT                                                          00030000
         SAVE  (14,12),,CMDSSM09-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS   00040000
         LR    10,15                   LOAD FIRST BASE REGISTER         00050000
         USING CMDSSM09,10                                              00060000
         LR    3,1                     A(SSOB)                          00070000
         USING SSOB,3                                                   00080000
*                                                                       00090000
         GETMAIN R,LV=CORELNG                                           00100000
         ST    13,4(1)                                                  00110000
         ST    1,8(13)                                                  00120000
         LR    13,1                                                     00130000
         USING CORE,13                                                  00140000
*                                                                       00150000
         L     4,SSOBINDV              A(FUNCTION DEPENDENT AREA)       00160000
         USING SSWTBGN,4                                                00170000
*                                                                       00180000
GSSCT    DS    0H                                                       00190000
         L     2,16                                                     00200000
         USING CVT,2                                                    00210000
         L     2,CVTJESCT                                               00220000
         USING JESCT,2                                                  00230000
         L     2,JESSSCT          POINT TO HEAD OF SSCT                 00240000
         USING SSCT,2                                                   00250000
GSSCT010 DS    0H                                                       00260000
         L     2,SSCTSCTA                                               00270000
         LTR   2,2                                                      00280000
         BZ    GSSCT020                UPS, I DO NOT EXIST              00290000
         CLC   SSCTSNAM,=CL4'CMD'                                       00300000
         BE    GSSCT030                                                 00310000
         B     GSSCT010                                                 00320000
GSSCT020 DS    0H                                                       00330000
         B     RTOK                    AMI, GO HOME !                   00340000
GSSCT030 DS    0H                                                       00350000
         L     2,SSCTSUSE                                               00360000
         USING $CVT,2                                                   00370000
         LTR   2,2                                                      00380000
         BNZ   VWQE                                                     00390000
         B     RTOK                                                     00400000
*                                                                       00410000
VWQE     DS    0H                                                       00420000
         L     5,SSWTWQE                                                00430000
         USING WQE,5                                                    00440000
         SR    0,0                                                      00450000
         IC    0,WMJMUID                                                00460000
         CH    0,$CVTCNID                                               00470000
         BE    VWQE010                                                  00480000
         B     RTOK                                                     00490000
VWQE010  DS    0H                                                       00500000
         TM    $CVTFLG1,$CVT1CMD       ECHO COMMAND RESPONSE ?          00510000
         BO    VWQE012                 YES ...                          00520000
         B     RTOK                                                     00530000
VWQE012  DS    0H                                                       00540000
         L     6,SSWTMIN                                                00550000
         LTR   6,6                                                      00560000
         BNZ   MINORWQE                                                 00570000
*                                                                       00580000
MAJORWQE DS    0H                                                       00590000
         LA    15,WMJMTXT                                               00600000
         LH    1,WMJMTXTL                                               00610000
         BAS   9,COPYRB                                                 00620000
         TM    WMJMLTY1,WMJMLTYD       END LINE ?                       00630000
         BO    XMPOST                  YES ...                          00640000
         B     OKNH                                                     00650000
*                                                                       00660000
MINORWQE DS    0H                                                       00670000
         L     5,SSWTMIN                                                00680000
         TM    WMNMML2,WMNMML2H        LINE 2 AVAILABLE FOR USE ?       00690000
         BNO   MINW020                 NO ... LINE 2 HAS CURRENT TEXT   00700000
MINW010  DS    0H                                                       00710000
         LA    15,WMNMTXT1                                              00720000
         SR    1,1                                                      00730000
         IC    1,WMNMTL1                                                00740000
         BAS   9,COPYRB                                                 00750000
         TM    WMNMLT1,WMNMLT1D        END LINE ?                       00760000
         BO    XMPOST                  YES ...                          00770000
         B     OKNH                                                     00780000
*                                                                       00790000
MINW020  DS    0H                                                       00800000
         LA    15,WMNMTXT2                                              00810000
         SR    1,1                                                      00820000
         IC    1,WMNMTL2                                                00830000
         BAS   9,COPYRB                                                 00840000
         TM    WMNMLT2,WMNMLT2D        END LINE ?                       00850000
         BO    XMPOST                  YES ...                          00860000
         B     OKNH                                                     00870000
         DROP  5                                                        00880000
*                                                                       00890000
XMPOST   DS    0H                                                       00900000
         L     8,$CVT$RBB                                               00910000
         USING $RBB,8                                                   00920000
         LTR   8,8                                                      00930000
         BZ    XMP010                                                   00940000
         LA    1,$RBBXECB                                               00950000
         L     5,$RBBASCB                                               00960000
         NI    $CVTFLG1,255-$CVT1CMD                                    00970000
         POST  (1),ASCB=(5),ERRET=XMP010,MF=(E,POSTL)                   00980000
XMP010   DS    0H                                                       00990000
         DROP  8                                                        01000000
*                                                                       01010000
RTOK     DS    0H                                                       01020000
         LA    0,SSWTRTOK              DISPLAY WTO AND HARDCOPY IT      01030000
         B     RETURN                                                   01040000
OKNH     DS    0H                                                       01050000
         LA    0,SSWTOKNH              DISPLAY WTO AND DON'T HARDCOPY   01060000
*                                                                       01070000
RETURN   DS    0H                                                       01080000
         ST    0,SSOBRETN              SET RETURN CODE                  01090000
         DROP  2,3,4                                                    01100000
         LR    2,13                                                     01110000
         L     13,4(13)                                                 01120000
         FREEMAIN R,LV=CORELNG,A=(2)                                    01130000
         RETURN (14,12),T,RC=0                                          01140000
         SPACE 5                                                        01150000
*                                                                       01160000
COPYRB   DS    0H                                                       01170000
*                                                                       01180000
*        R2    A($CVT)                                                  01190000
*        R9    RETURN ADDRESS                                           01200000
*        R15   A(TEXT)                                                  01210000
*        R1    L'TEXT                                                   01220000
*                                                                       01230000
*        DESTROYS R0,R1,R8,R14                                          01240000
*                                                                       01250000
         USING $CVT,2                                                   01260000
         L     8,$CVT$RBB                                               01270000
         USING $RBB,8                                                   01280000
         LTR   8,8                                                      01290000
         BNZ   CRB022                                                   01300000
         B     RTOK                                                     01310000
CRB022   DS    0H                                                       01320000
         SR    14,14                                                    01330000
         ICM   14,B'0111',$RBBLN       GET LENGTH OF BLOCK              01340000
         LA    0,0(14,8)               POINT AFTER $RBB                 01350000
         L     14,$RBBFBUF             GET A(FIRST BUFFER)              01360000
         LA    14,4(1,14)              ADD LENGTH OF TEXT + LL + OFF    01370000
         CR    0,14                    SUFFICIENT SPACE IN BLOCK ?      01380000
         BL    XMPOST                  NO ...                           01390000
         L     14,$RBBFBUF             GET A(FREE BUFFER)               01400000
         USING $RBBBUF,14                                               01410000
         LA    0,4(,1)                 GET LENGTH OF TEXT + LL + OFF    01420000
         STH   0,$RBBBUFL              SET BUFFER LENGTH                01430000
         SR    0,0                                                      01440000
         STH   0,$RBBBUFO              CLEAR OFFSET                     01450000
         LA    14,$RBBBUFD                                              01460000
         DROP  14                                                       01470000
         BCTR  1,0                                                      01480000
         EX    1,MVC                                                    01490000
         LA    14,1(1,14)                                               01500000
         ST    14,$RBBFBUF             SET A(NEXT FREE BUFFER)          01510000
         LH    1,$RBBNBUF                                               01520000
         LA    1,1(,1)                                                  01530000
         STH   1,$RBBNBUF                                               01540000
         BR    9                                                        01550000
         DROP  2,8                                                      01560000
         EJECT                                                          01570000
*---------------------------------------------------------------------* 01580000
*              DECLARATIONS                                             01590000
*---------------------------------------------------------------------* 01600000
*                                                                       01610000
MVC      MVC   0(0,14),0(15)                                            01620000
*                                                                       01630000
CORE     DSECT                                                          01640000
CRLSA    DS    18A                                                      01650000
POSTL    POST  MF=L                                                     01660000
CORELNG  EQU   *-CORE                                                   01670000
*                                                                       01680000
         $CVT                                                           01690000
         $RBB                                                           01700000
*                                                                       01710000
         CVT   DSECT=YES                                                01720000
         IEFJESCT                                                       01730000
         IEFJSCVT                                                       01740000
         IEFJSSOB (WT),CONTIG=NO                                        01750000
         IHAWQE                                                         01760000
         IHAORE                                                         01770000
*                                                                       01780000
         END   CMDSSM09                                                 01790000
