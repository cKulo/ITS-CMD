         MACRO
&LABEL   PCB   &PCB
&LABEL   L     3,&PCB.PTR
         AIF   ('&PCB'(1,2) EQ 'DB').DBUSING
         USING &PCB.PCB,3
         MEXIT
.DBUSING USING DBPCB,3
         MEND
CMDIMS   TITLE '            IMS COMMAND PROCESSOR'
CMDIMS   CSECT
         SAVE  (14,12),,CMDIMS-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT ON,GEN
         LR    10,15
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)
         USING CMDIMS,10,11
         LA    15,LSA
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         MVI   MYFLAG,X'00'            RESET ANY FLAG
         XC    COUNT,COUNT             RESET COUNT
*
         LR    8,1                     SAVE A(CPPL)
         USING CPPL,8
*
         L     9,CPPLECT               A(ECT)
         L     9,ECTUSER-ECT(9)        A(USER EXTENSION)
         USING $ECT,9
*
         LTR   9,9                     ECT EXTENSION SUPPLIED ?
         BNZ   GETPCB                  YES ...
         OI    MYFLAG,BADENV           SET FLAG
         B     IMSCOMM
*
GETPCB   L     15,$ECTPCBL             A(IMS PCBLIST)
         L     15,0(15)                A(IO PCB)
         LA    15,0(15)                REMOVE HIGHORDER
         ST    15,PCBPTRS
         LTR   15,15                   A(PCBLIST) SPECIFIED ?
         BNZ   IMSCOMM                 YES ...
         OI    MYFLAG,BADENV           SET FLAG
         EJECT
*---------------------------------------------------------------------*
IMSCOMM  DS    0H
*---------------------------------------------------------------------*
         L     2,CPPLCBUF              A(COMMAND BUFFER)
         USING $CBUF,2
         LA    14,$CBUFDAT             A(CBUFDATA)
         LH    15,$CBUFL               L'COMMAND BUFFER
         SH    15,$CBUFO
         STH   15,$CBUFL               SAVE NEW LENGTH
         SH    15,=H'4'
         LH    1,$CBUFO                GET OFFSET TO DATA
         LA    0,4(1,2)
         LR    1,15
         MVCL  14,0                    REMOVE LEADING BLANKS
*
         XC    $CBUFO,$CBUFO           RESET ZZ
         TM    MYFLAG,BADENV           FULL ENVIRONMENT SUPPLIED ?
         BZ    MYENV                   YES ...
         BAL   14,PUTDATA
         B     RC00
MYENV    DS    0H
         MVC   CMDVERB(3),$CBUFDAT+1
         MVC   CMDVERB+3(5),=CL5' '
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((8),IMS,(3),CMDVERB),VL
         LTR   15,15
         BNZ   RC12
*
         CLC   $CBUFDAT+1(2),=C'RM'
         BE    CMDCALL                 BYPASS EXPANSION
         CLC   $CBUFDAT+1(3),=C'SSR'
         BE    CMDCALL                 BYPASS EXPANSION
*
         EJECT
         MVC   $CBUFO,=H'1'            POINT AFTER /
PRIBUF   DS    0H
         MVC   BUFL,$CBUFL             SET LENGTH
         MVC   BUFO,=H'1'              SET OFFSET
         XC    BUFL1(12),BUFL1         RESET
         MVI   TOKENFLG,X'00'          RESET FLAG
         BAL   14,SETOKEN              SET COMMAND VERB TO TOKEN
         B     PRIB010
PRIB000  DS    0H
         BAL   14,SETOKEN              SET NEXT STRING TO TOKEN
         TM    TOKENFLG,KEYWORD        IMS KEYWORD ?
         BO    PRIB010                 YES ...
         CLI   TOKEN,C' '              EMPTY TOKEN ?
         BNE   PRIBNAM                 NO ...
         CLI   TOKENDLM,C'.'           EMPTY TOKEN AND PERIOD IN CBUF ?
         BE    PRIB090                 YES ...
         B     PRIB990
PRIBNAM  DS    0H                      NO ... MUST BE NAME OR NAME LIST
         TM    MYFLAG,LISTART          GENERIC NAME LIST PROCESSING ?
         BNO   PRIB010                 NO ...
         LH    15,BUFO2                OFFSET TO GEN. NAME IN CBUF
         LTR   15,15                   IS ZERO ?
         BNZ   PRIB010                 NO ...
         MVC   BUFO2,BUFO              SET OFFSET TO GENERIC NAME LIST
         MVC   BUFL1,BUFO              SET LENGTH OF FIRST PART
PRIB010  DS    0H                      MOVE TOKEN TO CBUF
         LH    15,BUFO                 OFFSET INTO CBUF
         LA    14,$CBUFDAT
         LA    14,0(15,14)             GET CURRENT POSITION IN CBUF
         SR    15,15
         IC    15,TOKENL               L'STRING
         LTR   15,15                   EMPTY TOKEN ?
         BZ    PRIB020                 YES ...
         BCTR  15,0
         EX    15,MVCTOKEN             MOVE INTO CBUF
         LA    14,1(14,15)
         CLI   TOKEN,C''''             QUOTE IS TOKEN ?
         BE    PRIB021                 YES ... NO SEPERATING DELIMITER
         CLI   TOKEN,C'('              BRACKET IS TOKEN ?
         BE    PRIB021                 YES ... NO SEPERATING DELIMITER
         CLI   TOKEN,C')'              BRACKET IS TOKEN ?
         BE    PRIB021                 YES ... NO SEPERATING DELIMITER
PRIB020  DS    0H
         MVC   0(1,14),TOKENDLM        INSERT DELIMITER
         CLI   TOKENDLM,C'.'
         BE    PRIB021
         LA    14,1(14)
PRIB021  DS    0H
         LA    15,$CBUFDAT
         SR    14,15                   NEW OFFSET
         TM    MYFLAG,LISTART          NAME LIST PROCESSING ACTIVE
         BNO   PRIB030                 NO ...
         TM    MYFLAG,LIEND            NAME LIST PROCESSING COMPLETED
         BO    PRIB023                 YES ...
         CLI   TOKENDLM,C'.'           COMPLETION FORCED BY PERIOD ?
         BNE   PRIB030                 NO ...
         OI    MYFLAG,LIEND            SET FLAG
PRIB023  DS    0H
         LH    15,BUFL2
         LTR   15,15
         BNZ   PRIB030
         LH    15,BUFO
         CLI   TOKENDLM,C'.'           COMPLETION FORCED BY PERIOD ?
         BNE   PRIB026                 NO ...
         LR    15,14
PRIB026  DS    0H
         CLI   TOKENDLM,C'.'           PERIOD IN CBUF ?
         BE    PRIB027                 YES ...
         BCTR  15,0
PRIB027  DS    0H
         STH   15,BUFO3
         SH    15,BUFL1
         STH   15,BUFL2
PRIB030  DS    0H
         STH   14,BUFO
         CLI   TOKENDLM,C'.'           PERIOD IN CBUF ?
         BE    PRIB090                 YES ... SKIP EVALUATION OF CBUF
         CLI   TOKEN,C''''             QUOTE IS TOKEN ?
         BE    PRIB090                 YES ... SKIP EVALUATION OF CBUF
         CLI   TOKEN,C' '              EMPTY TOKEN ?
         BE    PRIB990                 YES ...
         B     PRIB000
MVCTOKEN MVC   0(0,14),TOKEN           MOVE CURRENT STRING INTO CBUF
PRIB090  DS    0H                      DON'T EVALUATE CBUF ANY MORE
         TM    MYFLAG,LISTART
         BNO   PRIB092
         LH    15,BUFO3
         LTR   15,15
         BNZ   PRIB092
         LH    15,BUFO
         BCTR  15,0
         STH   15,BUFO3
