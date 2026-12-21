CMDCS    TITLE 'CMDCS     CHECK COMMAND SECURITY'
CMDCS    CSECT
         SAVE  (14,12),,CMDCS-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CMDCS,10
         LA    15,LSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
*
         LM    2,5,0(1)
         USING CPPL,2                  R2=A(CPPL)
*                                      R3=A(IMS / CTL / TSO / MVS)
         USING $UPT,4                  R4=A($UPT)
*                                      R5=A(COMMAND NAME)
*                                         IF HIGHORDER IS ON IN R5
*                                         THEN ISSUE THE STANDARD
*                                         ERROR MESSAGE CMD011I
         L     9,CPPLECT
         USING ECT,9
         L     9,ECTUSER
         USING $ECT,9
*
         LTR   4,4                     NO PROFILE DEFINED ?
         BZ    RC08                    YES ...
*
TIMS     CLC   =C'IMS',0(3)            IMS COMMAND SECURITY ?
         BNE   TCTL                    NO ...
         L     7,$UPTIMSC
         B     CS000
TCTL     CLC   =C'CTL',0(3)            CONTROL COMMAND SECURITY ?
         BNE   TTSO                    NO ...
         L     7,$UPTCTLC
         B     CS000
TTSO     CLC   =C'TSO',0(3)            TSO COMMAND SECURITY ?
         BNE   TMVS                    NO ...
         L     7,$UPTTSOC
         B     CS000
         SPACE 3
TMVS     CLC   =C'MVS',0(3)            MVS COMMAND SECURITY ?
         BNE   RC12                    NO ...
         CLI   $UPTAUTH,255-($UPTASYS+$UPTAIO+$UPTACON)  AUTHORIZED ?
         BE    RC04                    NO ...
         B     RC00
         SPACE 3
CS000    DS    0H
         LTR   7,7                     NO COMMAND LIST DEFINED ?
         BZ    RC04                    YES ...
         LH    6,4(7)                  L'COMMAND LIST
         SH    6,=H'6'
         LA    7,6(7)
CS010    DS    0H
         CLI   0(7),C'*'               ALL COMMAND ALLOWED ?
         BE    RC00                    YES ...
         LR    14,7
CS020    DS    0H
         CLI   0(14),C' '              END OF COMMAND
         BE    CS030                   YES ...
         LA    14,1(14)
         B     CS020
CS030    DS    0H
         SR    14,7                    GET LENGTH OF COMMAND
         EX    14,CSCLC                COMMAND FOUND ?
         BE    RC00                    YES ...
         SR    6,14                    REMAINING LENGTH OF COMMAND LIST
         BCTR  6,0
         LTR   6,6                     END OF COMMAND LIST ?
         BZ    RC04                    YES ...
         LA    7,1(14,7)               A(NEXT COMMAND) IN LIST
         B     CS010
CSCLC    CLC   0(0,7),0(5)
*
RC00     DS    0H                      SUFFICIENT AUTHORITY
         LA    15,0
         B     RETURN
RC04     DS    0H                      INSUFFICIENT AUTHORITY
         LA    15,4
         B     RCMSG
RC08     DS    0H                      NO PROFILE DEFINED FOR USER
         LA    15,8
         B     RCMSG
RC12     DS    0H                      INTERNAL ERROR
         LA    15,12
RCMSG    DS    0H
         LTR   5,5                     HIGHORDER ON
         BP    RETURN                  NO ... DONT ISSUE ERROR MSG
         ST    15,RTCD
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'011I'
         ST    3,MTINSRT1
         MVI   MTLEN1,X'03'
         ST    5,MTINSRT2
         MVI   MTLEN2,X'08'
         LA    15,=C'**NONE**'
         LTR   4,4
         BZ    NO$UPT
         LA    15,$UPTUID
NO$UPT   DS    0H
         ST    15,MTINSRT3
         MVI   MTLEN3,X'08'
         LA    15,RTCD
         ST    15,MTINSRT4
         MVI   MTLEN4,X'84'
         L     15,$ECTEFF2
         BALR  14,15
         L     15,RTCD
*
RETURN   DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
*
RTCD     DC    F'0'
*
         LTORG
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         $ECT
         $UPT
*
         IKJECT
*
         IKJCPPL
*
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CMDCS
