CTLCNTL  TITLE 'CTLCNTL    *STATUS COMMAND PROCESSOR'
CTLCNTL  CSECT
         SAVE  (14,12),,CTLCNTL-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CTLCNTL,10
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
         CLC   OPTION,=H'1'            OPTION = FID ?
         BE    SETFID
         CLC   OPTION,=H'2'            OPTION = NOFID ?
         BE    SETNFID
         B     RC00
*
SETFID   DS    0H
         NI    $ECTCON1,FF-$ECTNFID
         OI    $ECTCON1,$ECTFID
         B     RC00
*
SETNFID  DS    0H
         NI    $ECTCON1,FF-$ECTFID
         OI    $ECTCON1,$ECTNFID
         B     RC00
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
RC00     DS    0H
         LA    3,0
RETURN   DS    0H
         IKJRLSA ANS
         LR    15,3
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         SPACE 3
         DROP  8,9
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
*
CPNAME   DC    CL8'CONTROL'
CTL      DC    C'CTL'
*
FF       EQU   X'FF'
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLCNTL)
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
*     CMD   *CONTROL   FID
*                      NOFID
*
         SPACE 3
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLCNTL  IKJPARM
OPTION   IKJKEYWD
         IKJNAME 'FID'
         IKJNAME 'NOFID'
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
         END   CTLCNTL