PRIB092  DS    0H
         LH    14,$CBUFO
         LA    14,4(14)
         LH    1,$CBUFL
         SR    1,14
         TM    MYFLAG,LISTART
         BNO   PRIB094
         LR    14,1
         AH    14,BUFO
         SH    14,BUFO3
         STH   14,BUFL3
PRIB094  DS    0H
         LR    3,1
         ICM   1,B'1000',=X'40'        SET PADDING BYTE
         LA    0,$CBUFDAT
         AH    0,$CBUFO
         LH    14,BUFO
         LA    14,4(14)
         LH    15,BUFL
         SR    15,14
         LA    14,$CBUFDAT
         AH    14,BUFO
         MVCL  14,0
         AH    3,BUFO
         STH   3,BUFO                  SET REAL LENGTH OF CBUFDATA
PRIB990  DS    0H
         TM    MYFLAG,LISTART+LIEND
         BZ    PRIB999
         BNM   PRIB991
         OI    MYFLAG,LIEND
PRIB991  DS    0H
         LH    1,BUFO2
         LTR   1,1                     OFFSET IS ZERO ?
         BZ    PRIB992                 YES ...
         LH    1,BUFL2
         LTR   1,1                     LENGTH IS ZERO ?
         BNZ   PRIB992                 NO ...
         LH    15,BUFO
         BCTR  15,0
         SH    15,BUFL1
         STH   15,BUFL2
PRIB992  DS    0H
         LH    1,BUFL3
         LTR   1,1
         BNZ   PRIB999
         LH    15,BUFO
         BCTR  15,0
         SH    15,BUFL1
         SH    15,BUFL2
         STH   15,BUFL3
PRIB999  DS    0H
         LH    14,BUFO
         LA    14,4(14)
         STH   14,BUFL
         XC    BUFO,BUFO
         STH   14,$CBUFL
         XC    $CBUFO,$CBUFO
*        $CONTROL SYSSYMLIST
*        BNE   PRIB1000
*        BAL   14,PUTDATA              DISPLAY EVALUATED COMMAND BUFFER
         B     PRIB1000                SKIP INFO MSG
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'299T'
         LA    15,BUFL1
         ST    15,MTINSRT1
         MVI   MTLEN1,X'82'
         LA    15,BUFO1
         ST    15,MTINSRT2
         MVI   MTLEN2,X'82'
         LA    15,BUFL2
         ST    15,MTINSRT3
         MVI   MTLEN3,X'82'
         LA    15,BUFO2
         ST    15,MTINSRT4
         MVI   MTLEN4,X'82'
         LA    15,BUFL3
         ST    15,MTINSRT5
         MVI   MTLEN5,X'82'
         LA    15,BUFO3
         ST    15,MTINSRT6
         MVI   MTLEN6,X'82'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
*
PRIB1000 DS    0H
         TM    MYFLAG,GENCMD           GENERIC NAME LIST IN CBUF ?
         BO    PRIB1010                YES ...
         LH    15,BUFL                 GET LENGTH OF CBUF
         AH    15,=H'4'
         CH    15,$ECTCIOL             L'CBUF IS GREATER THAN IBUF
         BNH   CMDCALL                 NO ...
PRIB1010 DS    0H
         LH    15,$ECTCIOL             GET L'IBUF
         SH    15,BUFL1
         SH    15,BUFL3
         CH    15,=H'8'                SUFFICIENT SPACE FOR NAME LIST
         BNL   EXGEN                   YES ...
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'206E'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
*
         TITLE '          EXPAND GENERIC NAME LIST'
EXGEN    DS    0H
         L     4,$ECTCIOA              GET A(IBUF)
         LTR   4,4                     GETMAIN REQUIRED ?
         BNZ   EXG010                  NO ...
         LH    0,$ECTCIOL              LENGTH OF IBUF
         GETMAIN R,LV=(0)              GET STORAGE FOR IBUF
         ST    1,$ECTCIOA              SAVE A(IBUF)
         LR    4,1                     A(IBUF)
         USING IBUF,4
EXG010   DS    0H
         MVC   IBUFL,$ECTCIOL          SET IBUFL
         XC    IBUFO,IBUFO             SET OFFSET
         LA    14,IBUFDATA
         LH    15,IBUFL
         SH    15,=H'4'
         LA    0,$CBUFDAT
         LH    1,BUFL1
         ICM   1,B'1000',=X'40'
         MVCL  14,0                    INIT IBUF WITH 1ST PART & BLANKS
EXG011   DS    0H
         LH    15,BUFO3
         LTR   15,15
         BZ    XNAME
         LA    14,$CBUFDAT
         LA    0,0(14,15)
         LH    1,BUFL3
         LA    14,IBUFDATA
         LH    15,IBUFL
         SH    15,=H'4'
         SR    15,1
         LA    14,0(14,15)
         LR    15,1
         MVCL  14,0                    MOVE 3RD PART OF CBUF
         EJECT
XNAME    DS    0H
         LA    14,IBUFDATA
         LH    15,BUFO2
         LA    14,0(15,14)
         LH    15,IBUFL
         SH    15,=H'4'
         SH    15,BUFL1
         SH    15,BUFL3
         STM   14,15,XNIBUFA           SET XNIBUFA AND XNIBUFL
         TM    MYFLAG,FULL             COMMAND TO CONTINUE ?
         BNO   XN000                   NO ...
         NI    MYFLAG,FF-(STATUSCH+LISTART+LIEND+FULL)
         TM    NAMEFLG,GENAME          GENERIC NAME LIST INTERRUPTED ?
         BO    XN0210                  YES ...
         B     XN0000                  NO ...
XN000    DS    0H
         LA    14,$CBUFDAT
         LH    15,BUFO2
         LA    14,0(15,14)
         LH    15,BUFL2
         STM   14,15,XNCBUFA           SET XNCBUFA AND XNCBUFL
         XC    XNGRPEA(8),XNGRPEA      RESET
         XC    XNCBEA(8),XNCBEA        RESET
         XC    XNLRNGA(8),XNLRNGA      RESET
XN0000   DS    0H
         LA    1,XNCBUFA               POINT TO XNCBUFA AND XNCBUFL
         BAL   14,SETNAME
         CLI   NAME,C' '               NAME LIST EXPANSION COMPLETED ?
         BE    XN0300                  YES ...
         TM    NAMEFLG,GROUP           NAME IS GROUP NAME ?
         BO    XN0100                  YES ...
         TM    NAMEFLG,GENAME          NAME CONTAINS MASK CHARACTER ?
         BO    XN0200                  YES ...
*        ....  MOVE NAME TO IBUF
         SR    15,15
         IC    15,NAMEL
         L     14,XNIBUFL
         CR    14,15                   SUFFICIENT SPACE IN IBUF ?
         BL    XN0290                  NO ...
         BCTR  15,0
         L     14,XNIBUFA
         EX    15,MVCNAME
         L     0,COUNT                 INCREMENT COUNT
         A     0,=F'1'                         ... NO GROUP
         ST    0,COUNT                         ... NO GENERIC MASK
         LA    14,1(15,14)
         MVI   0(14),C' '
         TM    NAMEFLG,FRANGE
         BNO   XN0010
         MVI   0(14),C'-'
XN0010   DS    0H
         LA    14,1(14)
         LA    1,2(15)
         L     15,XNIBUFL
         SR    15,1
         STM   14,15,XNIBUFA
         B     XN0000
