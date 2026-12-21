DFSAOUE0 CSECT
DFSAOUE0 RMODE ANY
DFSAOUE0 AMODE 31
***********************************************************************
*                                                                     *
*   THIS AOI USER EXIT CAN BE USED TO:                                *
*                                                                     *
*    +   ISSUE COMMAND  "/STA REG $$SETUP" IF THE IMS/VS CONTROL      *
*        REGION IS (RE-)STARTING.                                     *
*                                                                     *
*    +   REROUTE COPIES OF MESSAGES TO THE IMS/VS MASTER TERMINAL     *
*        OPERATOR AND COMMANDS AND THEIR RESPONSES TO SPECIFIED       *
*        DESTIONATIONS.                                               *
*                                                                     *
*   IF A COPY IS ROUTED TO A DESTINATION WITH MFS SUPPORT A MODNAME   *
*   CAN SUPPLIED TO BE USED FOR THE FORMATTING OF THE MESSAGE.        *
*                                                                     *
*   THE OPERATION OF THIS SAMPLE AOI USER EXIT CAN BE MONITORED       *
*   AND CHANGED ONLINE VIA THE IMS/VS LOG COMMAND. THE FOLLOWING      *
*   COMMANDS CAN BE USED TO CHANGE THE DESTIONATIONS OR DISPLAY THE   *
*   CURRENT STATUS OF THE USER EXIT:                                  *
*                                                                     *
*        /LOG  ASS AOI CMD ........                                   *
*        /LOG  ASS AOI MSG ........                                   *
*        /LOG  ASS AOI MOD ........                                   *
*        /LOG  STA AOI CMD                                            *
*        /LOG  STA AOI MSG                                            *
*        /LOG  STA AOI CMD MSG                                        *
*        /LOG  STO AOI CMD                                            *
*        /LOG  STO AOI MSG                                            *
*        /LOG  STO AOI CMD MSG                                        *
*        /LOG  DIS AOI                                                *
*                                                                     *
***********************************************************************
         CHANGEID NAME=DFSAOUE0,BASE=12
         CHANGEID IDEND=YES
         USING CTB,7
         USING CLBDECB,9
         USING UEHB,10
         USING SCD,11
         LR    10,1
         L     2,UEHCPYBF
         LH    3,0(2)
         LA    4,0(2,3)
         LR    15,0
         B     *+4(15)                 BRANCH WITH ENTRY CODE
         B     ENTRY0
         B     ENTRY4
         B     ENTRY8
         B     ENTRY12
         B     ENTRY16
ENTRY0   DS    0H
         TM    UEHBFLG1,UEH1CPYP       SYSTEM MESSAGE FOR PRIMARY ?
         BO    MSGPRIM
         TM    UEHBFLG1,UEH1CMD        INVOKED FOR CMD PROCESSING ?
         BO    CMDENT0
         B     RETCOD4
ENTRY4   DS    0H
         TM    UEHBFLG1,UEH1CPYP       SYSTEM MESSAGE FOR PRIMARY ?
         BO    MSGPRIM
         TM    UEHBFLG1,UEH1CMD        INVOKED FOR CMD PROCESSING ?
         BO    CMDENT4
         B     RETCOD4
ENTRY8   DS    0H
         TM    UEHBFLG1,UEH1CPYP       SYSTEM MESSAGE FOR PRIMARY ?
         BO    MSGPRIM
         TM    UEHBFLG1,UEH1CMD        INVOKED FOR CMD PROCESSING ?
         BO    CMDENT8
         B     RETCOD4
ENTRY12  DS    0H
ENTRY16  DS    0H
         B     RETCOD4
MSGPRIM  DS    0H
         L     2,UEHCPYBF              GET A(BUFFER)
         LH    3,0(2)                  LENGTH OF MESSAGE
         LA    4,4(2)                  SKIP OVER LLCR
DFSLOOP  CLC   0(3,4),=C'DFS'          IS THERE ANY 'DFS' ?
         BE    DFS                     YES ....
         LA    4,1(4)
         BCT   3,DFSLOOP
         B     NODFS
DFS      DS    0H
         CLC   3(4,4),=C'994I'         DFS994I START COMPLETED
         BNE   NODFS
         LA    0,7
         AR    4,0                     NEW OFFSET
         SR    3,0                     NEW LENGTH
         LTR   3,3
         BNP   NODFS
