CMDMVS   TITLE 'CMDMVS      ISSUE OS COMMANDS'
CMDMVS   AMODE 24
CMDMVS   RMODE 24
CMDMVS   CSECT
         SAVE  (14,12),,CMDMVS-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15                   LOAD FIRST BASE REGISTER
         USING CMDMVS,10
         LA    15,LSA
         ST    15,8(13)                SAVE IN HSA
         ST    13,4(15)                SAVE IN LSA
         LR    13,15
*
         LR    8,1
         USING CPPL,8
         L     9,CPPLECT
         USING ECT,9
         L     9,ECTUSER
         USING $ECT,9                  ESTABLISH PERM. BASE FOR $ECT
         LTR   9,9                     $ECT AVAILABLE ?
         BZ    RC20                    NO ...
*
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BNO   RC20                    NO ...
*
         LR    2,8                     A(CPPL)
         L     3,$ECTCUPT              A($UPT)
         L     15,$ECTVCS
         CALL  (15),((2),MVS,(3),CPNAME),VL CHECK SECURITY
         LTR   15,15                   AUTHORIZED ?
         BNZ   RC12                    NO ...
*
         BALR  1,0
         LTR   1,1                     TEST AMODE INIDICATOR
         BM    AMODE31                 AMODE=31
AMODE24  DS    0H
         L     1,=A(AMODE31+X'80000000')
         BSM   0,1
AMODE31  DS    0H
*
         L     2,CPPLCBUF
         USING CBUF,2
         LA    1,CRSPL
         USING CSPL,1
         MVC   CSPLUPT,CPPLUPT
         MVC   CSPLECT,CPPLECT
         LA    0,TSECB
         ST    0,CSPLECB
         LA    0,NOSYNTAX
         ST    0,CSPLFLG
         LA    0,CRSOA
         ST    0,CSPLOA
         MVC   CSPLCBUF,CPPLCBUF
         DROP  1
*
         XC    TSECB,TSECB             CLEAR ECB
         XC    CBUFOFF,CBUFOFF
         L     1,16
         L     15,CVTSCAN-CVT(1)
         LA    1,CRSPL
         BALR  14,15
*
         LA    0,200
         ST    0,HSECS                 SET DEFAULT WAIT TIME
*
         LA    15,CBUFDATA
         AH    15,CBUFOFF
         CLI   0(15),C'0'
         BL    COPYBUF
         CLI   0(15),C'9'
         BH    COPYBUF
         CLI   1(15),C' '
         BNE   COPYBUF
*
         LH    1,CBUFOFF
         LA    1,2(1)
         STH   1,CBUFOFF
         PACK  DW,0(1,15)
         CVB   0,DW
         MH    0,=H'100'
         ST    0,HSECS
*
COPYBUF  DS    0H
         LA    14,CMD
         LA    15,CBUFDATA
         AH    15,CBUFOFF
         LH    1,CBUFLL
         SH    1,CBUFOFF
         STC   1,LL
         SH    1,=H'5'
         EX    1,MVC
         DROP  2
*
         TM    $ECTFLG3,$ECT3SSI       SUBSYS INITIALISED ?
         BO    ECHOMODE                YES ...
*
         $APF  ON,LOCK=APFLOCK
         MODESET MODE=SUP,KEY=ZERO
*
         LA    1,OSCMD                                                  00130000
         LA    0,0   **********        INSERT AUTHORITY ?!?!?!?!?
*        LH    0,$CVTCNID                                               00140001
         SVC   34                                                       00160000
*
         MODESET MODE=PROB,KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
         B     RC04                    RETURN WITHOUT RESPONSE
*
ECHOMODE DS    0H
         L     3,$ECT$CSA
         USING $CSA,3
*
         LA    2,$CSAQNAM
         LA    4,$CSARNAM
         LH    5,$CSARNML
         ENQ   ((2),(4),E,(5),SYSTEM),RET=NONE
         OI    $ECTFLG3,$ECT3ENQ
*
         L     5,$CSA$CVT
         USING $CVT,5
         DROP  3
*
         $APF  ON,LOCK=APFLOCK
         MODESET MODE=SUP,KEY=ZERO
*
         L     4,$CVT$RBB              GET A(RESPONSE BUFFER BLOCK)
         USING $RBB,4
         LA    0,$RBBABUF
         ST    0,$RBBFBUF              SET A(FREE BUFFER)
         LA    0,0
         STH   0,$RBBNBUF              RESET NUMBER OF BUFFERS
*
         L     1,16                    A(CVT)                           00010000
         L     1,0(,1)                 A(TCB WORDS)                     00020000
         L     1,12(,1)                A(CURRENT ASCB)                  00030000
         ST    1,$RBBASCB              SET ASCB FOR XMPOST              00040000