MVCNAME  MVC   0(0,14),NAME
         SPACE 3
XN0100   DS    0H                      LOOK FOR GROUP
         L     3,$ECTGRPA              ADDRESS OF FIRST $GRP
         USING $GRP,3
         LTR   3,3                     IS ZERO ?
         BNZ   XN0110                  NO ...
XN0105   DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'207E'
         LA    15,NAME
         ST    15,MTINSRT1
         MVC   MTLEN1,NAMEL
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
XN0110   DS    0H
         CLC   $GRPNAML(32),NAMEL     IS IT OUR GROUP
         BE    XN0120                  YES ...
         L     3,$GRPNEXT              GET NEXT GROUP
         LTR   3,3                     WAS IT LAST GROUP ?
         BZ    XN0105                  YES ...
         B     XN0110
XN0120   DS    0H
         SR    15,15
         IC    15,IKEYO                RELATIVE NUMBER OF $CBE TYPE
         SLL   15,2                    *4
         LA    14,$GRPGRPE             A(FIRST $GRPE ANCHOR)
         DROP  3
         L     3,0(14,15)
         USING $GRPE,3
         LTR   3,3                     $GRPE ANCHOR IS ZERO ?
         BZ    XN0000                  YES ..
XN0130   DS    0H                      START GROUP EXPANSION !
         LA    14,$GRPELST
         LH    15,$GRPELEN
         SH    15,=H'6'
         STM   14,15,XNGRPEA           SET XNGRPEA NAD XNGRPEL
         DROP  3
XN0140   DS    0H                      CONTINUE GROUP EXPANSION !
         LA    1,XNGRPEA               POINT TO XNGRPEA AND XNGRPEL
         BAL   14,SETNAME              SET NAME FROM $GRPE
         CLI   NAME,C' '               GROUP LIST EXPANSION COMPLETED ?
         BE    XN0000                  YES ...
         TM    NAMEFLG,GENAME          NAME CONTAINS MASK CHARACTER ?
         BO    XN0200                  YES ...
*        ....  MOVE NAME TO IBUF
         SR    15,15
         IC    15,NAMEL
         L     14,XNIBUFL
         CR    14,15                   SUFFICIENT SPACE IN IBUF ?
         BL    XN0290                  NO ...
         BCTR  15,0
         L     14,XNIBUFA
         EX    15,MVCNAME
         L     0,COUNT                 INCREMENT COUNT
         A     0,=F'1'                         ... MEMBER OF GROUP
         ST    0,COUNT                         ... NO GENERIC MASK
         OI    MYFLAG,DISCOUNT
         LA    14,1(15,14)
         MVI   0(14),C' '
         TM    NAMEFLG,FRANGE
         BNO   XN0141
         MVI   0(14),C'-'
XN0141   DS    0H
         LA    14,1(14)
         LA    1,2(15)
         L     15,XNIBUFL
         SR    15,1
         STM   14,15,XNIBUFA
         B     XN0140
         SPACE 3
XN0200   DS    0H                      EXPAND NAME MASK !
         MVC   MASK,NAME
         SR    15,15
         IC    15,IKEYO
         SLL   15,3                    *8
         LA    14,$ECTCBE
         L     14,0(14,15)             A($CBE)
         LA    14,0(14)                REMOVE HIGHORDER
         LTR   14,14                   IS ZERO ?
         BZ    XN0140                  YES ... CONTINUE OR MSG&STOP ??
         USING $CBE,14
         LA    15,$CBE1ST
         STM   14,15,XNCBEA            SET XNCBEA AND XNCBEEA
         DROP  14
XN0210   DS    0H                      CONTINUE CMD
         BAL   14,EXMATCH
         TM    MYFLAG,FULL             IBUF FULL ?
         BO    XN0300  !!!!!!!!!!!     YES ...
         L     15,XNGRPEL
         LTR   15,15                   $GRP LIST EXPANSION IN PROGRESS?
         BZ    XN0000                  NO ...
         B     XN0140
         SPACE 3
XN0290   DS    0H                      INSUFFICIENT SPACE IN IBUF !
         OI    MYFLAG,FULL             SET FLAG
         LM    5,6,XNCBUFA             REPOINT TO CURRENT NAME !!
         LA    15,1(15)                ADD LENGTH OF DELIMITER
         SR    5,15                    CURRENT POSITION - NAME LENGTH
         AR    6,15
         STM   5,6,XNCBUFA
         SPACE 3
XN0300   DS    0H                      NAME LIST EXPANSION COMPLETED !
         L     2,$ECTCIOA
         TITLE '          EXECUTE DLI CALL'
CMDCALL  DS    0H
*        $CONTROL SYSCONLIST
*        BNE   *+8
*        BAL   14,PUTDATA
         LR    0,2
         LH    1,0(2)
         LA    14,CBUF140
         LA    15,L'CBUF140
         MVCL  14,0                    SAVE 132 CHAR OF CMD STRING
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(CMD,(3),(2)),VL,MF=(E,MFL),ID=1
         SPACE 3
CMDCA    CLC   TPSC,=C'CA'             NO SUCH COMMAND ?
         BNE   CMDCB
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'201I'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
         SPACE 3
CMDCB    CLC   TPSC,=C'CB'             COMMAND NOT ALLOWED FOR AOI ?
         BNE   CMDCC
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'202I'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
         SPACE 3
CMDCC    CLC   TPSC,=C'CC'             COMMAND EXECUTED, SOME RESPONSE?
         BNE   CMDCD
         BAL   14,CHECKFID             CHECK FOR FORMAT IDENTIFIERS