DFS994I  DS    0H
         CLI   0(4),C' '
         BH    DFS994IP
         LA    4,1(4)
         BCT   3,DFS994I
         B     NODFS
DFS994IP DS    0H
         LA    0,6
         CR    3,0                     SUFFICIENT LENGTH AVAILABLE ?
         BL    NODFS                   NO ...
         CLC   0(6,4),=C'*CHKPT'
         BE    NODFS
         LA    1,REGION
         LR    0,11
         DFSCF ICSC0                   /STA REG $$SETUP
NODFS    DS    0H
         CLI   FLAGMSG,ACTIVE          MSG ROUTING ACTIVE ?
         BNE   RETCOD4                 NO ...
         LA    0,MSG                   NAME OF ALTERNATE DESTINATION
         B     RETCOD0
CMDENT0  DS    0H                      INITIAL ENTRY FOR THIS MESSAGE
         MVI   FLAGRSP,X'00'           RESET FLAG
         LA    1,4(2)                  SKIP OVER LLZZ
         LH    0,0(2)                  GET LL
         SH    0,=H'4'                 LL-4   (LL-L'LLZZ)
         BAL   14,SUBSTR
         LTR   15,15                   R15=L'STRING
         BZ    SETID                   SHOULD NOT OCCUR !
         CLC   =C'/LOG ',0(1)
         BE    LOG
         CLI   FLAGCMD,ACTIVE          COMMAND ROUTING ACTIVE ?
         BNE   RETCOD4                 NO ...
         CLC   =C'/SIG ',0(1)
         BE    SIG
         CLC   =C'/SIGN ',0(1)
         BE    SIG
         B     SETID
LOG      DS    0H
         LA    1,0(15,1)
         BAL   14,SUBSTR               GET "SUBCOMMAND" OF LOG
         CLC   =C'ASS ',0(1)
         BE    ASS
         CLC   =C'ASSIGN ',0(1)
         BE    ASS
         CLC   =C'DIS ',0(1)
         BE    DIS
         CLC   =C'DISPLAY ',0(1)
         BE    DIS
         CLC   =C'STA ',0(1)
         BE    STA
         CLC   =C'START ',0(1)
         BE    STA
         CLC   =C'STO ',0(1)
         BE    STO
         CLC   =C'STOP ',0(1)
         BE    STO
         B     SETID
ASS      LA    1,0(15,1)
         BAL   14,SUBSTR               GET FIRST KEYWORD
         BAL   14,ISAOI                IS IT 'AOI'
         BNE   SETID                   NO ...
         LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
         BAL   14,ISMSG                IS IT 'MSG'
         BE    ASSMSG                  YES ...
         BAL   14,ISCMD                IS IT 'CMD'
         BE    ASSCMD                  YES ...
         BAL   14,ISMOD                IS IT 'MOD'
         BNE   SETID                   NO ...
ASSMOD   LA    9,MOD                   GET ADDRESS FOR EX
         B     ASSAOI
ASSCMD   LA    9,CMD                   GET ADDRESS FOR EX
         B     ASSAOI
ASSMSG   LA    9,MSG                   GET ADDRESS FOR EX
ASSAOI   LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
         LTR   15,15
         BZ    SETID                   KEYWORD WITHOUT VALUE
         MVC   0(8,9),BLANK            CLEAR FIELD
         CH    15,=H'8'
         BNH   ASSXLTH
         LA    15,8
ASSXLTH  BCTR  15,0
         EX    15,MVC                  SET FIELD WITH CORRECT LENGTH
         MVI   FLAGRSP,FASS
         B     MSGREQ
SIG      LA    1,0(15,1)               STARTPOS+L'STRING
         BAL   14,SUBSTR               GET NEXT STRING (USERID /'OFF')
         LTR   15,15                   EMPTY ?
         BZ    SIGNPWD
         LA    1,0(15,1)
SIGNPWD  DS    0H
         SR    3,0                     TOTAL LENGTH-L'REMAINDER
         LR    4,1                     START OFF USER-EXTENSION
         B     SETID
DIS      LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
         BAL   14,ISAOI                IS IT 'AOI'
         BNE   SETID                   NO ...
         MVI   FLAGRSP,FDIS            SET FLAG
         MVC   4(26,2),AOIDIS1         MODIFY BUFFER WITH MSG
         MVC   0(2,2),=H'30'
         B     MSGREQ
STA      LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
         BAL   14,ISAOI                IS IT 'AOI'
         BNE   SETID                   NO ...
         LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
STAMSG   BAL   14,ISMSG                IS IT 'MSG'
         BNE   STACMD                  NO ...
         MVI   FLAGMSG,ACTIVE
         MVI   FLAGRSP,FSTA
         B     MSGREQ
STACMD   BAL   14,ISCMD                IS IT 'CMD'
         BNE   SETID                   NO ...
         MVI   FLAGCMD,ACTIVE
         MVI   FLAGRSP,FSTA
         B     MSGREQ
STO      LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
         BAL   14,ISAOI                IS IT 'AOI'
         BNE   SETID                   NO ...
         LA    1,0(15,1)
         BAL   14,SUBSTR               GET NEXT STRING
STOMSG   BAL   14,ISMSG                IS IT 'MSG'
         BNE   STOCMD                  NO ...
         MVI   FLAGMSG,INACTIVE
         MVI   FLAGRSP,FSTO
         B     MSGREQ
STOCMD   BAL   14,ISCMD                IS IT 'CMD'
         BNE   SETID                   NO ...
         MVI   FLAGCMD,INACTIVE
         MVI   FLAGRSP,FSTO
         B     MSGREQ
CMDENT4  DS    0H                      NEITHER FIRST NOR LAST ENTRY
CMDENT8  DS    0H                      LAST ENTRY FOR THIS MESSAGE
         CLI   FLAGRSP,X'00'           ANY FLAGS SET ?
         BE    NOMSGREQ                NO ...
         CLI   FLAGRSP,FDIS            DISPLAY FLAG SET ?
         BE    CFDIS                   YES ...
         MVC   4(32,2),AOIMSG          MOVE MSG INTO BUFFER
         MVC   0(2,2),=H'36'           SET LENGTH
CFASS    CLI   FLAGRSP,FASS            ASSIGN FLAG SET ?
         BNE   CFSTA                   NO ...
         MVC   4+7(6,2),=C'ASSIGN'
         B     MSGREQ
CFSTA    CLI   FLAGRSP,FSTA            START FLAG SET ?
         BNE   CFSTO                   NO ...
         MVC   4+7(6,2),=C' START'
         B     MSGREQ
CFSTO    CLI   FLAGRSP,FSTO            STOP FLAG SET ?
         BNE   NOMSGREQ                NO ...
         MVC   4+7(6,2),=C'  STOP'
         B     MSGREQ
CFDIS    MVC   4(38,2),AOIDIS2         MOVE MSG INTO BUFFER
         MVC   0(2,2),=H'42'           SET LENGTH
         CLI   FLAGCMD,ACTIVE          CMD ROUTING ACTIVE ?
         BE    CFDISCMD                YES ...
         MVI   4+7(2),C'0'             INDICATE INACTIVE
CFDISCMD MVC   4+9(8,2),CMD            ALTERNATE DEST FOR CMD ROUTING
         CLI   FLAGMSG,ACTIVE          MSG ROUTING ACTIVE
         BE    CFDISMSG                YES ...
         MVI   4+18(2),C'0'            INDICATE INACTIVE
CFDISMSG MVC   4+20(8,2),MSG           ALTERNATE DEST FOR MSG ROUTING
         MVC   4+29(8,2),MOD           MFS MODNAME FOR ROUTING
MSGREQ   LA    0,UEHNODE               SET ALTERNATE DEST FOR THIS MSG
         MVC   UEHBMODN,MOD            SET MFS MODNAME
         B     RETCOD0
NOMSGREQ CLI   FLAGCMD,ACTIVE          COMMAND ROUTING ACTIVE ?
         BNE   RETCOD4                 NO ...
         B     PREPRET
SETID    CLI   FLAGCMD,ACTIVE          COMMAND ROUTING ACTIVE ?
         BNE   RETCOD4                 NO ...
         MVC   0(20,4),BLANK
         MVC   4(8,4),CTBUSID          MOVE USERID AND NODE NAME
         MVC   12(8,4),UEHNODE              INTO MSG EXTENSION
         AH    3,=H'20'                ADD LENGTH
         STH   3,0(2)
PREPRET  LA    0,CMD                   ALTERNATE DEST FOR CMD ROUTING
         MVC   UEHBMODN,MOD            SET MODENAME FOR ROUTING
RETCOD0  DS    0H
         LA    15,UEHRCIS              SET RETURNCODE
         L     1,UEHCPYBF              ADDRESS OF BUFFER
         B     RETURN
RETCOD4  DS    0H
         XR    0,0
         XR    1,1
         LA    15,UEHRCNIS             SET RETURNCODE
RETURN   DS    0H
         LEAVE LINKAGE=IMS,RC=(15),RESTORE=(2,12,14,)
*
SUBSTR   XR    15,15                   SET LENGTH = 0
         LA    1,0(1)                  REMOVE HIGHORDER
         LTR   0,0                     IS L'STRING = 0 ?
         BZR   14                      YES .... RETURN
FIND1    CLI   0(1),X'40'              START OF STRING ?
         BNE   FIND2                   YES ...
         LA    1,1(1)                  NEXT POS
         BCT   0,FIND1                 DO UNTIL EOS
         BR    14                      AND THEN RETURN
FIND2    CLI   0(1),X'40'              END OF STRING
         BE    EOS                     YES ....
         CLI   0(1),C'.'               END OF COMMAND
         BE    EOC                     YES ....
         LA    1,1(1)                  NEXT POS
         LA    15,1(15)                L'STRING = L'STRING+1
         BCT   0,FIND2                 DO UNTIL EOS
EOS      SR    1,15                    ENDPOS-L'STRING=STARTPOS=R1
         BR    14                                      L'STRING=R15
EOC      XR    0,0                     INDICATE END OF COMMAND
         BR    14
*
ISAOI    LTR   15,15                   ZERO LENGTH ?
         BZ    SETID                   YES ...
         CH    15,=H'3'                CORRECT LENGTH ?
         BNER  14                      NO ...
         CLC   =C'AOI',0(1)            KEYWORD='AOI'
         BR    14                      NO ...
*
ISMSG    LTR   15,15                   ZERO LENGTH ?
         BZ    SETID                   YES ...
         CH    15,=H'3'                CORRECT LENGTH ?
         BNER  14                      NO ...
         CLC   =C'MSG',0(1)            KEYWORD='MSG'
         BR    14                      NO ...
*
ISCMD    LTR   15,15                   ZERO LENGTH ?
         BZ    SETID                   YES ...
         CH    15,=H'3'                CORRECT LENGTH ?
         BNER  14                      NO ...
         CLC   =C'CMD',0(1)            KEYWORD='CMD'
         BR    14                      NO ...
*
ISMOD    LTR   15,15                   ZERO LENGTH ?
         BZ    SETID                   YES ...
         CH    15,=H'3'                CORRECT LENGTH ?
         BNER  14                      NO ...
         CLC   =C'MOD',0(1)            KEYWORD='MOD'
         BR    14                      NO ...
*
MVC      MVC   0(0,9),0(1)
*
FLAGRSP  DC    X'00'
FSTA     EQU   X'80'
FSTO     EQU   X'40'
FASS     EQU   X'20'
FDIS     EQU   X'10'
*
FLAGCMD  DC    AL1(INACTIVE)
FLAGMSG  DC    AL1(ACTIVE)
ACTIVE   EQU   X'80'
INACTIVE EQU   X'00'
*
CMD      DC    CL8'HDCOPY'
MSG      DC    CL8'CMD'
MOD      DC    CL8'DFSMO2'
BLANK    DC    CL20'. '
AOIMSG   DC    C'AOI058 ...... COMMAND COMPLETED',X'15'
AOIDIS1  DC    C'AOI000 STATUS OF DFSAOUE0',X'15'
AOIDIS2  DC    C'AOI000 1 ........ 1 ........ ........',X'15'
*                       0 CMD      0 MSG      MOD
*                       1          1
*
REGION   DC    AL1(7)
         DC    C'$$SETUP '
         SPACE
         UEHB
         GBLB  &DFBSEC(17)
&DFBSEC(10) SETB 1
         ICLI  CTBBASE=0,CLBBASE=0
         ISCD  SCDBASE=0
         END   DFSAOUE0
