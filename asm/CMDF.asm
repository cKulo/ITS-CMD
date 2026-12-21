CMDF     CSECT
         USING CMDF,10
         SAVE  (14,12),,CMDF-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15
         LA    15,LSA
         ST    15,8(13)                SAVE IN HSA
         ST    13,4(15)                SAVE IN LSA
         LR    13,15
         L     9,0(1)                  A(IO-PCB)
         USING TPPCB,9
         L     6,4(1)                  A(EXPRESS PCB)
         LA    6,0(6)                  REMOVE HIGHORDER BIT
         USING ALTPCB,6
*
EXTRACT  EXTRACT INPUT,FIELDS=COMM
         L     5,INPUT
         USING IEZCOM,5
         L     3,COMCIBPT
         USING IEZCIB,3
*
         CLI   CIBVERB,CIBSTART
         BNE   SETCOUNT
         LH    2,CIBDATLN
         LTR   1,2
         BZ    DELSCIB
         MVI   CMDSTR,C' '
         MVC   CMDSTR+1(L'CMDSTR-1),CMDSTR
         BCTR  1,0
         LA    14,CMDSTR
         LA    15,CIBDATA
         EX    1,MVC
*
         SH    2,=H'5'
         BZ    DELSCIB
         LA    1,CMDSTR
GETDEST  DS    0H
         CLC   0(5,1),=C'TRAN='
         BE    GETD010
         LA    1,1(,1)
         BCT   2,GETDEST
         B     DELSCIB
GETD010  DS    0H
         LA    1,5(,1)
         LR    15,1
         B     GETD013
GETD012  DS    0H
         CLI   0(1),C' '
         BE    GETD014
         LA    1,1(,1)
GETD013  DS    0H
         BCT   2,GETD012
GETD014  DS    0H
         SR    1,15
         BZ    DELSCIB
         CH    1,=H'7'
         BNH   GETD031
         LA    1,7
GETD031  DS    0H
*        BCTR  1,0
         LA    14,TRX
         EX    1,MVC
DELSCIB  QEDIT ORIGIN=COMCIBPT,BLOCK=(3)
         LTR   15,15
         BZ    SETCOUNT
         WTO   'CMD102I    START CIB NOT FREED',ROUTCDE=11
*
SETCOUNT QEDIT ORIGIN=COMCIBPT,CIBCTR=255
         L     4,COMECBPT
         ST    4,ECBL+0
         WTO   'CMD103I    CMD MODIFY TASK IS WAITING FOR REQUESTS',   X
               ROUTCDE=11
SYNCPOST DS    0H
*         XC   TECB,TECB                 CLEAR ECB
         CALL  ASMTDLI,(SYNC,(9)),VL,ID=1
         CLC   TPSC,=C'XD'
         BE    SHUTDWN
         CLC   TPSC,=C'  '
         BNE   BADSC
         STIMERM SET,                                                  X
               ID=TIMERID,                                             X
               BINTVL=HSECS,                                           X
               EXIT=TIMEXIT,                                           X
               PARM=ECBL+4
*
WAIT     WAIT  1,ECBLIST=ECBL
*
         L     1,ECBL
         TM    0(1),POSTED             CIB PROCESSING POSTED ?
         BNO   SYNCPOST                NO ...
*
CIBPOST  L     3,COMCIBPT
         CLI   CIBVERB,CIBMODFY
         BE    MODIFY
         CLI   CIBVERB,CIBSTOP
         BE    STOP
         QEDIT ORIGIN=COMCIBPT,BLOCK=(3)
         B     WAIT
*
MODIFY   DS    0H
         LH    7,CIBDATLN
         LTR   7,7
         BZ    DELCIB
         LA    8,4(,7)
         STH   8,LL
         BCTR  7,0
         LA    14,CMDSTR
         LA    15,CIBDATA
         EX    7,MVC
         LA    14,1(7,14)
         MVC   0(4,14),=X'00000020'    MOVE DESC & ROUTING CODE
         WTO   MF=(E,CMD)
         XC    ZZ,ZZ
*
         LA    0,12
         LA    14,CMD-4
         AH    14,LL
         LA    15,CMDSTR
MODID    CLC   0(4,14),=C' ID='
         BE    DELID
         CR    14,15
         BE    DELCIB
         BCTR  14,0
         BCT   0,MODID
         B     DELCIB
DELID    SR    14,15
         LA    14,4(,14)
         STH   14,LL
*
DELCIB   QEDIT ORIGIN=COMCIBPT,BLOCK=(3)
*
         CLC   LL,=H'4'
         BNH   WAIT
         CALL  ASMTDLI,(CHNG,(6),TRX),VL,ID=2
         CLC   ALTSC,=C'  '
         BNE   BADSC
         CALL  ASMTDLI,(ISRT,(6),CMD),VL,ID=3
         CLC   ALTSC,=C'  '
         BNE   BADSC
         CALL  ASMTDLI,(PURG,(6)),VL,ID=4
         CLC   ALTSC,=C'  '
         BNE   BADSC
         B     WAIT
*
BADSC    DS    0H
         LA    4,2(14)                 GET A(CALLID)
         CALL  ITS1AER,(,(4)),VL
         B     RETURN
*
SHUTDWN  DS    0H
         WTO   'CMD100I    IMS/VS IS TERMINATING',ROUTCDE=11
         B     RETURN
*
STOP     DS    0H
         WTO   'CMD101I    STOP COMMAND RECEIVED, CMD MODIFY TASK IS TEX
               RMINATING',ROUTCDE=11
         QEDIT ORIGIN=COMCIBPT,BLOCK=(3)
*
RETURN   DS    0H
         STIMERM CANCEL,ID=ALL
         L     13,4(13)
         RETURN (14,12),RC=0
         SPACE 5
*
TIMEXIT  DS    0H
         SAVE  (14,12),,CMDF-TIMEXIT-&SYSDATE-CHRISTIAN-KULOVITS
         USING TIMEXIT,15
*
**       1R% ..... A(TIMER REQUEST ID)
**       1R%+4 ... A(ECB)
*
         L     1,4(,1)
         POST  (1)
*
         RETURN (14,12),T,RC=0
         DROP  15
         SPACE 5
*
MVC      MVC   0(0,14),0(15)
*
LSA      DC    18F'0'
INPUT    DC    F'0'
*
TIMERID  DS    F
HSECS    DC    F'1000'                 10 SECONDS
*
ECBL     DS    0F
         DS    F
         DC    A(TECB+X'80000000')
TECB     DS    F
POSTED   EQU   X'40'
*
TRX      DC    CL8'CMD'
*
CHNG     DC    C'CHNG'
PURG     DC    C'PURG'
ISRT     DC    C'ISRT'
SYNC     DC    C'SYNC'
*
CMD      DS    0H
LL       DS    H
ZZ       DS    H
CMDSTR   DS    CL120,CL4
*
         LTORG
*
TPPCB    DSECT
TPLTERM  DS    CL8
         DS    CL2
TPSC     DS    CL2
TPDATE   DS    CL4
TPTIME   DS    CL4
TPMSG#   DS    CL4
TPMODN   DS    CL8
TPUSERID DS    CL8
TPPCBL   EQU   *-TPPCB
*
ALTPCB   DSECT
ALTLTERM DS    CL8
         DS    CL2
ALTSC    DS    CL2
*
IEZCOM   DSECT
         IEZCOM
IEZCIB   DSECT
         IEZCIB
         END