CMDCC01  TM    MYFLAG,DISFID           DISPLAY FID`S ?
         BNO   CMDCC02                 YES ...
         MVC   4(4,2),=C'    '         CLEAR FID
CMDCC02  DS    0H
         BAL   14,PUTDATA
*
         CLC   4(7,2),=C'DFS140 '      CHKPT IN PROGRESS ?
         BNE   CMDCC09                 NO ...
*
         LR    0,2
         LH    1,0(2)
         LA    14,CBUF140
         LA    15,L'CBUF140
         CR    1,15
         BNH   CMDCC021
         LR    1,15
CMDCC021 DS    0H
         MVCL  0,14                    RESTORE 132 CHAR OF CMD STRING
CMDCC03  DS    0H
         TM    $ECTFLG1,$ECTIME        TIMEOUT HAS OCCURED ?
         BO    CMDCMPLT                YES ... SKIP COMMAND
         LA    3,$ECTTMID              A(TIMER IDENTIFIER)
         STIMERM TEST,                                                 X
               ID=(3),                                                 X
               TU=INTERVAL
         L     15,INTERVAL
         LTR   15,15                   TIMER REQUEST HAS EXPIRED ?
         BZ    CMDCMPLT                YES ...
         LA    0,100
         ST    0,INTERVAL
         STIMERM SET,                  WAIT ONE SECOND                 X
               ID=TIMERID,                                             X
               BINTVL=INTERVAL,                                        X
               WAIT=YES
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BNO   CMDCALL                 NO ...
         CALL  CMDIMSVS,((9)),VL
         L     15,$ECT$DA
         USING $DA,15
         TM    $DACKCTL,$DACKINP       CHECKPOINT IN PROGRESS ?
         BO    CMDCC03                 YES ...
         B     CMDCALL
         DROP  15
*
CMDCC09  DS    0H
         TM    $ECTFLG1,$ECTIME        TIMEOUT HAS OCCURED ?
         BO    CMDCMPLT                YES ... CONT. WITHOUT RESP.
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(GCMD,(3),(2)),VL,MF=(E,MFL),ID=2
         CLC   TPSC,=C'QD'             NO MORE RESPONSE SEGMENTS ?
         BE    CMDCMPLT
         CLC   TPSC,=C'  '             GOOD STATUS CODE ?
         BE    CMDCC01                 YES ...
         B     DCERROR
         SPACE 3
CMDCD    CLC   TPSC,=C'CD'             COMMAND VIOLATES SECURITY ?
         BNE   CMDCH
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'203I'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
         SPACE 3
CMDCH    CLC   TPSC,=C'CH'             INTERNAL COMMAND ERROR ?
         BNE   CMDCM
         TM    MYFLAG,STATUSCH         SECOND TIME HERE ?
         BO    CMDCH01                 YES ...
         OI    MYFLAG,STATUSCH         SET FIRST TIME FLAG
         B     CMDCALL                 REISSUE CMD
CMDCH01  DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'204I'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
         SPACE 3
CMDCM    CLC   TPSC,=C'CM'             COMMAND COMPLETED, BUT RESULTED
         BNE   CMDBB                     IN AN EXCEPTION RESPONSE THAT
         L     1,$ECTMTPL                COULD NOT BE BUILT BECAUSE OF
         USING MTPLPTR,1                 AN INSUFFICIENT AMOUNT OF
         MVC   MTMSGID,=C'205E'          GENERAL WORK AREA (WKAP)
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     CMDCMPLT
         SPACE 3
CMDBB    CLC   TPSC,=C'  '             COMMAND COMPLETED, NO RESPONSE
         BNE   DCERROR
         CLI   4(2),C'/'               INITIAL RESPONSE ?
         BNE   CMDBB01                 YES ...
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'205I'        ISSUE DEFAULT MESSAGE
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     CMDCMPLT
CMDBB01  DS    0H
         BAL   14,PUTDATA              DISPLAY INITIAL RESPONSE
         SPACE 3
CMDCMPLT DS    0H
         TM    MYFLAG,FULL             COMMAND TO CONTINUE
         BNO   CMDCMP01                NO ...
         L     2,CPPLCBUF              RELOAD A(CBUF) FROM CPPL
         B     EXGEN
CMDCMP01 DS    0H
         TM    MYFLAG,DISCOUNT         GENERIC NAME COUNT TO DISPLAY ?
         BNO   RC00                    NO ...
         TM    $ECTCON1,$ECTCTR        *CONTROL COUNTER IS ACTIVE ?
         BZ    CMDCMP02                NO ...
         BM    RC00                    *CONTROL NOCOUNTER IS ACTIVE
         L     15,$ECTCUPT             GET CURRENT PROFILE
         LTR   15,15                   PROFILE AVAILABLE ?
         BZ    CMDCMP02                NO ...
         USING $UPT,15
         TM    $UPTFLG1,$UPTDCTR       DISPLAY NAME COUNT ?
         BNO   RC00                    NO ...
         DROP  15
CMDCMP02 DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'208I'
         LA    15,COUNT
         ST    15,MTINSRT1
         MVI   MTLEN1,X'84'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC00
         SPACE 3
DCERROR  DS    0H
         LA    4,2(14)
         LA    5,$ECT1OPT
         L     15,$ECTVAER
         CALL  (15),(TRXNAME,(4),(5),MFL),VL
         SPACE 3
RC12     LA    15,12
         B     RETURN
RC00     LA    15,0
RETURN   DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         TITLE '          BAL ROUTINES'
*---------------------------------------------------------------------*
*        BAL   ROUTINES
*---------------------------------------------------------------------*
         SPACE 3
CHECKFID DS    0H
         ST    14,FIDR14
         TM    $ECTCON1,$ECTFID        *CONTROL FID IS ACTIVE ?
         BOR   14                      YES ...
         BM    LOOKFID                 *CONTROL NOFID IS ACTIVE
         L     15,$ECTCUPT
         LTR   15,15
         BZ    LOOKFID
         USING $UPT,15
         TM    $UPTFLG1,$UPTFID        DISPLAY FORMAT ID ?
         BOR   14                      YES ...
         DROP  15
LOOKFID  DS    0H
         LA    0,FIDS#                 GET NUMBER OF HEADER FIDS
         LA    1,FIDS                  GET FIRST HEADER FID
         LA    15,4(2)
         CLI   0(15),X'15'             CARRIAGE CONTROL CHARACTER ?
         BNE   NOCCC                   NO ...
         LA    0,1(15)
         LH    1,0(2)
         BCTR  1,0
         STH   1,0(2)
         SH    1,=H'4'
         LA    14,4(2)
         LR    15,1
         MVCL  14,0
         LA    0,FIDS#                 GET NUMBER OF HEADER FIDS
         LA    1,FIDS                  GET FIRST HEADER FID
         LA    15,4(2)
NOCCC    CLC   0(3,15),0(1)
         BE    FID
         LA    1,3(1)                  NEXT HEADER FID
         BCT   0,NOCCC
NOFID    NI    MYFLAG,FF-DISFID        RESET FLAG
         L     14,FIDR14
         BR    14
FID      OI    MYFLAG,DISFID           RESPONSE HAS FORMAT IDENTIFIER
         L     14,FIDR14
         BR    14
         EJECT
PUTDATA  DS    0H
         ST    14,PUTR14
         XC    2(2,2),2(2)
         XC    ECB,ECB
         L     3,CPPLUPT
         L     4,CPPLECT
         L     15,$ECTPUTL
         PUTLINE OUTPUT=((2),SINGLE,DATA),                             X
               TERMPUT=(EDIT,WAIT),                                    X
               UPT=(3),                                                X
               ECT=(4),                                                X
               ECB=ECB,                                                X
               PARM=PUTMFL,                                            X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
         L     14,PUTR14
         BR    14
         EJECT
SETOKEN  DS    0H
         STM   14,12,SETOSA
         USING $CBUF,2                 R2=A(CBUF)
*                                      R9=A($ECT)
         LH    5,$CBUFO                GET CURRENT OFFSET IN CBUF
         LA    5,4(5,2)                A(CURRENT POSITION IN CBUF)
         MVI   TOKENL,X'00'            RESET LENGTH
         MVI   TOKENDLM,C' '           RESET DELIMITER
         MVI   TOKEN,C' '
         MVC   TOKEN+1(L'TOKEN-1),TOKEN   CLEAR TOKEN
         LA    15,TOKEN
         LH    6,$CBUFL                L'CBUF
         LA    6,0(6,2)                A(END OF CBUF)
SETO000  DS    0H
         CR    5,6                     END OF CBUF ?
         BE    SETO999                 YES ...
         CLI   0(5),C'.'               SPECIAL DELIMITER ?
         BE    SETO980                 YES ...
         CLI   0(5),C' '               IGNORE LEADING BLANKS
         BE    SETO001
         CLI   0(5),C'='               IGNORE LEADING EQUAL SIGN
         BE    SETO001
         CLI   0(5),C','               IGNORE LEADING COMMA
         BNE   SETO100
SETO001  DS    0H
         LA    5,1(5)
         B     SETO000
SETO100  DS    0H
         CR    5,6                     END OF CBUF ?
         BE    SETO999                 YES ...
         CLC   0(1,5),$ECTMA           SPECIAL MASK CHARACTER ?
         BE    SETO105                 YES ...
         CLC   0(1,5),$ECTMN           SPECIAL MASK CHARACTER ?
         BE    SETO105                 YES ...
         CLC   0(1,5),$ECTMAN          SPECIAL MASK CHARACTER ?
         BE    SETO105                 YES ...
         CLC   0(1,5),$ECTMANY         SPECIAL MASK CHARACTER ?
         BE    SETO105                 YES ...
         CLI   0(5),C'*'               START GROUP IDENTIFIER ?
         BE    SETO105                 YES ...
         CLI   0(5),C'#'               VALID ALPHA CHARACTER ?
         BE    SETO110                 YES ...
         CLI   0(5),C''               VALID ALPHA CHARACTER ?
         BE    SETO110                 YES ...
         CLI   0(5),C'$'               VALID ALPHA CHARACTER ?
         BE    SETO110                 YES ...
         CLI   0(5),C''''              SPECIAL CHARACTER ?
         BE    SETO300                 YES ...
         CLI   0(5),C'('               SPECIAL CHARACTER ?
         BE    SETO300                 YES ...
         CLI   0(5),C')'               SPECIAL CHARACTER ?
         BE    SETO300                 YES ...
         CLI   0(5),C'-'               SPECIAL DELIMITER?
         BE    SETO970                 YES ...
         CLI   0(5),C'='               SPECIAL DELIMITER?
         BE    SETO970                 YES ...
         CLI   0(5),C'.'               SPECIAL DELIMITER?
         BE    SETO980                 YES ...
         CLI   0(5),C'A'               VALID ALPHANUMERIC CHARACTER ?
         BL    SETO990                 NO ... DELIMITER FOUND
         B     SETO110
SETO105  DS    0H
         OI    TOKENFLG,MASKED         SET FLAG
SETO110  DS    0H
         LA    14,TOKEN+32             TRUNCATE FIELD IF IT IS
         CR    15,14                     OVER 32 BYTES.
         BE    SETO200
         MVC   0(1,15),0(5)            MOVE VALID CHARACTER
         LA    15,1(15)                NEXT BYTE IN TOKEN
SETO200  DS    0H
         LA    5,1(5)                  NEXT BYTE IN CBUF
         B     SETO100
SETO300  DS    0H                      PROCESS SPECIAL CHARACTER
         CLI   TOKEN,C' '              LEADING SPECIAL ?
         BNE   SETO970                 NO ... USE SPECIAL AS DELIMITER
SETO301  DS    0H
         MVC   TOKEN(1),0(5)           USE SPECIAL AS TOKEN
         LA    5,1(5)                  SKIP OVER SPECIAL
         LA    15,1(15)                NEXT BYTE IN TOKEN
         B     SETO999
SETO970  DS    0H
         MVC   TOKENDLM,0(5)           SET DELIMITER
         LA    5,1(5)                  SKIP OVER DELIMITER
         B     SETO999
SETO980  DS    0H                      PERIOD WAS DELIMITER
         MVI   TOKENDLM,C'.'           SET DELIMITER
         B     SETO999
SETO990  DS    0H
         MVI   TOKENDLM,C' '           SET DELIMITER
         LA    5,1(5)                  SKIP OVER DELIMITER
SETO999  DS    0H
         LA    14,TOKEN
         SR    15,14                   GET LENGTH OF TOKEN
         STC   15,TOKENL               AND SAVE IT
         LA    6,$CBUFDAT
         SR    5,6
         STH   5,$CBUFO                SET NEW OFFSET
         DROP  2
         SPACE 3
IMSKEY   DS    0H                      TOKEN IS VALID IMS KEYWORD ?
         CLI   TOKEN,C' '              TOKEN IS BLANK ?
         BE    IMSK999                 YES ...
         L     2,CKWD                  A(DFSCKWD0)
IMSK000  DS    0H
         CLC   0(13,2),TOKEN           IMS COMMAND KEYWORD ?
         BE    IMSK010                 YES ...
         CLC   0(3,2),=X'FFFFFF'       LAST ENTRY IN KEYWORD TABLE ?
         BE    IMSK020                 YES ...
         LA    2,16(2)                 NEXT ENTRY (IF IMS V1R3)
         TM    0(2),X'C0'              FIRST BYTE IS FLAG BYTE ?
         BO    IMSK000                 NO ... IS IMS V1R3
         LA    2,1(2)                  SKIP FLAG BYTE (IMS V2R2)
         B     IMSK000
IMSK010  DS    0H                      TOKEN IS VALID IMS KEYWORD
         OI    TOKENFLG,KEYWORD        SET FLAG
         TM    MYFLAG,LISTART          GENERIC NAME LIST ACTIVE ?
         BO    GENK020                 YES ...
         MVC   IKEY,13(2)              SAVE IKEY VALUE
         SPACE 3
GENKEY   DS    0H                      KEYWORD WITH GENERIC SUPPORT ?
         NI    TOKENFLG,FF-GENKEYW     RESET FLAG
         LA    2,GENCKWD               A(GENERIC KEYWORD TABLE)
GENK000  DS    0H
         CLC   IKEY,0(2)               KEYWORD WITH GENERIC SUPPORT ?
         BE    GENK010                 YES ...
         CLC   =X'FFFFFF',0(2)         LAST TABLE ENTRY ?
         BE    GENK020                 YES ...
         LA    2,4(2)                  NEXT ENTRY
         B     GENK000
GENK010  DS    0H
         OI    TOKENFLG,GENKEYW        SET FLAG
         MVC   IKEYO,3(2)              SET OFFSET FROM $ECTCBTF
         B     IMSK999
GENK020  DS    0H
         TM    MYFLAG,LISTART
         BNO   IMSK999
         OI    MYFLAG,LIEND            GENERIC NAME LIST COMPLETE
         B     IMSK999
         SPACE 3
IMSK020  DS    0H                      TOKEN IS NO IMS KEYWORD
         TM    TOKENFLG,KEYWORD+GENKEYW  PREV. TOKEN WAS GENERIC KEY
         BNO   IMSK021                   NO ...
         OI    MYFLAG,LISTART          SET FLAG
IMSK021  DS    0H
         NI    TOKENFLG,FF-(KEYWORD+GENKEYW)  RESET FLAG
         TM    MYFLAG,LISTART+LIEND    NAME LIST PROCESSING ACTIVE ?
         BNM   IMSK999                 NO ...
         TM    TOKENFLG,MASKED         TOKEN CONTAINS MASK BYTE ?
         BNO   IMSK999                 NO ...
         OI    MYFLAG,GENCMD           SET FLAG
         SPACE 3
IMSK999  DS    0H
         LM    14,12,SETOSA
         BR    14
*
SETOSA   DS    15A
         EJECT
SETNAME  DS    0H
         STM   14,12,SETNSA
*                                      R9=A($ECT)
         LM    5,6,0(1)     R1=A(XNCBUFA/XNCBUFL OR XNGRPEA/XNGRPEL)
*
         MVI   NAME,C' '
         MVC   NAME+1(L'NAME-1),NAME      CLEAR NAME
         MVI   NAMEL,X'00'             RESET LENGTH
         LTR   6,6
         BNP   SETN1000
         LA    15,NAME
         LA    6,0(6,5)
         NI    NAMEFLG,FF-GROUP
         NI    NAMEFLG,FF-GENAME
         CLI   0(5),C'*'               GROUP NAME ?
         BNE   SETN100
         OI    NAMEFLG,GROUP
         LA    5,1(5)
SETN100  DS    0H
         CR    5,6                     END OF CBUF ?
         BE    SETN990                 YES ...
         CLC   0(1,5),$ECTMA           SPECIAL MASK CHARACTER ?
         BE    SETN105                 YES ...
         CLC   0(1,5),$ECTMN           SPECIAL MASK CHARACTER ?
         BE    SETN105                 YES ...
         CLC   0(1,5),$ECTMAN          SPECIAL MASK CHARACTER ?
         BE    SETN105                 YES ...
         CLC   0(1,5),$ECTMANY         SPECIAL MASK CHARACTER ?
         BE    SETN105                 YES ...
         CLI   0(5),C'-'               HYPHEN ?
         BE    SETN980                 YES... DELIMITER FOUND
         CLI   0(5),C' '               BLANK ?
         BE    SETN990                 YES... DELIMITER FOUND
         CLI   0(5),C'('               BRACKET ?
         BE    SETN990                 YES... DELIMITER FOUND
         CLI   0(5),C')'               BRACKET ?
         BE    SETN990                 YES... DELIMITER FOUND
         B     SETN110
SETN105  DS    0H
         OI    NAMEFLG,GENAME          SET FLAG
SETN110  DS    0H
         MVC   0(1,15),0(5)            MOVE VALID CHARACTER
         LA    15,1(15)                NEXT BYTE IN NAME
         LA    5,1(5)                  NEXT BYTE IN CBUF
         B     SETN100
SETN980  DS    0H                      HYPHEN WAS DELIMITER
         LA    5,1(5)                  SKIP OVER DELIMITER
         NI    NAMEFLG,FF-(MATCHES+LRANGE)
         OI    NAMEFLG,FRANGE          SET FLAG
         B     SETN999
SETN990  DS    0H                      BLANK WAS DELIMITER
         LA    5,1(5)                  SKIP OVER DELIMITER
         TM    NAMEFLG,FRANGE
         BNO   SETN992
         NI    NAMEFLG,FF-(FRANGE+LCOUNT)
         OI    NAMEFLG,LRANGE
         B     SETN999
SETN992  DS    0H
         NI    NAMEFLG,FF-(FRANGE+LRANGE)
         OI    NAMEFLG,MATCHES
SETN999  DS    0H
         LA    14,NAME
         SR    15,14                   GET LENGTH OF NAME
         LTR   15,15
         BNZ   SETN999A
         TM    NAMEFLG,GROUP
         BNO   SETN999A
         NI    NAMEFLG,FF-GROUP
         OI    NAMEFLG,GENAME
         MVI   NAME,C'*'
         LA    15,1
SETN999A DS    0H
         STC   15,NAMEL                AND SAVE IT
         LR    6,5
         S     6,0(1)                  NEW ADDR - OLD ADDR = NEW LENGTH
         LCR   6,6
         A     6,4(1)
         STM   5,6,0(1)
SETN1000 DS    0H
         LM    14,12,SETNSA
         BR    14
*
SETNSA   DS    15A
NAMEL    DS    C
NAME     DS    CL31
NAMEFLG  DC    X'00'
FRANGE   EQU   X'80'                   RETURN FIRST NAME OF RANGE
LRANGE   EQU   X'40'                   RETURN LAST NAME OF RANGE
MATCHES  EQU   X'20'                   RETURN ALL MATCHES
GROUP    EQU   X'10'                   NAME IS GROUP NAME
GENAME   EQU   X'08'                   NAME HAS MASK CHARACTER
LCOUNT   EQU   X'04'                   COUNTER SET FOR LRANGE
         EJECT
EXMATCH  DS    0H                      EXPAND MATCHING NAMES
         STM   14,12,EXMSA
*
         L     8,XNCBEA                A($CBE)
         USING $CBE,8
         L     1,XNCBEEA               A(CURRENT $CBENTRY)
         USING $CBENTRY,1
         LA    2,MASK                  A(NAME MASK)
         L     3,$CBELAST              A(LAST NAME IN $CBE)
         LM    6,7,XNIBUFA
         STM   6,7,XNLRNGA
EXM000   DS    0H
         BAL   14,MATCH                NAME MATCHES MASK ?
         BE    EXM010                  YES ...
EXM002   DS    0H
         CR    3,1                     LAST ENTRY IN $CBE ?
         BE    EXM005                  YES ...
         LA    1,$CBEENTL(1)           NEXT NAME IN $CBE
         B     EXM000
EXM005   DS    0H
         L     8,$CBENEXT              A(NEXT $CBE)
         LA    8,0(8)                  REMOVE HIGHORDER
         LTR   8,8                     $CBE WAS LAST IN CHAIN ?
         BZ    EXM090                  YES ...
         LA    1,$CBE1ST               A(FIRST NAME IN $CBE)
         L     3,$CBELAST              A(LAST NAME IN $CBE)
         B     EXM000
MCBENAME MVC   0(0,6),$CBENAME         MOVE NAME
EXM010   DS    0H                      MATCH FOUND !
         SR    15,15
         IC    15,$CBENAML             GET LENGTH OF $CBENAME
         LM    6,7,XNIBUFA
         CR    7,15                    ENOUGH SPACE IN IBUF ?
         BL    EXMNSPC                 NO ...
         TM    NAMEFLG,FRANGE          FIRST IN RANGE REQUIRED ?
         BNO   EXM012                  NO ...
         AH    15,=H'9'                SPACE FOR HYPHEN AND LAST NAME
         CR    7,15                    ENOUGH SPACE IN IBUF ?
         BL    EXMNSPC                 NO ...
         SR    15,15
         IC    15,$CBENAML             RESTORE LENGTH OF $CBENAME
EXM012   DS    0H                      MATCH FOUND !
         BCTR  15,0
         EX    15,MCBENAME
         LA    15,1(15)
         LA    6,0(15,6)               NEW A(RETAREA)
         SR    7,15                    GET NEW LENGTH
         BZ    EXMNSPC                 NO MORE SPACE IN IBUF
         TM    NAMEFLG,FRANGE          FIRST IN RANGE REQUIRED ?
         BO    EXM090F                 YES ...
         MVI   0(6),C' '               SEPERATOR
         LA    6,1(6)                  NEW A(RETAREA)
         BCTR  7,0                     GET NEW LENGTH
         TM    NAMEFLG,LRANGE          LAST IN RANGE REQUIRED ?
         BO    EXM020                  YES ...
         STM   6,7,XNIBUFA             AND SAVE IT
         L     0,COUNT                 INCREMENT COUNT
         A     0,=F'1'                         ... GENERIC MASK
         ST    0,COUNT                        NEITHER FRANGE NOR LRANGE
         OI    MYFLAG,DISCOUNT
         B     EXM002
EXM020   DS    0H
         STM   6,7,XNLRNGA
         TM    NAMEFLG,LCOUNT          COUNTER FOR LRANGE ALREADY SET
         BO    EXM002
         OI    NAMEFLG,LCOUNT          SET FLAG
         L     0,COUNT                 INCREMENT COUNT
         A     0,=F'1'                         ... GENERIC MASK
         ST    0,COUNT                             LRANGE ONLY
         OI    MYFLAG,DISCOUNT
         B     EXM002
EXMNSPC  DS    0H
         TM    NAMEFLG,FRANGE          FIRST IN RANGE REQUIRED ?
*        BO    ...                     YES ... CANNOT ISSUE COMMAND
         OI    MYFLAG,FULL             SET FLAG
         ST    8,XNCBEA
         ST    1,XNCBEEA
         B     EXM090
EXM090F  DS    0H
         MVI   0(6),C'-'               INSERT SEPERATOR
         LA    6,1(6)                  NEW A(RETAREA)
         BCTR  7,0                     GET NEW LENGTH
         STM   6,7,XNIBUFA             AND SAVE IT
         L     0,COUNT                 INCREMENT COUNT
         A     0,=F'1'                         ... GENERIC MASK
         ST    0,COUNT                             FRANGE ONLY
         OI    MYFLAG,DISCOUNT
         B     EXMEND
EXM090   DS    0H
         TM    NAMEFLG,LRANGE
         BNO   EXMEND
         LM    6,7,XNLRNGA
         STM   6,7,XNIBUFA
EXMEND   DS    0H
         LM    14,12,EXMSA
         BR    14
*
         DROP  1
EXMSA    DS    15A
MASK     DS    CL8                     CURRENT NAME MASK
*
         EJECT
MATCH    DS    0H
         STM   14,12,MATCHSA
*              INPUT:     R1=A($CBENTRY)
*                         R2=A(NAME MASK)
*                         R9=A($ECT)
*              OUTPUT:    CONDITION CODE IS SET AS THE FOLLOWING
*                         INSTRUCTION WOULD DO:
*                            CLC  $CBENAME,MASK
*                            BH   ...           $CBENAME IS HIGH
*                            BL   ...           $CBENAME IS LOW
*                            BE   ...           $CBENAME MATCHES MASK
         USING $CBENTRY,1
         LA    1,$CBENAME
         DROP  1
         LA    3,8
MATCHBEG DS    0H
         CLI   0(2),X'40'              BLANK ?
         BE    MATCHX40                YES ...
         CLC   0(1,2),$ECTMA           ALPHA MASK ?
         BE    MATCHA                  YES ...
         CLC   0(1,2),$ECTMN           NUMERIC MASK ?
         BE    MATCHN                  YES ...
         CLC   0(1,2),$ECTMAN          ALPHANUMERIC MASK ?
         BE    MATCHAN                 YES ...
         CLC   0(1,2),$ECTMANY         ANY MASK ?
         BE    MATCHRET                YES ... $CBENAME MATCHES MASK
         CLC   0(1,2),0(1)             SPECIFIC CHARACTER
         BNE   MATCHRET                NO ... $CBENAME IS LOW OR HIGH
MATCHING DS    0H
         LA    1,1(1)
         LA    2,1(2)
         BCT   3,MATCHBEG
         B     MATCHRET                $CBENAME MATCHES MASK
MATCHX40 DS    0H
         CLI   0(1),X'40'              SAME LENGTH ?
         B     MATCHRET                $CBENAME MATCHES MASK OR IS HIGH
MATCHAN  DS    0H
         CLI   0(1),X'40'              ANY CHAR BUT BLANK ?
         BE    MATCHLOW                NO ...
         CLC   0(1,1),0(1)             SET CONDITION CODE TO EQUAL
         B     MATCHING
MATCHLOW DS    0H
         CLI   0(1),X'FF'              $CBENAME IS SHORTER THAN MASK
         B     MATCHRET
MATCHA   DS    0H
         LA    4,ALPHA                 A(VALID CHARACTERS)
         LH    5,=AL2(L'ALPHA)
         B     MATCHMSK
MATCHN   DS    0H                      A(VALID CHARACTERS)
         LA    4,NUMERIC
         LH    5,=AL2(L'NUMERIC)
MATCHMSK DS    0H
         CLC   0(1,1),0(4)
         BE    MATCHING
         LA    4,1(4)
         BCT   5,MATCHMSK              $CBENAME IS HIGH OR LOW
MATCHRET DS    0H
         LM    14,12,MATCHSA
         BR    14
*
MATCHSA  DS    15A
ALPHA    DC    C'#$ABCDEFGHIJKLMNOPQRSTUVWXYZ'
NUMERIC  DC    C'#0123456789'
*
         TITLE '          DECLARATIONS'
*---------------------------------------------------------------------*
*              DECLARATIONS
*---------------------------------------------------------------------*
         SPACE 3
LSA      DS    18A
*
FIDR14   DS    A
PUTR14   DS    A
*
ECB      DS    F
*
MFL      CALL  ,(,,,,,,,,,,,,,,,,,),MF=L
PUTMFL   PUTLINE MF=L                  PUTLINE PARAMETER BLOCK
*
IOPL     DS    0F                      I/O PARAMETER BLOCK
IOPLUPT  DS    A
IOPLECT  DS    A
IOPLECB  DS    A
IOPLIOPB DS    A
*
PCBPTRS  DS    0A
TPPTR    DS    A
*
IMS      DC    C'IMS'
CMDVERB  DC    CL8' '
*
FF       EQU   X'FF'
*
MYFLAG   DC    X'00'
DISFID   EQU   X'80'       DISPLAY IMS FORMAT IDENTIFIER ON TERMINAL
STATUSCH EQU   X'40'       PREVENT RECURSIVE ERROR
BADENV   EQU   X'20'       BAD ENVIRONMENT
LISTART  EQU   X'10'       BEGIN WITH NAME LIST PROCESSING
LIEND    EQU   X'08'       NAME LIST PROCESSING COMPLETED
GENCMD   EQU   X'04'       GENERIC NAME LIST IN CBUF
FULL     EQU   X'02'       IBUF IS FULL
DISCOUNT EQU   X'01'       GENERIC NAME LIST COUNT IS VALID
*
TOKEN    DS    CL32                    CONTAINS TOKEN FROM CBUF
TOKENL   DS    C                       CURRENT LENGTH OF TOKEN
TOKENDLM DS    C                       TOKEN DELIMITER
TOKENFLG DC    X'00'
KEYWORD  EQU   X'80'       TOKEN CONTAINS VALID IMS KEYWORD
GENKEYW  EQU   X'40'       KEYWORD WITH GENERIC SUPPORT
MASKED   EQU   X'20'       TOKEN CONTAINS GENERIC MASK BYTE
*
IKEY     DS    CL3                     IKEY VALUE FROM DFSCKWD0
IKEYO    DS    CL1         RELATIVE NUMBER OF CONTROL BLOCK TYPE
*
COUNT    DC    F'0'
*
BUFL     DC    H'0'                    LENGTH OF EVALUATED CBUF
BUFO     DC    H'0'
BUFL1    DC    H'0'                    LENGTH OF 1ST PART OF COMMAND
BUFO1    DC    H'0'                    OFFSET TO 1ST PART OF COMMAND
BUFL2    DC    H'0'                    LENGTH OF NAME LIST IN CBUF
BUFO2    DC    H'0'                    OFFSET TO NAME LIST IN CBUF
BUFL3    DC    H'0'                    LENGTH OF 3RD PART OF COMMAND
BUFO3    DC    H'0'                    OFFSET TO 3RD PART OF COMMAND
*
XNCBUFA  DS    A                       CURRENT A(CBUF)
XNCBUFL  DS    A
XNIBUFA  DS    A                       CURRENT A(IBUF)
XNIBUFL  DS    A
XNGRPEA  DS    A                       CURRENT A($GRPE)
XNGRPEL  DS    A
XNCBEA   DS    A                       CURRENT A($CBE)
XNCBEEA  DS    A
XNLRNGA  DS    A                       CURRENT A(IBUF WITH LRANGE)
XNLRNGL  DS    A
*
TRXNAME  DC    C'CMDIMS  '
ISRT     DC    C'ISRT'
CMD      DC    C'CMD '
GCMD     DC    C'GCMD'
*
TIMERID  DS    A
INTERVAL DS    A
*
CBUF140  DS    0CL136
         DS    H                       LL
         DS    H                       ZZ
         DS    CL132                   COMMAND STRING
*
FIDS     EQU   *
         DC    C'A00'
         DC    C'A01'
         DC    C'A70'
         DC    C'A51'
         DC    C'A52'
         DC    C'A53'
         DC    C'A54'
         DC    C'A55'
         DC    C'A56'
         DC    C'A57'
         DC    C'A58'
         DC    C'A59'
         DC    C'A60'
         DC    C'A61'
         DC    C'A02'
         DC    C'A03'
         DC    C'A50'
         DC    C'A71'
         DC    C'A04'
         DC    C'A72'
         DC    C'B70'
         DC    C'B01'
         DC    C'B02'
         DC    C'B03'
         DC    C'B50'
         DC    C'C00'
         DC    C'C01'
         DC    C'C03'
         DC    C'C70'
         DC    C'C71'
         DC    C'C53'
         DC    C'C54'
         DC    C'C50'
         DC    C'C51'
         DC    C'C52'
         DC    C'C02'
         DC    C'D70'
         DC    C'D71'
         DC    C'D72'
         DC    C'D73'
         DC    C'D74'
         DC    C'D75'
         DC    C'D50'
         DC    C'D51'
         DC    C'D03'
         DC    C'D04'
         DC    C'D01'
         DC    C'D11'
         DC    C'D05'
         DC    C'D15'
         DC    C'D06'
         DC    C'D07'
         DC    C'D08'
         DC    C'D09'
         DC    C'D10'
         DC    C'E71'
         DC    C'E01'
         DC    C'F70'
         DC    C'F01'
         DC    C'F50'
         DC    C'F02'
         DC    C'G00'
         DC    C'G01'
         DC    C'G02'
         DC    C'G03'
         DC    C'G50'
         DC    C'G51'
         DC    C'G06'
         DC    C'G07'
         DC    C'G08'
         DC    C'G52'
         DC    C'G53'
         DC    C'G54'
         DC    C'G55'
         DC    C'G70'
         DC    C'H70'
         DC    C'H71'
         DC    C'H72'
         DC    C'H73'
         DC    C'H03'
         DC    C'H11'
         DC    C'H52'
         DC    C'H53'
         DC    C'H54'
         DC    C'H04'
         DC    C'H05'
         DC    C'H12'
         DC    C'H50'
         DC    C'H51'
         DC    C'H07'
         DC    C'H08'
         DC    C'H09'
         DC    C'H10'
         DC    C'H74'
         DC    C'H31'
         DC    C'H75'
         DC    C'H34'
         DC    C'H76'
         DC    C'H35'
         DC    C'H36'
         DC    C'I70'
         DC    C'I71'
         DC    C'I01'
         DC    C'I02'
         DC    C'I50'
         DC    C'I51'
         DC    C'I03'
         DC    C'J70'
         DC    C'J01'
         DC    C'J50'
         DC    C'J51'
         DC    C'J52'
         DC    C'J02'
         DC    C'K70'
         DC    C'K01'
         DC    C'K50'
         DC    C'K71'
         DC    C'K02'
         DC    C'L70'
         DC    C'L01'
         DC    C'L71'
         DC    C'L02'
         DC    C'L50'
         DC    C'M00'
         DC    C'M01'
         DC    C'M50'
         DC    C'M02'
         DC    C'M03'
         DC    C'M04'
         DC    C'M05'
         DC    C'N00'
         DC    C'N01'
         DC    C'N03'
         DC    C'N70'
         DC    C'N50'
         DC    C'N71'
         DC    C'N02'
         DC    C'N04'
         DC    C'P70'
         DC    C'P01'
         DC    C'P50'
         DC    C'Q70'
         DC    C'Q71'
         DC    C'Q72'
         DC    C'Q02'
         DC    C'Q01'
         DC    C'Q03'
         DC    C'Q50'
         DC    C'R70'
         DC    C'R01'
         DC    C'R50'
         DC    C'S00'
         DC    C'S06'
         DC    C'S01'
         DC    C'S02'
         DC    C'S50'
         DC    C'S70'
         DC    C'S03'
         DC    C'S04'
         DC    C'T70'
         DC    C'T71'
         DC    C'T50'
         DC    C'T02'
         DC    C'T03'
         DC    C'T51'
         DC    C'T04'
         DC    C'T05'
         DC    C'T06'
         DC    C'T07'
         DC    C'T08'
         DC    C'U00'
         DC    C'U50'
         DC    C'U70'
         DC    C'U71'
         DC    C'U72'
         DC    C'U01'
         DC    C'U73'
         DC    C'U02'
         DC    C'U74'
         DC    C'U03'
         DC    C'U04'
         DC    C'U75'
         DC    C'U05'
         DC    C'U06'
         DC    C'U76'
         DC    C'U07'
         DC    C'U77'
         DC    C'U08'
         DC    C'U78'
         DC    C'U09'
         DC    C'U10'
         DC    C'U79'
         DC    C'U51'
         DC    C'V70'
         DC    C'V00'
         DC    C'V01'
         DC    C'V71'
         DC    C'V10'
         DC    C'V11'
         DC    C'V50'
         DC    C'V51'
         DC    C'W70'
         DC    C'W00'
         DC    C'W10'
         DC    C'W01'
         DC    C'W02'
         DC    C'W03'
         DC    C'W13'
         DC    C'W23'
         DC    C'W04'
         DC    C'X99'
         DC    C'X1 '
         DC    C'X2 '
         DC    C'X3 '
         DC    C'X4 '
         DC    C'X5 '
         DC    C'X6 '
         DC    C'XSB'
         DC    C'XSB'
         DC    C'X7 '
         DC    C'X8 '
         DC    C'X9 '
         DC    C'X10'
         DC    C'X11'
         DC    C'X12'
         DC    C'X13'
         DC    C'X14'
         DC    C'X15'
         DC    C'X16'
         DC    C'Y01'
         DC    C'Y02'
         DC    C'Y03'
FIDS#    EQU   (*-FIDS)/3
*
CKWD     DC    V(DFSCKWD0)             A(COMMAND KEYWORD TABLE)
*
GENCKWD  EQU   *        COMMAND KEYWORDS WITH GENERIC NAME LIST SUPPORT
         DC    C'ARE',AL1(00)          RELATIVE NUMBER OF IMS CONTROL
         DC    C'DAT',AL1(01)          BLOCK TYPE
         DC    C'DBD',AL1(02)
         DC    C'LIN',AL1(03)
         DC    C'LNK',AL1(04)
         DC    C'LTE',AL1(05)
         DC    C'MSN',AL1(06)
         DC    C'NOD',AL1(07)
         DC    C'PRO',AL1(08)
         DC    C'PSB',AL1(09)
         DC    C'RTC',AL1(10)
         DC    C'TRA',AL1(11)
         DC    X'FFFFFF'               END OF TABLE INDICATOR
*
         TITLE '          LITERAL POOL'
*---------------------------------------------------------------------*
*              LITERAL POOL
*---------------------------------------------------------------------*
         SPACE 3
         LTORG
         TITLE '          DSECTS'
*---------------------------------------------------------------------*
*              DSECTS
*---------------------------------------------------------------------*
         SPACE 3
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
         SPACE 3
IBUF     DSECT                         COMMAND BUFFER
IBUFL    DS    H
IBUFO    DS    H
IBUFDATA DS    C
         SPACE 3
         SPACE 3
         IKJUPT                        SUBPOOL   0   KEY 8
         SPACE 3
         IKJECT                        SUBPOOL   1   KEY 8
         SPACE 3
         IKJCPPL                       SUBPOOL   1   KEY 8
         SPACE 3
         IKJGTPB                       SUBPOOL   1   KEY 8
         SPACE 3
*
         $ECT  DSECT=YES
         $DA   DSECT=YES
         $UPT  DSECT=YES
         $GRP  DSECT=YES
         $CBE
         $CBUF
*
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CMDIMS
