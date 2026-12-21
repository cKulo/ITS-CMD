CTLSTAT  TITLE 'CTLSTAT    *STATUS COMMAND PROCESSOR'
CTLSTAT  CSECT
         SAVE  (14,12),,CTLSTAT-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CTLSTAT,10
         LA    15,LSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
*
         ST    1,GFCPPLP
         LM    1,4,0(1)
         ST    1,PPLCBUF
         ST    2,PPLUPT
         ST    4,PPLECT
         USING ECT,4
         L     9,ECTUSER
         USING $ECT,9
         DROP  4
*
         LA    15,255
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*                                                                       00002900
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
*                                                                       00002900
         LA    1,PPL
         L     15,$ECTPARS
         BALR  14,15
*
         LTR   15,15
         BNZ   BADPARS
*
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'710N'
LISTARE  DS    0H
         LA    15,=C'AREA'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
         L     15,$ECTAREC
         LTR   15,15
         BZ    LISTARE1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTAREC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTARE1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTDBD  DS    0H
         LA    15,=C'DBD'
         ST    15,MTINSRT1
         MVI   MTLEN1,3
         MVI   MTMSGID+3,C'N'
         L     15,$ECTDBDC
         LTR   15,15
         BZ    LISTDBD1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTDBDC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTDBD1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTDAT  DS    0H
         LA    15,=C'DBS'
         ST    15,MTINSRT1
         MVI   MTLEN1,3
         MVI   MTMSGID+3,C'N'
         L     15,$ECTDATC
         LTR   15,15
         BZ    LISTDAT1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTDATC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTDAT1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTLIN  DS    0H
         LA    15,=C'LINE'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
         MVI   MTMSGID+3,C'N'
         L     15,$ECTLINC
         LTR   15,15
         BZ    LISTLIN1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTLINC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTLIN1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTLNK  DS    0H
         LA    15,=C'LINK'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
         MVI   MTMSGID+3,C'N'
         L     15,$ECTLNKC
         LTR   15,15
         BZ    LISTLNK1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTLNKC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTLNK1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTLTE  DS    0H
         LA    15,=C'LTERM'
         ST    15,MTINSRT1
         MVI   MTLEN1,5
         MVI   MTMSGID+3,C'N'
         L     15,$ECTLTEC
         LTR   15,15
         BZ    LISTLTE1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTLTEC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTLTE1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTMSN  DS    0H
         LA    15,=C'MSNAME'
         ST    15,MTINSRT1
         MVI   MTLEN1,6
         MVI   MTMSGID+3,C'N'
         L     15,$ECTMSNC
         LTR   15,15
         BZ    LISTMSN1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTMSNC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTMSN1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTNOD  DS    0H
         LA    15,=C'NODE'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
         MVI   MTMSGID+3,C'N'
         L     15,$ECTNODC
         LTR   15,15
         BZ    LISTNOD1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTNODC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTNOD1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTPRO  DS    0H
         LA    15,=C'PROGRAM'
         ST    15,MTINSRT1
         MVI   MTLEN1,7
         MVI   MTMSGID+3,C'N'
         L     15,$ECTPROC
         LTR   15,15
         BZ    LISTPRO1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTPROC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTPRO1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTPSB  DS    0H
         LA    15,=C'PSB'
         ST    15,MTINSRT1
         MVI   MTLEN1,3
         MVI   MTMSGID+3,C'N'
         L     15,$ECTPSBC
         LTR   15,15
         BZ    LISTPSB1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTPSBC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTPSB1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTRTC  DS    0H
         LA    15,=C'RTCODE'
         ST    15,MTINSRT1
         MVI   MTLEN1,6
         MVI   MTMSGID+3,C'N'
         L     15,$ECTRTCC
         LTR   15,15
         BZ    LISTRTC1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTRTCC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTRTC1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTTRA  DS    0H
         LA    15,=C'TRAN'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
         MVI   MTMSGID+3,C'N'
         L     15,$ECTTRAC
         LTR   15,15
         BZ    LISTTRA1
         MVI   MTMSGID+3,C'I'
         LA    15,$ECTTRAC
         ST    15,MTINSRT2
         MVI   MTLEN2,128+4
LISTTRA1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
         SPACE 3
LISTAPPL DS    0H
         MVC   MTMSGID,=C'720I'
         LA    15,$ECTGRPS
         ST    15,MTINSRT1
         MVI   MTLEN1,128+2
         L     15,$ECTEFF2
         BALR  14,15
LISTUUPT DS    0H
         MVC   MTMSGID,=C'721U'
         LA    15,$ECTUUPT
         ST    15,MTINSRT1
         MVI   MTLEN1,128+2
         L     15,$ECTEFF2
         BALR  14,15
LISTGUPT DS    0H
         MVC   MTMSGID,=C'721G'
         LA    15,$ECTGUPT
         ST    15,MTINSRT1
         MVI   MTLEN1,128+2
         L     15,$ECTEFF2
         BALR  14,15
LISTDUPT DS    0H
         MVC   MTMSGID,=C'721D'
         MVI   MTLEN1,0
         L     15,$ECTDUPT
         LTR   15,15
         BNZ   LISTDPT1
         LA    15,=C' NOT'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
LISTDPT1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTTINT DS    0H
         MVC   MTMSGID,=C'722I'
         LA    15,$ECTTINT
         ST    15,MTINSRT1
         MVI   MTLEN1,128+4
         L     15,$ECTEFF2
         BALR  14,15
LISTTRMP DS    0H
         MVC   MTMSGID,=C'723I'
         LA    15,$ECTTRMP
         ST    15,MTINSRT1
         MVI   MTLEN1,128+4
         L     15,$ECTEFF2
         BALR  14,15
LISTAOIP DS    0H
         MVC   MTMSGID,=C'724I'
         LA    15,$ECTAOIP
         ST    15,MTINSRT1
         MVI   MTLEN1,128+4
         L     15,$ECTEFF2
         BALR  14,15
LISTAOII DS    0H
         MVC   MTMSGID,=C'725I'
         LA    15,$ECTAOII
         ST    15,MTINSRT1
         MVI   MTLEN1,128+4
         L     15,$ECTEFF2
         BALR  14,15
LISTSKIP DS    0H
         MVC   MTMSGID,=C'726I'
         LA    15,$ECTSKIP
         ST    15,MTINSRT1
         MVI   MTLEN1,128+4
         L     15,$ECTEFF2
         BALR  14,15
LISTAPF  DS    0H
         MVC   MTMSGID,=C'727I'
         MVI   MTLEN1,0
         TM    $ECTFLG1,$ECTAPF
         BO    LISTAPF1
         LA    15,=C' NOT'
         ST    15,MTINSRT1
         MVI   MTLEN1,4
LISTAPF1 DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTCIOL DS    0H
         MVC   MTMSGID,=C'728I'
         LA    15,$ECTCIOL
         ST    15,MTINSRT1
         MVI   MTLEN1,128+2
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
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
*
CPNAME   DC    CL8'STATUS'
CTL      DC    C'CTL'
*
FF       EQU   X'FF'
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLSTAT)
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
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLSTAT  IKJPARM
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
         END   CTLSTAT