*
         SR    0,0
         LA    1,$RBBXECB              A(ECB)
         LA    2,TXECB                 A(ECB)
         ST    0,0(,1)                 CLEAR ECB
         ST    0,0(,2)                 CLEAR ECB
         LA    0,X'80'
         SLL   0,24
         OR    2,0                     SET HIGHORDER BIT
         STM   1,2,ECBL
*
         L     14,$ECTCUPT             A(CURRENT $UPT)
         USING $UPT,14
         L     1,$CVTUCM               A(UCM)
         USING UCMLIST,1
         MVC   UCMAUTH,$UPTAUTH        SET AUTH FOR SUBSYS CONS
         DROP  1,14
*
         OI    $CVTFLG1,$CVT1CMD
*
         LA    1,OSCMD                                                  00130000
         LH    0,$CVTCNID                                               00140001
         SVC   34                                                       00160000
*
         LA    0,TXECB
         ST    0,TXECBA
         LA    2,TID
         STIMERM SET,ID=(2),BINTVL=HSECS,EXIT=TX,PARM=TXECBA
         OI    $ECTFLG3,$ECT3STS
*
         WAIT  1,ECBLIST=ECBL
*
         NI    $CVTFLG1,255-$CVT1CMD
*
         LA    2,TID
         STIMERM CANCEL,ID=(2)
         NI    $ECTFLG3,255-$ECT3STS
*
         MODESET MODE=PROB,KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
*
         LH    2,$RBBNBUF              GET NUMBER OF BUFFERS
         LTR   2,2
         BNP   RC04
         LA    3,$RBBABUF
         USING $RBBBUF,3
*
ECHO     DS    0H
         XC    TSECB,TSECB             CLEAR ECB
         L     15,$ECTPUTL
         L     4,CPPLUPT
         L     5,CPPLECT
         PUTLINE PARM=PTPB,UPT=(4),ECT=(5),ECB=TSECB,MF=(E,IOPL),      X
               OUTPUT=((3),TERM,SINGLE,DATA),ENTRY=(15)
         AH    3,$RBBBUFL
         BCT   2,ECHO
         DROP  3
*
RC00     DS    0H
         LA    15,0
         B     RETURN
RC04     DS    0H
         LA    15,4
         B     RETURN
RC08     DS    0H
         LA    15,8
         B     RETURN
RC12     DS    0H
         LA    15,12
         B     RETURN
RC20     DS    0H
         LA    15,20
RETURN   DS    0H
         TM    $ECTFLG3,$ECT3ENQ
         BNO   POPMODE
*
         L     1,$ECT$CSA
         USING $CSA,1
         LA    2,$CSAQNAM
         LA    3,$CSARNAM
         LH    4,$CSARNML
         DROP  1
         DEQ   ((2),(3),(4),SYSTEM),RET=NONE
         NI    $ECTFLG3,255-$ECT3ENQ
*
POPMODE  DS    0H
         LA    1,RSAMODE
         BSM   0,1                     SET AMODE=24
RSAMODE  L     13,4(13)
         RETURN (14,12),T,RC=(15)
         SPACE 5
*
TX       DS    0H                      TIMEOUT TIMER EXIT
*
*        1R%   A(TIMER REQUEST ID)
*        1R%+4 A(ECB)
*
         SAVE  (14,12)
         L     1,4(,1)
         POST  (1)
         RETURN (14,12),T,RC=0
*
         EJECT
*---------------------------------------------------------------------*
*              DECLARATIONS
*---------------------------------------------------------------------*
*
LSA      DS    18A
DW       DS    D
*
MVS      DC    C'MVS'
CPNAME   DC    CL8' '
*
MVC      MVC   0(0,14),0(15)
*
TID      DS    F                       STIMERM ID
HSECS    DC    F'200'                  WAIT TIME IN HUNDRETHS OF SEC
*
OSCMD    DS    0H                                                       00240000
FLG1     DC    X'00'                                                    00250000
LL       DC    AL1(4+L'CMD)                                             00260002
FLG2     DC    X'0000'                                                  00270000
CMD      DC    CL126' '                                                 00280000
*                                                                       00200000
ECBL     DS    2A
TXECBA   DS    A
TXECB    DS    A
*                                                                       00200000
TSECB    DS    A
*                                                                       00200000
APFLOCK  DS    2F
*                                                                       00200000
PTPB     PUTLINE MF=L
IOPL     DS    4F
CRSPL    DS    6F
CRSOA    DS    2F
NOSYNTAX DC    X'80000000'
*                                                                       00200000
         LTORG
*
CBUF     DSECT
CBUFLL   DS    H
CBUFOFF  DS    H
CBUFDATA DS    C
*
         $CSA
         $CVT
         $RBB
         $ECT
         $UPT
*
         IKJECT
         IKJCPPL
         IKJCSPL
         IKJCSOA
         CVT   DSECT=YES
         IEFJSCVT
         IEFJSSVT
         IEZVG100
         IEECUCM
*
         END   CMDMVS
