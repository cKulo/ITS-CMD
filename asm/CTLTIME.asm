CTLTIME  TITLE 'CTLTIME    *TIMEOUT COMMAND PROCESSOR'
CTLTIME  CSECT
         SAVE  (14,12),,CTLTIME-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CTLTIME,10
         LA    15,LSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
*
         ST    1,GFCPPLP
         LR    5,1
         LM    1,4,0(1)
         ST    1,PPLCBUF
         ST    2,PPLUPT
         ST    4,PPLECT
         USING ECT,4
         L     9,ECTUSER
         USING $ECT,9
         LTR   9,9
         BZ    RC20
         DROP  4
*
         LA    15,255
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*                                                                       00002900
         LA    1,PPL
         L     15,$ECTPARS
         BALR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING IKJPARMD,8
*
         CLC   OPTION,=H'1'            OPTION = LIST ?
         BE    LISTTIME
*                                                                       00002900
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
         SPACE 3
SETTIME  DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'602I'
         LH    15,SECONDS+4            LENGTH'PARAMETER
         BCTR  15,0
         L     14,SECONDS              A(PARAMETER)
         EX    15,PACK
         XC    DW,DW
         MVC   DW+4(4),LIMIT
         CVB   15,DW
         M     14,=F'1000000'          GET INTERVAL IN MICROSECONDS
         SLDL  14,12                   SHIFT TO BIT 51
         STM   14,15,$ECTMICS
         MVC   TH,=C'00'
         DP    LIMIT,=P'60'
         UNPK  SS,LIMIT+2(2)
         OI    SS+1,X'F0'
         MVC   LIMIT+2(2),LIMIT
         XC    LIMIT(2),LIMIT
         DP    LIMIT,=P'60'
         UNPK  MM,LIMIT+2(2)
         OI    MM+1,X'F0'
         UNPK  HH,LIMIT(2)
         OI    HH+1,X'F0'
         MVC   $ECTTIME(2),HH
         MVC   $ECTTIME+2(2),MM
         MVC   $ECTTIME+4(2),SS
         MVC   $ECTTIME+6(2),TH
         B     PUTINFOR
         SPACE 3
LISTTIME DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'601I'
         MVC   HH,$ECTTIME
         MVC   MM,$ECTTIME+2
         MVC   SS,$ECTTIME+4
         MVC   TH,$ECTTIME+6
         SPACE 3
PUTINFOR DS    0H
         LA    15,HH
         ST    15,MTINSRT1
         MVI   MTLEN1,11
         L     15,$ECTEFF2
         BALR  14,15
         B     RC00
         DROP  1
         SPACE 3
BADPARS  DS    0H
         ST    15,GFRCODE
         XC    ECB,ECB
         LA    15,ECB
         ST    15,GFECBP
         LINK  EP=IKJEFF19,PARAM=GNRLFAIL
*
RC20     DS    0H
         LA    3,20
         B     RETURN
RC12     DS    0H
         LA    3,12
         B     RETURN
RC00     DS    0H
         LA    3,0
RETURN   DS    0H
         IKJRLSA ANS
         LR    15,3
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         SPACE 3
PACK     PACK  LIMIT,0(0,14)
         DROP  8,9
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
*
CPNAME   DC    CL8'TIMEOUT'
CTL      DC    C'CTL'
*
HH       DS    CL2                     HOUR
         DC    C':'
MM       DS    CL2                     MINUTES
         DC    C':'
SS       DS    CL2                     SECONDS
         DC    C':'
TH       DS    CL2                     TENS AND HUNDRETS OF SECOND
*
DW       DS    D
LIMIT    DS    PL4
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLTIME)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(0)
*
ECB      DC    F'0'
ANS      DC    F'0'
*
GNRLFAIL DS    0A
GFCBPTR  DC    A(0)
GFRCODE  DC    A(0)
GF02PTR  DC    A(0)
GFCALLID DC    X'0015'
GFBITS   DC    X'00'
GFRESV1  DC    X'00'
GFCPPLP  DC    A(0)
GFECBP   DC    A(0)
GFDSNLEN DC    H'0'
GFPGMNL  DC    H'0'
GFDSNP   DC    A(0)
GFPGMNP  DC    A(0)
GFRESV2  DC    A(0)
GFRESV3  DC    A(0)
*
         LTORG
         EJECT
*---------------------------------------------------------------------*
*        COMMAND SYNTAX
*---------------------------------------------------------------------*
*
*     CMD   *TIMEOUT   LIST
*                      LIMIT(....)
*
         SPACE 3
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLTIME  IKJPARM
OPTION   IKJKEYWD DEFAULT='LIST'
         IKJNAME 'LIST'
         IKJNAME 'LIMIT',SUBFLD=LIMITSUB
LIMITSUB IKJSUBF
SECONDS  IKJIDENT 'TIME IN SECONDS',DEFAULT='30',                      X
               UPPERCASE,MAXLNTH=4,FIRST=NUMERIC,OTHER=NUMERIC
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         $ECT  DSECT=YES
*
         IKJECT
*
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CTLTIME
