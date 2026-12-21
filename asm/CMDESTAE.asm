         MACRO                                                          00010000
&NAME    HEX   &OUT,&IN                                                 00020000
         GBLB  &HEX                                                     00030000
         AIF   (&HEX).SECOND                                            00040000
&NAME    B     $$$HEX+32               BRANCH AROUND CONSTANTS          00050000
$$$HEX   DC    XL16'0123456789ABCDEF0123456789ABCDEF'                   00060000
$$HEXTAB DC    CL16'0123456789ABCDEF'                                   00070000
&HEX     SETB  1                                                        00080000
.SECOND  MVC   $$HEX,$$$HEX            MOVE INTO CORE                   00090000
         MVO   $$HEX,&IN                                                00100000
         UNPK  &OUT,$$HEX              CONVERT IN DISPLAYABLE FORM.     00110000
         LA    15,$$HEXTAB             ADDR (TRANSLATE-TABLE)           00120000
         SH    15,=X'00F0'                                              00130000
         TR    &OUT,0(15)                                               00140000
         MEND                                                           00150000
*---------------------------------------------------------------------* 00160000
*        RECOVERY ROUTINES                                            * 00170000
*---------------------------------------------------------------------* 00180000
CMDESTAE AMODE 24                                                       00190000
CMDESTAE RMODE 24                                                       00200000
CMDESTAE CSECT                                                          00210000
         USING *,15                                                     00220000
         B     ESTAE0                                                   00230000
         DC    AL1(L'TITLE)                                             00240000
TITLE    DC    C'CMDESTAE-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS'         00250000
         SPACE 2                                                        00260000
ESTAE0   DS    0H                                                       00270000
         BASR  10,0                                                     00280000
         USING *,10                                                     00290000
         LR    9,14                    SAVE RETURN ADDRESS              00300000
         CH    0,=H'12'                                                 00310000
         BE    NOSDWA                                                   00320000
         LR    3,1                                                      00330000
         USING SDWA,3                                                   00340000
*                                                                       00350000
         STATUS STOP                   SET SUBTASKS NONDISPATCHABLE     00360000
*                                                                       00370000
         L     2,SDWAPARM                                               00380000
         USING $ECT,2                                                   00390000
         OI    $ECTFLG2,$ECT2SDW                                        00400000
*                                                                       00410000
         SR    0,0                                                      00420000
         ICM   0,B'0111',SDWACMPC                                       00430000
         LR    1,0                                                      00440000
         SRL   1,12                                                     00450000
         ST    1,SYS                                                    00460000
         HEX   LINE2+14(3),SYS                                          00470000
         SLL   0,20                                                     00480000
         SRL   0,20                                                     00490000
         CVD   0,DW                                                     00500000
         OI    DW+7,X'0F'                                               00510000
         UNPK  LINE2+19(4),DW+5(3)                                      00520000
*                                                                       00530000
         HEX   LINE3+6(8),SDWAEC1(4)                                    00540000
         HEX   LINE3+15(8),SDWAEC1+4(4)                                 00550000
         HEX   LINE3+29(1),SDWAILC1                                     00560000
         HEX   LINE3+36(2),SDWAICD1                                     00570000
*                                                                       00580000
         MVC   LINE4+10(8),SDWANAME                                     00590000
         HEX   LINE4+25(8),SDWAEPA                                      00600000
         L     0,SDWAEC1+4                                              00610000
         S     0,SDWAEPA                                                00620000
         ST    0,OFFSET                                                 00630000
         HEX   LINE4+41(8),OFFSET                                       00640000
*                                                                       00650000
         HEX   LINE5+14(8),SDWAGRSV(4)                                  00660000
         HEX   LINE5+23(8),SDWAGRSV+4(4)                                00670000
         HEX   LINE5+32(8),SDWAGRSV+8(4)                                00680000
         HEX   LINE5+41(8),SDWAGRSV+12(4)                               00690000
*                                                                       00700000
         HEX   LINE6+14(8),SDWAGRSV+16(4)                               00710000
         HEX   LINE6+23(8),SDWAGRSV+20(4)                               00720000
         HEX   LINE6+32(8),SDWAGRSV+24(4)                               00730000
         HEX   LINE6+41(8),SDWAGRSV+28(4)                               00740000
*                                                                       00750000
         HEX   LINE7+14(8),SDWAGRSV+32(4)                               00760000
         HEX   LINE7+23(8),SDWAGRSV+36(4)                               00770000
         HEX   LINE7+32(8),SDWAGRSV+40(4)                               00780000
         HEX   LINE7+41(8),SDWAGRSV+44(4)                               00790000
*                                                                       00800000
         HEX   LINE8+14(8),SDWAGRSV+48(4)                               00810000
         HEX   LINE8+23(8),SDWAGRSV+52(4)                               00820000
         HEX   LINE8+32(8),SDWAGRSV+56(4)                               00830000
         HEX   LINE8+41(8),SDWAGRSV+60(4)                               00840000
*                                                                       00850000
         B     EST000                                                   00860000
*                                                                       00870000
*                                                                       00880000
NOSDWA   DS    0H                                                       00890000
         USING $ECT,2                                                   00900000
         NI    $ECTFLG2,255-$ECT2SDW                                    00910000
*                                                                       00920000
         LR    3,1                                                      00930000
         SRL   3,12                                                     00940000
         ST    3,SYS                                                    00950000
         HEX   LINE2+14(3),SYS                                          00960000
         SLL   1,20                                                     00970000
         SRL   1,20                                                     00980000
         CVD   1,DW                                                     00990000
         OI    DW+7,X'0F'                                               01000000
         UNPK  LINE2+19(4),DW+5(3)                                      01010000
*                                                                       01020000
         STATUS STOP                   SET SUBTASKS NONDISPATCHABLE     01030000
*                                                                       01040000
EST000   DS    0H                                                       01050000
*                                                                       01060000
         WTO   MF=(E,SYMPTOM)                                           01070000
*                                                                       01080000
         TM    $ECTFLG1,$ECTAPF        APF AUTHORITY AVAILABLE ?        01090000
         BNO   EST999A                 NO ...                           01100000
         TM    $ECTFLG3,$ECT3SSS       SHARING CMD SUBSYSTEM ?          01110000
         BO    EST999A                 YES ...                          01120000
*                                                                       01130000
         L     15,$ECTAPF1                                              01140000
         BALR  14,15                                                    01150000
         MODESET MODE=SUP,KEY=ZERO     SOME SPINACH FOR POPEYE          01160000
*                                                                       01170000
         BALR  1,0                                                      01180000
         LTR   1,1                     TEST AMODE INIDICATOR            01190000
         BM    AMODE31                 AMODE=31                         01200000
AMODE24  DS    0H                                                       01210000
         OI    $ECTFLG2,$ECT2A24                                        01220000
         L     1,AMODE31A                                               01230000
         BSM   0,1                     SET AMODE=31                     01240000
AMODE31A DC    A(AMODE31+X'80000000')                                   01250000
AMODE31  DS    0H                                                       01260000
*                                                                       01270000
         L     8,$ECT$CSA                                               01280000
         USING $CSA,8                                                   01290000
         LTR   8,8                                                      01300000
         BZ    EST999                                                   01310000
*                                                                       01320000
EST010   DS    0H                                                       01330000
         L     1,$CSASSCT                                               01340000
         USING SSCT,1                                                   01350000
         LTR   1,1                                                      01360000
         BZ    EST020                                                   01370000
         SR    0,0                                                      01380000
         ST    0,SSCTSSVT              DISCONNECT SUBSYSTEM             01390000
         ST    0,SSCTSUSE                                               01400000
         ST    0,SSCTSUS2                                               01410000
         DROP  1                                                        01420000
         WTO   'CMD068I  CMD SUBSYSTEM DISCONNECTED BY ERROR RECOVERY RX01430000
               OUTINE'                                                  01440000
*                                                                       01450000
EST020   DS    0H                                                       01460000
         L     1,$CSASCS                                                01470000
         USING SCSRPLST,1                                               01480000
         LTR   1,1                                                      01490000
         BZ    EST030                                                   01500000
         TM    SCSCOMP1,SCSOBTNC       SUBSYSTEM CONSOLE OBTAINED ?     01510000
         BNO   EST030                  NO ...                           01520000
         MVI   SCSFUNC1,SCSRELSE+SCSBRDOF                               01530000
         DROP  1                                                        01540000
         LA    1,$CSASCS                                                01550000
         LINK  EP=IEAVG700             INVOKE SUBSYS CONSOLE SERVICE    01560000
         WTO   'CMD069I  SUBSYSTEM CONSOLE RELEASED BY ERROR RECOVERY RX01570000
               OUTINE'                                                  01580000
EST030   DS    0H                                                       01590000
         L     0,$CSALNG                                                01600000
         FREEMAIN R,LV=(0),A=(8)                                        01610000
         SR    0,0                                                      01620000
         ST    0,$ECT$CSA                                               01630000
         MVI   $ECTFLG3,0                                               01640000
*                                                                       01650000
EST999   DS    0H                                                       01660000
         MODESET MODE=PROB,KEY=NZERO                                    01670000
         L     15,$ECTAPF0                                              01680000
         BALR  14,15                                                    01690000
*                                                                       01700000
EST999A  DS    0H                                                       01710000
         TM    $ECTFLG2,$ECT2A24       SET AMODE=24 REQUIRED ?          01720000
         BNO   EST999B                 NO ...                           01730000
         LA    1,EST999B                                                01740000
         BSM   0,1                     SET AMODE=24                     01750000
*                                                                       01760000
EST999B  DS    0H                                                       01770000
         WTO   'CMD070I  RESOURCE CLEANUP COMPLETED BY ERROR RECOVERY RX01780000
               OUTINE'                                                  01790000
         TM    $ECTFLG2,$ECT2SDW       SDWA TO FREE                     01800000
         BO    SETRP                                                    01810000
*                                                                       01820000
         LA    0,0                     CONTINUE WITH TERMINATION        01830000
         LA    15,4                                                     01840000
         BR    9                                                        01850000
*                                                                       01860000
SETRP    DS    0H                                                       01870000
         SETRP RC=0,WKAREA=(3)                                          01880000
         BR    9                                                        01890000
*                                                                       01900000
         LTORG                                                          01910000
*                                                                       01920000
DW       DS    D                                                        01930000
SYS      DS    F                                                        01940000
USER     DS    F                                                        01950000
OFFSET   DS    F                                                        01960000
$$HEX    DS    CL16                                                     01970000
*                                                                       01980000
SYMPTOM  WTO   ('CMD071E   CMDESTAE SYMPTOM DUMP OUTPUT',L),           X01990000
               (' ABEND CODE  S... U....',D),                          X02000000
               (' PSW  ........ ........  ILC . INTC ..',D),           X02010000
               ('   MODULE=........  ADDR=........ OFFSET=........',D),X02020000
               ('   GPR  0-3   ........ ........ ........ ........',D),X02030000
               ('   GPR  4-7   ........ ........ ........ ........',D),X02040000
               ('   GPR  8-11  ........ ........ ........ ........',D),X02050000
               ('   GPR 12-15  ........ ........ ........ ........',D),X02060000
               ('END OF SYMPTOM DUMP',DE),MF=L                          02070000
*                                                                       02080000
LINE1    EQU   SYMPTOM+4,38                                             02090000
LINE2    EQU   LINE1+L'LINE1+4+4,23                                     02100000
LINE3    EQU   LINE2+L'LINE2+4,38                                       02110000
LINE4    EQU   LINE3+L'LINE3+4,49                                       02120000
LINE5    EQU   LINE4+L'LINE4+4,49                                       02130000
LINE6    EQU   LINE5+L'LINE5+4,49                                       02140000
LINE7    EQU   LINE6+L'LINE6+4,49                                       02150000
LINE8    EQU   LINE7+L'LINE7+4,49                                       02160000
LINE9    EQU   LINE8+L'LINE8+4,19                                       02170000
*                                                                       02180000
         $ECT                                                           02190000
         $CSA                                                           02200000
         $CVT                                                           02210000
         $RBB                                                           02220000
*                                                                       02230000
         CVT   DSECT=YES                                                02240000
         IEFJESCT                                                       02250000
         IEFJSCVT                                                       02260000
         IEFJSSVT                                                       02270000
         IEZVG100                                                       02280000
         IHASDWA DSECT=YES                                              02290000
*                                                                       02300000
         END   CMDESTAE                                                 02310000
