CTLMASK  TITLE 'CTLMASK    *MASK COMMAND PROCESSOR'
CTLMASK  CSECT
         SAVE  (14,12),,CTLMASK-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CTLMASK,10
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
*
         LA    1,PPL
         L     15,$ECTPARS
         BALR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING IKJPARMD,8
*
         CLC   ALPHA,=H'1'             KEYWORD SPECIFIED ?
         BE    CALLCS                  YES ...
         CLC   NUMERIC,=H'1'           KEYWORD SPECIFIED ?
         BE    CALLCS                  YES ...
         CLC   ALPHANUM,=H'1'          KEYWORD SPECIFIED ?
         BE    CALLCS                  YES ...
         CLC   ANY,=H'1'               KEYWORD SPECIFIED ?
         BE    CALLCS                  YES ...
         B     MASKLIST                LIST VALUES
*
CALLCS   DS    0H
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
*
MASKA    DS    0H
         CLC   ALPHA,=H'1'             KEYWORD SPECIFIED ?
         BNE   MASKN                   NO ...
         L     1,ALPHAID               A(MASK BYTE ENTERED AT TERMINAL)
         MVC   $ECTMA,0(1)             SET BYTE IN $ECT
MASKN    DS    0H
         CLC   NUMERIC,=H'1'           KEYWORD SPECIFIED ?
         BNE   MASKAN                  NO ...
         L     1,NUMID                 A(MASK BYTE ENTERED AT TERMINAL)
         MVC   $ECTMN,0(1)             SET BYTE IN $ECT
MASKAN   DS    0H
         CLC   ALPHANUM,=H'1'          KEYWORD SPECIFIED ?
         BNE   MASKANY                 NO ...
         L     1,ANUMID                A(MASK BYTE ENTERED AT TERMINAL)
         MVC   $ECTMAN,0(1)            SET BYTE IN $ECT
MASKANY  DS    0H
         CLC   ANY,=H'1'               KEYWORD SPECIFIED ?
         BNE   MASKLIST                NO ...
         L     1,ANYID                 A(MASK BYTE ENTERED AT TERMINAL)
         MVC   $ECTMANY,0(1)           SET BYTE IN $ECT
*
MASKLIST DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'401I'
*
         LA    14,=C'ALPHABETIC'
         ST    14,MTINSRT1
         MVI   MTLEN1,10
         LA    14,$ECTMA
         ST    14,MTINSRT2
         MVI   MTLEN2,1
         L     15,$ECTEFF2
         BALR  14,15
*
         LA    14,=C'NUMERIC'
         ST    14,MTINSRT1
         MVI   MTLEN1,7
         LA    14,$ECTMN
         ST    14,MTINSRT2
         MVI   MTLEN2,1
         L     15,$ECTEFF2
         BALR  14,15
*
         LA    14,=C'ALPHANUMERIC'
         ST    14,MTINSRT1
         MVI   MTLEN1,12
         LA    14,$ECTMAN
         ST    14,MTINSRT2
         MVI   MTLEN2,1
         L     15,$ECTEFF2
         BALR  14,15
*
         LA    14,=C'ANY'
         ST    14,MTINSRT1
         MVI   MTLEN1,3
         LA    14,$ECTMANY
         ST    14,MTINSRT2
         MVI   MTLEN2,1
         L     15,$ECTEFF2
         BALR  14,15
*
         B     RC00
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
CPNAME   DC    CL8'MASK'
CTL      DC    C'CTL'
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLMASK)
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
*        CMD   *MASK   ALPHA()
*                      NUMERIC(#)
*                      ALPHANUM(=)
*                      ANY(*)
*
*
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLMASK  IKJPARM
ALPHA    IKJKEYWD
         IKJNAME 'ALPHA',SUBFLD=ALPHASF
NUMERIC  IKJKEYWD
         IKJNAME 'NUMERIC',SUBFLD=NUMSF
ALPHANUM IKJKEYWD
         IKJNAME 'ALPHANUM',SUBFLD=ANUMSF
ANY      IKJKEYWD
         IKJNAME 'ANY',SUBFLD=ANYSF
*
ALPHASF  IKJSUBF
ALPHAID  IKJIDENT 'MASK BYTE FOR ALPHABETIC CHARACTER',UPPERCASE,      X
               FIRST=ANY,MAXLNTH=1,DEFAULT=''
NUMSF    IKJSUBF
NUMID    IKJIDENT 'MASK BYTE FOR NUMERIC CHARACTER',UPPERCASE,         X
               FIRST=ANY,MAXLNTH=1,DEFAULT='#'
ANUMSF   IKJSUBF
ANUMID   IKJIDENT 'MASK BYTE FOR ALPHANUMERIC CHARACTER',UPPERCASE,    X
               FIRST=ANY,MAXLNTH=1,DEFAULT='%'
ANYSF    IKJSUBF
ANYID    IKJIDENT 'MASK BYTE FOR ANY CHARACTERS',UPPERCASE,            X
               FIRST=ANY,MAXLNTH=1,DEFAULT='*'
*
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
         END   CTLMASK
