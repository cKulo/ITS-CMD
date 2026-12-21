         MACRO
&LABEL   PCB   &PCB
&LABEL   L     3,&PCB.PTR
         AIF   ('&PCB'(1,2) EQ 'DB').DBUSING
         AIF   ('&PCB'(1,2) EQ 'AL').ALUSING
         AIF   ('&PCB'(1,2) EQ 'RE').ALUSING
         USING &PCB.PCB,3
         MEXIT
.ALUSING USING ALTPCB,3
         MEXIT
.DBUSING USING DBPCB,3
         MEND
*
CMD      TITLE '*** CMD   EXECUTE TSO UNDER IMS/VS ***'
CMD      AMODE 24
CMD      RMODE 24
CMD      CSECT
         SAVE  (14,12),,CMD-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15                   LOAD FIRST BASE REGISTER
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)             LOAD SECOND BASE REGISTER
         LA    12,0(15,11)             LOAD THIRD BASE REGISTER
         USING CMD,10,11,12
         LA    15,LSA
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         STM   10,13,TIMERREG          SAVE BASE REGISTERS
         XR    8,8                     PRESET BASE OF ECT
*
         ST    1,PCBLIST               SAVE A(PCBLIST)
         LM    1,4,0(1)
         LA    1,0(1)                  REMOVE HIGHORDER
         LA    2,0(2)                  REMOVE HIGHORDER
         LA    3,0(3)                  REMOVE HIGHORDER
         LA    4,0(4)                  REMOVE HIGHORDER
         STM   1,4,PCBPTRS
         LTR   1,1
         BZ    BADPCB
         LTR   2,2
         BZ    BADPCB
         LTR   3,3
         BZ    BADPCB
         LTR   4,4
         BZ    BADPCB
*
         L     0,=V(AAACOPYR)
         LTR   0,0
         BNZ   CALLIX
         EX    0,*
*
CALLIX   DS    0H
         MVC   $IXPSSNM,$ECTSSID
         OI    $IXPFLG1,$IXP1OSW
         XC    $IXPAPF0,$IXPAPF0
         XC    $IXPAPF1,$IXPAPF1
*
         CALL  CMDIX,($IXPL),VL        CALL INITIALIZATION EXIT
*
         MVC   $ECTSSID,$IXPSSNM
         MVC   $ECTAPF0,$IXPAPF0
         MVC   $ECTAPF1,$IXPAPF1
*
         CH    15,=H'0'                0 .... APF AVAILABLE
         BE    IXRC00
         CH    15,=H'4'                4 .... APF NOT AVAILABLE
         BE    IXRC04
         CH    15,=H'8'                8 ... INITALIZATON ERROR
         BE    BADIXENV
         B     BADIX
         SPACE 3
IXRC00   DS    0H
         BAL   14,TESTAUTH
         LTR   15,15
         BNZ   BADAPF
         $APF  ON,LOCK=APFLOCK
         L     1,16                    A(CVT)
         L     1,0(1)                  A(TCB WORDS)
         L     1,12(1)                 A(CURRENT ASCB)
         USING ASCB,1
         L     2,ASCBASXB              A(ASXB)
         DROP  1
         USING ASXB,2
         MODESET KEY=ZERO              PSCB,ASXB ARE KEY 0
         L     3,ASXBLWA               A(LOGON WORK AREA)
         USING LWA,3
         L     4,LWAPSCB               A(PSCB)
         USING PSCB,4
         L     5,PSCBUPT               A(UPT)
         L     6,LWAPECT               A(ECT)
         DROP  2,3,4
         MODESET KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
         ST    3,LWAADDR               SAVE A(LWA)
         ST    4,CPPLPSCB
         ST    5,CPPLUPT
         ST    6,CPPLECT
         LTR   3,3
         BZ    BADENV
         B     CHECKTSO
         SPACE 3
CMDGCPPL DS    0H
         SAVE  (14,12),,CMDGCPPL-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS   00000400
         LM    2,5,0(1)                LOAD CPPL
         ST    1,CMDACPPL-CMDGCPPL(15)
         STM   2,5,CMDCPPL-CMDGCPPL(15)
         LR    15,1                                                     00000500
         RETURN (14,12),T,RC=(15)                                       00000600
         SPACE
CMDACPPL DS    A
CMDCPPL  DS    4A
         SPACE 3
IXRC04   DS    0H
         LA    1,CMDGCPPL
         IDENTIFY EP=CMDGCPPL,ENTRY=(1)
         LTR   15,15
         BNZ   BADIDENT
         MVC   BUFLEN,=F'9'            SET LENGTH OF BUFFER
         XC    RETCODE,RETCODE
         XC    RSNCODE,RSNCODE
         XC    ABNDCODE,ABNDCODE
         LINK  EP=TSOLNK,PARAM=(FLAGS,BUFFER,BUFLEN,                   X
               RETCODE,RSNCODE,ABNDCODE),VL=1
         CH    15,=H'4'
         BNE   BADGCPPL
         L     1,RETCODE               RETCODE=A(CPPL)
         MVC   CPPLUPT(3*4),CMDCPPL+4  SET A(UPT,PSCB,ECT)
         SPACE 3
*
CHECKTSO DS    0H
         L     1,16                    A(CVT)
         USING CVT,1
         L     1,CVTTVT
         USING TSVT,1
         CLC   TSVTTSOL,=C'1040'       TSO/E VERSION 1 RELEASE 4
         BL    BADTSO                  IS REQUIRED FOR SUBSTACK PROC
         DROP  1
*
CHECKPDS DS    0H
         L     15,$ECTVBP
         CALL  (15),(OPEN,SYSPROC),VL
         LTR   15,15
         BNZ   BADOPEN
         SPACE 3
         L     15,$ECTVBP
         CALL  (15),(FIND,$$INIT),VL
         LTR   15,15
         BNZ   BAD$$I
         L     15,$ECTVBP
         CALL  (15),(FIND,$$CMD),VL
         LTR   15,15
         BNZ   BAD$$C
         L     15,$ECTVBP
         CALL  (15),(FIND,$$AOI),VL
         LTR   15,15
         BNZ   BAD$$A
*
INITECT  DS    0H                      INIT ENVIRONMENT CONTROL TABLE
         L     8,CPPLECT
         USING ECT,8                   PERMANENT ADDRESSABILITY TO ECT
         LA    1,$ECT
         ST    1,ECTUSER
*
INIT$ECT DS    0H                      INIT ECT USER EXTENSION
         L     1,PCBLIST
         ST    1,$ECTPCBL              SAVE A(PCBLIST)
*
         L     0,=A($CBUFLNG)          GET MAX LENGTH OF CBUF
         GETMAIN R,LV=(0)
         USING $CBUF,1
         ST    1,$ECTCBUF
         MVC   $CBUFL,=H'4'            SET CURRENT LENGTH OF CBUF
         MVC   $CBUFO,=H'0'            RESET OFFSET
         DROP  1
*
         MVC   $ECTUPT,CPPLUPT
         MVC   $ECTPSCB,CPPLPSCB
         MVC   $ECTECT,CPPLECT
*
         L     0,=A($INPUTL)
         GETMAIN R,LV=(0)
         ST    1,$ECTIDLI
*
         L     0,=A($OUTPUTL)
         GETMAIN R,LV=(0)
         ST    1,$ECTODLI
*
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(GSCD,(3),$ECTGSCD),VL,MF=(E,MFL)
         CLC   TPSC,=C'  '
         BNE   PCBERROR
*
         STCK  $ECTTODC                STORE TOD CLOCK VALUE
*
         L     1,16                    A(CVT)
         USING CVT,1
         ST    1,$ECTCVT               STORE A (CVT)
*
         L     15,CVTGETL              A(IKJGETL)
         ST    15,$ECTGETL
*
         L     15,CVTPUTL              A(IKJPUTL)
         ST    15,$ECTPUTL
*
         L     15,CVTSTCK              A(IKJSTACK)
         ST    15,$ECTSTCK
*
         L     15,CVTSCAN              A(IKJSCAN)
         ST    15,$ECTSCAN
*
         L     15,CVTPARS              A(IKJPARS)
         ST    15,$ECTPARS
*
         L     15,CVTEFF02             A(IKJEFF02)
         ST    15,$ECTEFF2
*
         L     2,CVTTVT                A(TSO VECTOR TABLE)
         USING TSVT,2
         L     15,TSVTVACC             A(IKJCT441)
         ST    15,$ECT441
*
         L     15,TSVTASF              A(IKJEFTSR)
         ST    15,$ECTTSR
         DROP  1,2
*
         LA    15,MTPARML
         ST    15,$ECTMTPL
*
         LA    15,CMD$UPT
         ST    15,$ECTIUPT             SAVE PROF OF ITSCLIST
         ST    15,$ECTCUPT             SAVE CURRENT PROF FOR $$INIT
         ST    15,$ECTDUPT             SAVE DEFAULT PROFILE
*
         LA    15,$IXPL                A(INIT EXIT PARMLIST)
         ST    15,$ECTIXPL
*
INITMTPL DS    0H                      INIT IKJEFF02 PARMLIST
         LA    15,MTCSECTP
         ST    15,MTPLPTR
         LA    15,CPPL
         ST    15,MTCPPLP
         L     15,=V(CMDMT)
         ST    15,MTCSECTP
         OI    MTSW1,MTPUTLSW
*
INITIOPL DS    0H                      INIT IOPL
         MVC   IOPLUPT,$ECTUPT
         MVC   IOPLECT,$ECTECT
*
INITCSPL DS    0H                      INIT CSPL
         MVC   CSPLUPT,$ECTUPT
         MVC   CSPLECT,$ECTECT
*
INITGFCP DS    0H                      INIT GFCP
         LA    1,CPPL
         ST    1,GFCPPLP
*
INITPPL  DS    0H                      INIT PPL
         MVC   PPLUPT,$ECTUPT
         MVC   PPLECT,$ECTECT
         MVC   PPLCBUF,$ECTCBUF
*
SETESTAE DS    0H
         WXTRN CMDESTAE
         L     2,=V(CMDESTAE)
         LTR   2,2
         BZ    SESTAE01
         LA    3,$ECT
         ESTAE (2),TERM=YES,PARAM=(3)
         LTR   15,15
         BNZ   SESTAE01
         OI    $ECTFLG1,$ECTEST
         B     INIT$DA
SESTAE01 DS    0H
         WTO   'CMD030I  UNABLE TO ESTABLISH ESTAE ENVIRONMENT',       X
               ROUTCDE=11
         B     RC12
*
INIT$DA  DS    0H                      INIT DATA AREA
         CALL  CMDIMSVS,($ECT),VL
*
INITVP   DS    0H                      INIT VARIABLE SERVICES
         MVC   $ECTPCMD,=CL8'VINIT'
         XC    CPPLCBUF,CPPLCBUF
         LA    1,CPPL
         L     15,$ECTVVPL
         BALR  14,15                   CALL CMDVPOOL
*
INITSS   DS    0H                      INIT SUBSYSTEM SERVICE
         TM    $ECTFLG1,$ECTAPF+$ECTEST   APF & ESTAE AVAILABLE ?
         BNO   INITTT                     NO ...
         WXTRN CMDSS
         L     15,=V(CMDSS)
         LTR   15,15
         BZ    INITTT
         MVC   $ECTSSID,=CL4'CMD '
         MVC   $ECTPCMD,=CL8'SSINIT'
         XC    CPPLCBUF,CPPLCBUF
         LA    1,CPPL
         BALR  14,15                   CALL CMDSS
*
INITTT   DS    0H                      INIT TIMER SUBTASK
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BNO   CPYRGHT                 NO ...
         WXTRN CMDTT
         L     1,=V(CMDTT)
         LTR   1,1
         BZ    CPYRGHT
         IDENTIFY EP=CMDTT,ENTRY=(1)
         LA    14,=CL8'IDENT TT'
         LTR   15,15
         BNZ   BADRC
*
         LA    1,CPPL
         XC    $ECTTCQC,$ECTTCQC       CLEAR CLEANUP ECB
         XC    TTECB,TTECB
         ATTACH EP=CMDTT,ECB=TTECB,SZERO=YES,SHSPV=78,ESTAI=TTESTAI
         ST    1,TTTCB                 SAVE A(TCB)
*
CPYRGHT  DS    0H
         L     1,$ECTMTPL
         MVC   MTMSGID,=C'CPYA'
         L     15,$ECTEFF2
         BALR  14,15
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYB'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYC'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYD'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYB'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY1'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY2'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY3'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY4'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY5'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY6'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY7'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY8'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPY9'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYB'
         L     15,$ECTEFF2
         BALR  14,15
         MVC   MTMSGID,=C'CPYA'
         L     15,$ECTEFF2
         BALR  14,15
         L     15,$ECTEFF2
         BALR  14,15
*
TOPSTACK DS    0H
         L     2,$ECTUPT
         L     3,$ECTECT
         XC    ECB,ECB
         XC    STPB,STPB               CLEAR FLAGS
         L     15,$ECTSTCK
         STACK BARRIER=*,              CREATE BARRIER ELEMENT          X
               UPT=(2),                   REQUIRES TSOE V1 REL4        X
               ECT=(3),                                                X
               ECB=ECB,                                                X
               PARM=STPB,                                              X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
         LA    2,INIINSTL
         ST    2,CPPLCBUF
         XC    2(2,2),2(2)
         OI    $ECTFLG1,$ECTVPG        SET FLAG FOR INT. VPUT REQUEST
         B     LINKEXEC
         SPACE 2
INIINSTL DC    H'13'
         DC    H'0'
         DC    CL9'%$$INIT'
         EJECT
*---------------------------------------------------------------------*
ONCEMORE DS    0H
*---------------------------------------------------------------------*
         STIMERM CANCEL,ID=ALL
*
CLRSTACK DS    0H
         L     2,$ECTUPT
         L     3,$ECTECT
         XC    ECB,ECB
         XC    STPB,STPB               CLEAR FLAGS
         L     15,$ECTSTCK
         STACK PARM=STPB,              DELETE CURRENT STACK            X
               UPT=(2),                                                X
               ECT=(3),                                                X
               ECB=ECB,                                                X
               DELETE=ALL,                                             X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
         FREEMAIN R,SP=1               ISSUE SUBPOOL FREEMAIN
REUSE    DS    0H
         MVI   MYFLAG,X'00'            RESET ANY FLAG
         MVI   DLIFLAG,X'00'           RESET ANY FLAG
         NI    $ECTFLG1,FF-($ECTAOI+$ECTIME)   RESET FLAG
         MVI   $ECTCON1,X'00'          RESET FLAG
         MVI   $ECTCON2,X'00'          RESET FLAG
         MVI   $ECTCON3,X'00'          RESET FLAG
*        MVI   $ECTCON4,X'00'          RESET FLAG
         STCK  $ECTTODC
         XC    $ECTTOD,$ECTTOD
         MVC   $ECTEXPD,=X'8000000'
         MVI   $ECTMSG,C' '
         MVC   $ECTMSG+1(L'$ECTMSG),$ECTMSG
*
         L     15,$ECTZVAR
         USING ZSNDSECT,15
         LA    1,8
         LA    2,Z#SEGM
         LA    3,=C'0'
         LA    4,1
         $CALL ASV                     SET Z#SEGM=0
         DROP  15
*
         L     14,$ECTCUPT             CURRENT $UPT
         LTR   14,14
         BZ    GUMSG
         USING $UPT,14
         NI    $UPTFLG1,FF-$UPTUSE     RESET FLAG
         DROP  14
*
GUMSG    DS    0H
         L     4,$ECTIDLI
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(GU,(3),(4)),VL,MF=(E,MFL),ID=1
SYNC     DS    0H
         MVC   $ECTTPSC,TPSC           SAVE STATUS CODE FROM GU
         CLC   TPSC,=C'QC'             TERMINATE EXECUTION ?
         BE    CTLEND                  YES ...
*
         L     7,$ECTZVAR
         USING ZSNDSECT,7
         LA    1,1
         LA    2,Z#TOTAL
         LA    9,$ECT
         $CALL ASD                     INCREMENT COUNTER
*
         CLI   TPSC,C'C'               MSG ORIGINATED FROM AOI EXIT ?
         BE    AOISCAN                 YES ...
         CLC   TPSC,=C'  '
         BNE   PCBERROR
         L     15,$ECTTRMP
         A     15,=F'1'
         ST    15,$ECTTRMP             INCREMENT TERMINAL MSG COUNT
*
         LA    15,Z$$CMD
         USING $SNELEM,15
         L     15,$SNSVEA
         LTR   15,15                   Z$$CMD= ?   DEFAULT=YES
         BZ    GET$UPT                 YES ...
         USING $SVELEM,15
         CLC   OFF,$SVLNG              Z$$CMD=OFF ?
         BE    CMDOFF                  YES ...
         CLC   NO,$SVLNG               Z$$CMD=NO ?
         BE    CMDOFF                  YES ...
         DROP  15
         B     GET$UPT
CMDOFF   DS    0H
         LA    1,1
         LA    2,Z#CMDIGN
         $CALL ASD                     INCREMENT COUNTER
         B     REUSE
         DROP  7
         SPACE 3
GET$UPT  DS    0H                      GET A(PROPER $UPT)
         LA    1,TPUSERID
         LA    2,TPLTERM
         BAL   14,GUPT
         LTR   4,15                    NO PROFILE ?
         BZ    SETPCBIO                YES ...
         USING $UPT,4
*
SETPCB   DS    0H
         LA    2,TPLTERM
         TM    $UPTFLG2,$UPTIO
         BO    SETPCBIO
         TM    $UPTFLG2,$UPTALT
         BO    SETPCBA
         TM    $UPTFLG2,$UPTEXPR
         BO    SETPCBAE
SETPCBIO DS    0H
         OI    DLIFLAG,TP
         PCB   TP
         ST    3,RESPPTR
         B     SETCOPY
SETPCBA  DS    0H
         OI    DLIFLAG,ALT
         PCB   ALT
         ST    3,RESPPTR
         B     SETDEST
SETPCBAE DS    0H
         OI    DLIFLAG,ALTE
         PCB   ALTE
         ST    3,RESPPTR
SETDEST  DS    0H
         L     15,$ECTVDLI
         CALL  (15),(CHNG,(3),(2)),VL,MF=(E,MFL),ID=2
         CLC   ALTSC,=C'  '
         BE    SETCOPY
         PCB   TP
         ST    3,RESPPTR               RESET RESPONSE PCB PTR
         B     PCBERROR
SETCOPY  DS    0H
         LTR   4,4                     $UPT IS AVAILABLE ?
         BZ    UC                      NO ...
         CLI   $UPTCOPY,C' '
         BE    UC
         PCB   ALTC
         LA    2,$UPTCOPY
         DROP  4
         L     15,$ECTVDLI
         CALL  (15),(CHNG,(3),(2)),VL,MF=(E,MFL),ID=3
         CLC   ALTSC,=C'  '
         BNE   PCBERROR
         OI    DLIFLAG,COPY
*
UC       DS    0H
         BAL   14,TRANSMSG             TRANSLATE TO UPPERCASE
*
         EJECT
*---------------------------------------------------------------------*
CMDSCAN  DS    0H
*---------------------------------------------------------------------*
         L     7,$ECTSNTA
         USING $SNTAB,7
         LA    7,$SNELFST
         USING ZSNDSECT,7
         LA    1,1
         LA    2,Z#CMD
         LA    9,$ECT
         $CALL ASD                     INCREMENT COUNTER
         DROP  7
*
         L     14,$ECTIDLI
         USING $INPUT,14
         LH    15,$INLL
         LA    2,$INPUT
         LA    2,0(15,2)
         BCTR  2,0                     POINT TO LAST BYTE IN $INCMD
         SH    15,=H'5'
         BNP   CMDX403
CMDX401  DS    0H
         CLI   0(2),C' '
         BH    CMDX402
         BCTR  2,0
         BCT   15,CMDX401
CMDX402  DS    0H
         AH    15,=H'5'
         STH   15,$INLL
         DROP  14
CMDX403  DS    0H
         L     2,$ECTCBUF              GET A(COMMAND BUFFER)
         USING $CBUF,2
         LR    14,2
         L     15,=A($CBUFLNG)         GET MAX LENGTH OF CBUF
         L     0,$ECTIDLI              POINT TO DLI INPUT
         LR    1,0
         LH    1,0(1)                  GET LL FIELD OF DLI INPUT
         ICM   1,B'1000',=X'40'        PADDING BYTE
         MVCL  14,0
         XC    $CBUFO,$CBUFO           CLEAR OFFSET
*
         CLC   $CBUFDAT(3),=C'CMD'     PRIMARY TRANSACTION CODE ?
         BE    CMDCODE                 YES ...
         CLC   $CBUFDAT(3),=C'CCC'     SECONDARY TRANSACTION CODE ?
         BE    CMDCODE                 YES ...
         B     CMDSTACK                TERMINAL HAS PRESET DEST.
CMDCODE  DS    0H
         MVC   $CBUFDAT(3),=C'CMD'     SET INTERNAL TRANCODE
         DROP  2
*
CMDSTACK DS    0H
         LA    2,CMDINSTL
         ST    2,CPPLCBUF
         XC    2(2,2),2(2)
         OI    $ECTFLG1,$ECTVPG        SET FLAG FOR INT. VPUT REQUEST
         B     SETTIMER
         SPACE 2
CMDINSTL DC    H'13'
         DC    H'0'
         DC    CL9'%$$CMD'
         EJECT
*---------------------------------------------------------------------*
AOISCAN  DS    0H                      PROCESS AOI CLIST
*---------------------------------------------------------------------*
         L     7,$ECTZVAR
         USING ZSNDSECT,7
         LA    9,$ECT
*
         PCB   TP
AOICG    CLC   TPSC,=C'CG'  MSG WAS ORIGINATED FROM AOI USER EXIT
         BNE   AOICE
         LA    2,Z#CG
         B     AOIC
AOICE    CLC   TPSC,=C'CE'  RESCHEDULED AFTER CMD BUT BEFORE SYNC POINT
         BNE   AOICF
         LA    2,Z#CE
         B     AOIC
AOICF    CLC   TPSC,=C'CF'  MSG ON QUEUE BEFORE IMS WAS LAST STARTED
         BNE   AOICI
         LA    2,Z#CF
         B     AOIC
AOICI    CLC   TPSC,=C'CI'  CE + CF
         BNE   AOICJ
         LA    2,Z#CI
         B     AOIC
AOICJ    CLC   TPSC,=C'CJ'  CE + CG
         BNE   AOICK
         LA    2,Z#CJ
         B     AOIC
AOICK    CLC   TPSC,=C'CK'  CF + CG
         BNE   AOICL
         LA    2,Z#CK
         B     AOIC
AOICL    CLC   TPSC,=C'CL'  CE + CF + CG
         BNE   PCBERROR
         LA    2,Z#CL
AOIC     DS    0H
         LA    1,1
         $CALL ASD                     INCREMENT COUNTER
*
         LA    15,Z$$AOI
         USING $SNELEM,15
         L     15,$SNSVEA
         LTR   15,15                   Z$$AOI= ?
         BZ    AOIIGN                  YES ...
         USING $SVELEM,15
         CLC   OFF,$SVLNG              Z$$AOI=OFF ?
         BE    AOIIGN                  YES ...
         CLC   NO,$SVLNG               Z$$AOI=NO ?
         BE    AOIIGN                  YES ...
         DROP  15
*
         L     15,$ECTAOIP
         A     15,=F'1'
         ST    15,$ECTAOIP             INCREMENT AOI PROC. COUNT
         LA    1,1
         LA    2,Z#AOI
         $CALL ASD                     INCREMENT COUNTER
*
         BAL   14,TRANSMSG             TRANSLATE TO UPPERCASE
*
         L     2,$ECTIDLI
         USING $INPUT,2
         XC    $INZZ,$INZZ
         ST    2,CSPLCBUF              SET CBUF FOR IKJSCAN
         DROP  2
         LA    14,NOSYNTAX
         LA    15,CSOA
         STM   14,15,CSPLFLG
         LA    1,CSPL
         L     15,$ECTSCAN
         BALR  14,15                   SCAN INPUT FOR MSGID
         LA    14,=CL8'SCAN 1'
         LTR   15,15
         BNZ   BADRC
*                                                                       00002900
         LA    15,255
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*
         TM    CSOAFLG,CSOAVWP         VALID WITH PARAMETERS ?
         BNO   AOIBAD                  NO ...
*
         LH    1,CSOALNM               L'COMMAND
         L     2,CSOACNM               A(COMMAND)
         LR    14,1                    RELOAD LENGTH FOR EXECUTE
         BCTR  14,0
         EX    14,MVCMSG               INIT $ECTMSG WITH MSGID
*
         LNR   1,1                     SET NEGATIV FOR SPECIAL ENTRY
         $CALL GSN                     GET $SNELEM FOR MSGID
         LTR   15,15                   A($SNELEM) RETURNED ?
         BZ    AOIOFF                  NO ...
*
         USING $SNELEM,15
         L     14,$SNSVEA
         USING $SVELEM,14
         L     2,$ECTCBUF              GET A(COMMAND BUFFER)
         USING $CBUF,2
         LA    0,$SVDATA               POINT TO VALUE OF MSGID VAR.
         LH    1,$SVLNG                GET LENGTH
         LA    15,4(1)
         STH   15,$CBUFL
         ICM   1,B'1000',=X'40'        PADDING BYTE
         LA    14,$CBUFDAT
         L     15,=A($CBUFLNG-4)       GET MAX LENGTH OF CBUF
         MVCL  14,0
         XC    $CBUFO,$CBUFO           CLEAR OFFSET
*
         XC    ECB,ECB
         LA    1,PPL
         L     15,$ECTPARS             INVOKE TSO PARSE PROCESSOR
         BALR  14,15
         L     6,ANS
         USING IKJPARMD,6
         LTR   15,15
         BZ    AOIC000
         CH    15,=H'4'
         BH    BADPARS
         LA    1,1
         LA    2,Z#BADACT
         $CALL ASD                     INCREMENT COUNTER
         LA    1,0
         LA    2,ZACTION
         LA    3,$ECTZACT              GET A(%MSGID)
         LA    4,9
         $CALL ASV
         BAL   5,ZRUNBAD
         BAL   5,ZLOGON
         B     AOIPROC
*
AOIC000  DS    0H
         LA    3,$ECTZACT              GET A(%MSGID)
         LA    4,9
         L     1,CMDSTR
         CLI   0(1),C'*'               CMD(*)  ?
         BE    AOIC010                 YES ...
         LA    1,1
         LA    2,Z#OTHER
         $CALL ASD                     INCREMENT COUNTER
         L     3,CMDSTR                GET A(CMDSTR)
         LH    4,CMDSTR+4
AOIC010  DS    0H
         LA    1,0
         LA    2,ZACTION
         $CALL ASV
*
AOIR000  DS    0H
         CLC   RUNKEY,=H'1'            RUN(ON) ?
         BNE   AOIR010                 NO ...
         BAL   5,ZRUNON
         CLC   LOGKEY,=H'1'            LOG(ON) ?
         BNE   AOINOLOG                NO ...
         SPACE 3
AOION    DS    0H
         BAL   5,ZLOGON
         LA    2,Z#ON                  RUN(ON) LOG(ON)
         B     AOIR004
AOINOLOG DS    0H
         BAL   5,ZLOGOFF
         LA    2,Z#NOLOG               RUN(ON) LOG(OFF)
AOIR004  DS    0H
         LA    1,1
         $CALL ASD                     INCREMENT COUNTER
         B     AOIPROC
AOIR010  DS    0H                      RUN(OFF)
         BAL   5,ZRUNOFF
         CLC   LOGKEY,=H'1'            LOG(ON) ?
         BNE   AOIOFF1                 NO ...
AOILOG   DS    0H
         BAL   5,ZLOGON
         LA    2,Z#LOG                 RUN(OFF) LOG(ON)
         LA    1,1
         $CALL ASD                     INCREMENT COUNTER
         B     AOIPROC
         SPACE 3
AOIOFF   DS    0H
         LA    1,0
         LA    2,ZACTION
         LA    3,=C' '
         LA    4,1
         $CALL ASV
         BAL   5,ZRUNOFF
AOIOFF1  DS    0H
         BAL   5,ZLOGOFF
         LA    2,Z#OFF                 RUN(OFF) LOG(OFF)
         LA    1,1
         $CALL ASD                     INCREMENT COUNTER
         LA    15,Z$$LOG
         USING $SNELEM,15
         L     15,$SNSVEA
         LTR   15,15                   Z$$LOG= ?
         BZ    AOIOFF2                 YES ...
         USING $SVELEM,15
         CLC   OFF,$SVLNG              Z$$LOG=OFF ?
         BE    AOIOFF2                 YES ...
         CLC   NO,$SVLNG               Z$$LOG=NO ?
         BE    AOIOFF2                 YES ...
         DROP  15
         BAL   5,ZLOGON
         LA    1,1
         LA    2,Z#FLOG
         $CALL ASD                     INCREMENT COUNTER
         B     AOIPROC
AOIOFF2  DS    0H
         IKJRLSA ANS
         B     REUSE
         SPACE 3
AOIIGN   DS    0H
         LA    1,1
         LA    2,Z#AOIIGN
         $CALL ASD                     INCREMENT COUNTER
         B     REUSE
         SPACE 3
AOIBAD   DS    0H
         LA    1,1
         LA    2,Z#BAD
         $CALL ASD                     INCREMENT COUNTER
         LA    1,0
         LA    2,ZACTION
         LA    3,=C'%BADMSG'
         LA    4,7
         $CALL ASV
         BAL   5,ZRUNOFF
         BAL   5,ZLOGON
         B     AOIPROC
*
ZRUNON   DS    0H
         LA    2,ZRUN
         B     ZSETON
ZRUNOFF  DS    0H
         LA    2,ZRUN
         B     ZSETOFF
ZRUNBAD  DS    0H
         LA    2,ZRUN
         LA    3,=C'BAD'
         B     ZRLSET
ZLOGON   DS    0H
         LA    2,ZLOG
         B     ZSETON
ZLOGOFF  DS    0H
         LA    2,ZLOG
ZSETOFF  DS    0H
         LA    3,=C'OFF'
         LA    4,3
         B     ZRLSET
ZSETON   DS    0H
         LA    3,=C'ON'
         LA    4,3
ZRLSET   DS    0H
         LA    1,0
         $CALL ASV
         BR    5
*
BADPARS  DS    0H
         ST    15,GFRCODE
         XC    ECB,ECB
         LA    15,ECB
         ST    15,GFECBP
         LINK  EP=IKJEFF19,PARAM=GNRLFAIL
         B     ONCEMORE
*
         DROP  7
*
AOIPROC  DS    0H
         IKJRLSA ANS
         OI    $ECTFLG1,$ECTAOI
         L     6,$ECTCBUF              GET A(COMMAND BUFFER)
         USING $CBUF,6
         MVC   $CBUFL,=H'4'            PRESET LENGTH
         XC    $CBUFO,$CBUFO           CLEAR OFFSET FOR
ADJUST   DS    0H
         L     6,$ECTCBUF              A($CBUF)
         LA    2,$CBUF
         LH    3,=AL2($CBUFLNG)        MAX LENGTH OF CBUF
         SH    3,$CBUFL                 - CURRENT LENGTH
         AH    2,$CBUFL                POINT TO CURRENT END OF BUFFER
         L     4,$ECTIDLI              GET DLI INPUT
         USING $INPUT,4
         LH    5,$INLL
         SH    5,=H'4'
         LA    4,$INCMD                POINT TO DATA
         LR    0,5                     GET LENGTH OF INPUT
         AH    0,$CBUFL
         STH   0,$CBUFL                SET LENGTH OF INPUT
         DROP  4,6
         MVCL  2,4                     MOVE $INPUT TO $CBUF
         BL    AOIOVFLW                CBUF IS TO SMALL FOR INPUT
GNMSG    DS    0H
         L     4,$ECTIDLI
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(GN,(3),(4)),VL,MF=(E,MFL),ID=4
         CLC   TPSC,=C'QD'
         BE    AOISTACK
         CLC   TPSC,=C'  '
         BNE   PCBERROR
         BAL   14,TRANSMSG
         B     ADJUST
AOIOVFLW DS    0H
         L     15,$ECTCBUF
         USING $CBUF,15
         MVC   $CBUFL,=AL2($CBUFLNG)
         LA    15,$CBUFDAT
         DROP  15
         ST    15,MTINSRT1
         MVI   MTLEN1,X'08'
         MVC   MTMSGID,=C'002I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
AOISTACK DS    0H
         OI    DLIFLAG,TP
         PCB   TP
         ST    3,RESPPTR
*
         L     4,$ECTIUPT              GET PROFILE OF ITSCLIST
         ST    4,$ECTCUPT              SAVE A(PROFILE) AS CURRENT PROF
*
         LA    15,AOIINSTL
         ST    15,CPPLCBUF
         XC    2(2,15),2(15)
         OI    $ECTFLG1,$ECTVPG        SET FLAG FOR INT. VPUT REQUEST
         B     SETTIMER
         SPACE 2
AOIINSTL DC    H'13'
         DC    H'0'
         DC    CL9'%$$AOI'
         SPACE 2
         DS    0H
MVCMSG   MVC   $ECTMSG(0),0(2)
         EJECT
*---------------------------------------------------------------------*
SETTIMER DS    0H
*---------------------------------------------------------------------*
         MVC   MICS,$ECTMICS           RESET TIMER INTERVAL
         STIMERM SET,                                                  X
               ID=$ECTTMID,                                            X
               MICVL=MICS,                                             X
               WAIT=NO,                                                X
               EXIT=TIMEOUT
         SPACE 5
*---------------------------------------------------------------------*
LINKEXEC DS    0H
*---------------------------------------------------------------------*
         MVC   ECTPCMD,=CL8'EXEC'
         MVC   ECTSCMD,=CL8' '
         OI    ECTSWS,ECTNOPD
         MVC   $ECTSCMD,$ECTPCMD
         MVC   $ECTPCMD,ECTPCMD
*
         NI    $ECTCON1,FF-($ECTFID+$ECTNFID)   RESET FLAGS
*
         XC    ECB,ECB
         LA    1,CPPL
         ATTACH EP=EXEC,ECB=ECB,SZERO=NO,SHSPV=78,ESTAI=ESTAI
         ST    1,TCBCP
         WAIT  ECB=ECB
*
         L     1,TCBCP                 A(SUBTASK TCB)
         LTR   1,1                     SUBTASK ALIVE ?
         BZ    EXECRC                  NO ... REMOVED DURING TIMEOUT
         XR    3,3
         CS    1,3,TCBCP               TCB TO DETACH ?
         BNE   EXECRC                  NO ...
         ST    1,TCBA
         DETACH TCBA                   REMOVE SUBTASK
EXECRC   DS    0H
         L     15,ECB
         SLL   15,4
         SRL   15,4                    RESET POST BIT
         STCM  15,B'0111',ECTRTCD      SET RETURN CODE
         NI    ECTSWS,FF-ECTNOPD
         TM    $ECTFLG1,$ECTVPG        EXEC ACTIVE FOR MASTER CLIST ?
         BO    EXECVPG                 YES ...
         LTR   15,15                   EXEC SUCSESSFUL ?
         BE    EXECRC0                 YES ...
*
         TM    MYFLAG,EXECP            IMLICIT EXEC OF CP ?
         BNO   EXECRC0                 NO ...
         NI    MYFLAG,FF-EXECP
*
         LA    2,$ECTSCMD
         ST    2,MTINSRT1
         MVI   MTLEN1,X'08'
         MVC   MTMSGID,=C'006I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
*
EXECRC0  DS    0H
         MVC   $ECTPCMD,=CL8'VCOPY'
         XC    CPPLCBUF,CPPLCBUF
         LA    1,CPPL
         L     15,$ECTVVPL
         BALR  14,15                   CALL CMDVPOOL
*
         TM    $ECTFLG4,$ECT4VER
         BO    GETLINE
         L     0,$ECTEXPD              DAYS TO GO
         CH    0,=H'30'                MORE THAN 30 DAYS ?
         BH    GETLINE                 YES ...
         TM    $ECTFLG4,$ECT4PRE       PRENATAL ?
         BO    PREN
         TM    $ECTFLG4,$ECT4EXP       EXPIRED ?
         BO    EXPD
*
         TM    $ECTFLG4,$ECT4MSG       MESSAGE ALREADY ISSUED ?
         BO    GETLINE                 YES ...
         OI    $ECTFLG4,$ECT4MSG       SET FLAG
         L     0,$ECTEXPD              DAYS TO GO
         LTR   0,0                     CURRENT IS LAST DAY ?
         BZ    EXPDL                   YES ...
*
         LA    14,$ECTEXPD
         ST    14,MTINSRT1
         MVI   MTLEN1,X'84'
         MVC   MTMSGID,=C'EXPM'        MORE DAYS TO GO
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     GETLINE
*
EXPDL    DS    0H
         MVC   MTMSGID,=C'EXPL'        NO MORE DAYS TO GO
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     GETLINE
*
PREN     DS    0H
         OI    MYFLAG,STOPPING
         MVC   MTMSGID,=C'PREN'        PRENATAL PERIOD
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     GETLINE
*
EXPD     DS    0H
         OI    MYFLAG,STOPPING
         MVC   MTMSGID,=C'EXPD'        EXPIRED
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     GETLINE
*
EXECVPG  DS    0H
         LTR   15,15
         BZ    EXECRC0
         LA    14,ECB
         ST    14,MTINSRT1
         MVI   MTLEN1,X'84'            SET MAX LENGTH
         MVC   MTMSGID,=C'009I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     EXECRC0
         EJECT
*---------------------------------------------------------------------*
GETLINE  DS    0H
*---------------------------------------------------------------------*
*        L     1,GTPBIBUF              A(CBUF RETURNED FROM GETLINE)
*        LTR   1,1                     COMMAND BUFFER AVAILABLE ?
*        BZ    GETLEOD                 NO ...
*        LH    0,0(1)                  GET L'CBUF
*        ICM   0,B'1000',=X'01'        INSERT SUBPOOL ID
*        FREEMAIN R,LV=(0),A=(1)       FREE COMMAND BUFFER
         SPACE 3
         XC    GTPBIBUF,GTPBIBUF       CLEAR ADDRESS OF FREED BUFFER
GETLEOD  DS    0H
*
         OI    MYFLAG,GETLACT          SET GETLINE ACTIVE
         XC    ECB,ECB
         L     3,$ECTUPT
         L     4,$ECTECT
         L     15,$ECTGETL
         GETLINE INPUT=(ISTACK,LOGICAL),                               X
               TERMGET=(EDIT,WAIT),                                    X
               PARM=GTPB,                                              X
               UPT=(3),                                                X
               ECT=(4),                                                X
               ECB=ECB,                                                X
               SUBSTACK=YES,                                           X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
*
         NI    MYFLAG,FF-GETLACT       SET GETLINE INACTIVE
         LA    14,=CL8'GETLINE'
         CH    15,=H'4'                LINE FROM INSTORAGE LIST ?
         BE    SCAN                    YES ...
         XC    GTPBIBUF,GTPBIBUF       CLEAR ADDRESS OF BUFFER
         CH    15,=H'8'                ATTENTION INTERRUPT OCCURED ?
         BE    DELPROC                 YES ...
         CH    15,=H'16'               END OF INSTORAGE LIST ?
         BE    GETLEOD                 YES ...
         CH    15,=H'40'               BARRIER ON TOP OF STACK ?
         BE    FINISHED                YES ...
         B     BADRC
         SPACE 5
DELPROC  DS    0H
         TM    MYFLAG,ATTEXEC          ANY ATTACH OF NESTED EXEC ?
         BNO   DELMSG                  NO ...
*
         NI    MYFLAG,FF-ATTEXEC       RESET FLAG
         L     2,$ECTUPT
         L     3,$ECTECT
         L     15,$ECTSTCK
         XC    ECB,ECB
         STACK PARM=STPB,              DELETE CURRENT PROC STACK       X
               UPT=(2),                                                X
               ECT=(3),                                                X
               ECB=ECB,                                                X
               DELETE=PROC,                                            X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
DELMSG   DS    0H
         MVC   MTMSGID,=C'008I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
*
         B     GETLINE
         SPACE
SCAN     DS    0H
         L     1,GTPBIBUF
         SPACE
RESCAN   DS    0H
         ST    1,CPPLCBUF              SET CBUF FOR CP
         ST    1,CSPLCBUF              SET CBUF FOR IKJSCAN
         LA    14,SYNTAX
         LA    15,CSOA
         STM   14,15,CSPLFLG
         LA    1,CSPL
         L     15,$ECTSCAN
         BALR  14,15
         LA    14,=CL8'SCAN 2'
         LTR   15,15
         BNZ   BADRC
*
         TM    CSOAFLG,CSOANOC         NO COMMAND ?
         BO    NOCMD
         TM    CSOAFLG,CSOABAD         BAD COMMAND ?
         BO    ANYCMD
         TM    CSOAFLG,CSOAEXEC        IMPLICIT EXEC CMD ?
         BO    NESTIMEX
         TM    CSOAFLG,CSOAVNP         VALID NO PARAMETERS ?
         BO    NESTINT
         TM    CSOAFLG,CSOAVWP         VALID WITH PARAMETERS ?
         BO    NESTINT
*
         B     GETLINE
         SPACE 3
NOCMD    DS    0H
         MVC   MTMSGID,=C'001I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     SETRC12
         SPACE 3
ANYCMD   DS    0H
         LA    15,NOSYNTAX
         ST    15,CSPLFLG
         LA    15,CSOA
         ST    15,CSPLOA
         LA    1,CSPL
         L     15,$ECTSCAN
         BALR  14,15
         LA    14,=CL8'SCAN 3'
         LTR   15,15
         BNZ   BADRC
*
         TM    CSOAFLG,CSOAVWP         VALID WITH PARMS ?
         BO    SCANCTL                 YES ...
         TM    CSOAFLG,CSOAVNP         VALID WITHOUT PARMS ?
         BO    SCANCTL                 YES ...
         TM    CSOAFLG,CSOABAD         INVALID COMAND SYNTAX ?
         BO    SCANIMS                 YES ...
         B     BADCMD
*
SCANCTL  DS    0H
         L     15,CSOACNM              GET A(COMMAND NAME)
         CLI   0(15),C'*'              INTERNAL COMMAND ?
         BE    CTLCMD                  YES ...
         B     BADCMD
*
SCANIMS  DS    0H
         L     2,CSPLCBUF              A(SCANED CBUF)
         LH    14,0(2)                 LENGTH OF COMMAND BUFFER
         SH    14,=H'4'
         LTR   14,14                   CBUFL=0 ?
         BZ    BADCMD                  YES ...
         LA    15,4(2)                 A(COMMAND BUFFER)
SLASHL   CLI   0(15),C' '
         BE    SLASHB
         LCR   14,14                   COMPUTE OFFSET TO FIRST PARM
         AH    14,0(2)
         SH    14,=H'4'
         STH   14,2(2)
         CLI   0(15),C'/'              IMS COMMAND ?
         BE    IMSCMD                  YES ...
         B     BADCMD
SLASHB   LA    15,1(15)                VERIFY NEXT BYTE
         BCT   14,SLASHL
         B     SETRC12
*
BADCMD   DS    0H
         MVC   MTMSGID,=C'003I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     SETRC12
         SPACE 3
IGNORE   DS    0H
         MVC   MTMSGID,=C'010I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     SETRC12
         SPACE 3
NESTIMEX DS    0H
         NI    $ECTFLG1,FF-$ECTVPG     RESET FLAG
         L     15,CSPLCBUF
         XC    2(2,15),2(15)           CLEAR OFFSET FOR IMPLICIT EXEC
         MVC   $ECTPCMD,=CL8'%'
         MVC   ECTPCMD,$ECTPCMD
         L     3,$ECTCUPT
         LA    4,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),(CPPL,TSO,(3),(4)),VL
         LTR   15,15
         BNZ   SETRC12
         MVC   $ECTPCMD,=CL8'EXEC'
         MVC   ECTPCMD,$ECTPCMD
         MVC   ECTSCMD,=CL8' '
         OI    MYFLAG,ATTEXEC
         B     LINKEXEC
         SPACE 3
NESTEXEC DS    0H
         NI    $ECTFLG1,FF-$ECTVPG     RESET FLAG
         L     3,$ECTCUPT
         LA    4,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),(CPPL,TSO,(3),(4)),VL
         LTR   15,15
         BNZ   SETRC12
         OI    MYFLAG,ATTEXEC
         B     LINKEXEC
         SPACE 3
NESTINT  DS    0H
         LH    1,CSOALNM               L'COMMAND
         L     15,CSOACNM              A(COMMAND)
         BCTR  1,0
         MVC   $ECTPCMD,=CL8' '
         EX    1,MVCEP
         MVC   ECTPCMD,$ECTPCMD
         MVC   ECTSCMD,=CL8' '
*
**       CLC   $ECTPCMD,=CL8'DISPLAY'
**       BE    DISPLAY
*
         CLC   $ECTPCMD,=CL8'CMD'
         BE    MYCMD
*
         CLC   $ECTPCMD,=CL8'MVS'
         BE    MVSCMD
*
         CLC   $ECTPCMD,=CL8'EXEC'
         BE    NESTEXEC
*
         CLC   $ECTPCMD,=CL8'EX'
         BE    NESTEXEC
*
         B     LINKCP
*
MVCEP    MVC   $ECTPCMD(0),0(15)
         SPACE 3
MYCMD    DS    0H
         L     1,CSOACNM               A(COMMAND)
         MVC   0(3,1),=C'   '          REMOVE CMD FROM BUFFER
         L     1,CSPLCBUF
         B     RESCAN
         SPACE 3
MVSCMD   DS    0H
         LA    1,CPPL
         WXTRN CMDMVS
         L     15,=V(CMDMVS)
         LTR   15,15
         BZ    BADCMD
         BALR  14,15
         MVI   ECTRCDF,X'00'
         STCM  15,B'0111',ECTRTCD
         B     GETLINE
         SPACE 3
IMSCMD   DS    0H
         LA    1,CPPL
         L     15,=V(CMDIMS)
         BALR  14,15
         MVI   ECTRCDF,X'00'
         STCM  15,B'0111',ECTRTCD
         B     GETLINE
         SPACE 3
CTLCMD   DS    0H
         MVC   $ECTPCMD,=CL8' '
         L     15,CSOACNM              GET A(COMMAND)
         LA    15,1(15)                JUMP OVER ASTERISK
         LH    14,CSOALNM
         SH    14,=H'2'
         LTR   14,14                   BAD LENGTH ?
         BNP   CTLBAD                  YES ...
         EX    14,MVCEP
         MVC   ECTPCMD,$ECTPCMD
         MVC   ECTSCMD,=CL8' '
*
         CLC   $ECTPCMD,=CL8'DISPLAY'
         BE    DISPLAY
*
         CLC   $ECTPCMD,=CL8'END'
         BNE   CTLEXT
         PCB   TP
         L     3,$ECTCUPT
         LA    4,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),(CPPL,CTL,(3),(4)),VL
         LTR   15,15                   AUTHORIZED USER ?
         BNZ   SETRC12                 NO ...
CTLEND   DS    0H
         TM    MYFLAG,STOPPING+STOPPED
         BNZ   IGNORE
         OI    MYFLAG,STOPPING
         CLC   $ECTTPSC,=C'QC'
         BE    FINISHED
         MVC   MTMSGID,=C'004I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         MVI   ECTRCDF,X'00'
         XC    ECTRTCD,ECTRTCD         SET RETURN CODE
         B     GETLINE
         SPACE 3
CTLEXT   DS    0H
         L     15,=V(CTL)
         LTR   15,15
         BZ    CTLBAD
         L     3,0(15)                 A(EXTERNAL CONTROL CMD TABLE)
         USING $CTL,3
CTLCOMP  DS    0H
         CLC   $ECTPCMD,$CTLNAME
         BE    CTLSHUT
         TM    $CTLFLG1,$CTL1VL        LAST ENTRY IN TABLE ?
         BO    CTLBAD                  YES ...
         LA    3,$CTLELNG(3)
         B     CTLCOMP
CTLSHUT  DS    0H
         TM    MYFLAG,STOPPING+STOPPED CMD IN SHUTDOWN PROCESSING ?
         BZ    CTLVCA                  NO ...
         TM    $CTLFLG1,$CTL1IGN
         BO    IGNORE
CTLVCA   DS    0H
         TM    $CTLFLG1,$CTL1VCA       VERIFY CMD AUTHORIZATION ?
         BNO   CTLCALL                 NO ...
         L     4,$ECTCUPT
         LA    5,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),(CPPL,CTL,(4),(5)),VL
         LTR   15,15                   AUTHORIZED USER ?
         BNZ   SETRC12                 NO ...
CTLCALL  DS    0H
         L     15,$CTLEPA              LOAD ENTRY POINT ADDRESS
         LTR   15,15                   EXTERNAL REFERENCE RESOLVED
         BZ    CTLBAD                  NO ...
         L     15,$CTLEPA              LOAD ENTRY POINT ADDRESS
         LA    1,CPPL
         BALR  14,15                   CALL *CTL CP
         MVI   ECTRCDF,X'00'
         STCM  15,B'0111',ECTRTCD
         B     GETLINE
         DROP  3
         SPACE 3
CTLBAD   DS    0H
         LA    14,$ECTPCMD
         ST    14,MTINSRT1
         MVI   MTLEN1,X'08'            SET MAX LENGTH
         MVC   MTMSGID,=C'005I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15
         B     SETRC12
         SPACE 3
DISPLAY  DS    0H                      DISPLAY BUFFER ON TERMINAL
         TM    MYFLAG,STOPPED
         BO    GETLINE
         L     2,CSPLCBUF
         LA    2,0(2)
         L     15,CSOACNM              A(COMMAND NAME)
         LA    15,0(15)
         AH    15,CSOALNM              ADD L'COMMAND NAME
         SH    15,=H'3'                SPACE FOR LL,ZZ
         LR    4,15                    SAVE NEW START OF IOAREA
         SR    15,2
         LH    14,0(2)                 L'COMMAND BUFFER
         SR    14,15
         STH   14,0(4)                 SET LL
         XC    2(2,4),2(4)             CLEAR ZZ
         CH    14,=H'4'                LL GREATER THAN 4 ?
         BH    DISPLGT4                YES ...
         BCTR  4,0
         MVC   0(5,4),=X'0005000040'   ISSUE NULL LINE
DISPLGT4 DS    0H
         LA    2,4(4)                  START OF DATA
         LH    3,0(4)                  GET LENGTH
         SH    3,=H'4'
         ST    3,F3FL
         CALL  FILL3F,((2),F3FL),VL
         PCB   TP
         TM    DLIFLAG,MODNAME
         BNO   DISPMOD
         ICM   4,B'1000',=X'80'        SET VL ON 3RD PARM
         B     DISPISRT
DISPMOD  DS    0H                      DO ISRT WITH MODNAME
         OI    DLIFLAG,MODNAME         ONLY THE FIRST TIME
         CLI   TPMODN,C' '             UNFORMATED INPUT ?
         BE    DISPMODP                YES ...
         LA    5,TPMODN
         B     DISPISRT
DISPMODP DS    0H                      GET MODNAME FROM PROFILE
         L     5,$ECTCUPT              A(CURRENT PROFILE)
         LTR   5,5                     NO CURRENT PROFILE ?
         BZ    DISPMODD                YES ...
         USING $UPT,5
         LA    5,$UPTMOD
         DROP  5
         B     DISPISRT
DISPMODD DS    0H                      USE DEFAULT IMS MODNAME
         LA    5,DFSMO2
DISPISRT DS    0H
         PCB   RESP
         TM    $ECTFLG1,$ECTAOI        PROCESSING MSG FROM AOI ?
         BO    DISPNMTO                YES ...
         L     15,$ECT$DA
         USING $DA,15
         CLC   ALTLTERM,$DAPMTRM       OUTPUT TO MASTER TERMINAL ?
         BNE   DISPNMTO                NO ...
         DROP  15
         LA    5,DFSDSPO1
DISPNMTO DS    0H
         TM    MYFLAG,QH               RESP DEST UNAVAILABLE ?
         BO    DISPCOPY                YES ...
         L     15,$ECTVDLI
         CALL  (15),(ISRT,(3),(4),(5)),VL,MF=(E,MFL),ID=5
         CLC   ALTSC,=C'  '
         BNE   DISPBSC
         L     15,$ECTZVAR
         USING ZSNDSECT,15
         LA    1,1
         LA    2,Z#SEGM
         LA    9,$ECT
         $CALL ASD                     SET Z#SEGM=Z#SEGM+1
         DROP  15
         B     DISPCOPY
DISPBSC  DS    0H
         CLC   ALTSC,=C'QH'            RESPONSE DESTINATION AVAILABLE ?
         BNE   PCBERROR
         OI    MYFLAG,QH               SET FLAG
DISPCOPY DS    0H
         TM    DLIFLAG,COPY
         BNO   DISPLAYD
         PCB   ALTC
         L     15,$ECTVDLI
         CALL  (15),(ISRT,(3),(4),DFSMO2),VL,MF=(E,MFL),ID=6
         CLC   ALTSC,=C'  '
         BNE   PCBERROR
DISPLAYD DS    0H
         MVI   ECTRCDF,X'00'
         XC    ECTRTCD,ECTRTCD
         B     GETLINE
         EJECT
LINKCP   DS    0H
**       L     3,$ECTCUPT
***      LA    4,ECTPCMD
***      L     15,$ECTVCS
****     CALL  (15),(CPPL,TSO,(3),(4)),VL
***      LTR   15,15
**       BNZ   GETLINE
*
SRCHPLPA DS    0H                      SEARCH PAGEABLE LINK PACK AREA
         LM    0,1,ECTPCMD
         L     3,16                    GET A(CVT)
         USING CVT,3
         L     15,CVTLPDSR             GET A(IEAVVMSR)
         DROP  3
         STM   2,12,28(13)             SAVE REGS
         BALR  14,15
         SR    15,15                   BR 14 ...... IF FOUND
         NOPR  0                       BR 4(14) ... IF NOT FOUND
         LM    2,12,28(13)             RESTORE REGS
         LTR   15,15
         BZ    FOUND
SRCHALPA DS    0H                      SEARCH ACTIVE LINK PACK AREA
*        SR    1,1
**       IDENTIFY EPLOC=ECTPCMD,ENTRY=(1)
***      CH    15,=H'8'                ENTRY FOUND
****     BE    FOUND
*****    CH    15,=H'12'               ENTRY NOT FOUND
*****    BE    SRCHLINK
****     CH    15,=H'20'               PRIOR FOUND
***      BE    FOUND
**       LA    14,=C'IDENT CP'
*        B     BADRC
SRCHLINK DS    0H                      SEARCH JOBLIB, STEPLIB, LINKLIB
         MVC   BLDLNAME,ECTPCMD
         BLDL  0,BLDLIST
         CH    15,=H'0'                MEMBER FOUND ?
         BE    FOUND
         CH    15,=H'4'                MEMBER NOT FOUND ?
         BE    NOTFOUND
         LA    14,=C'BLDL  CP'
         B     BADRC
*
FOUND    DS    0H
         L     3,$ECTCUPT
         LA    4,ECTPCMD
         L     15,$ECTVCS
         CALL  (15),(CPPL,TSO,(3),(4)),VL
         LTR   15,15
         BNZ   GETLINE
*
         XC    ECB,ECB
         TM    $ECTFLG1,$ECTAPF        APF ROUTINES AVAILABLE ?
         BO    ATTCHAPF                YES ...
         SPACE 3
         LA    1,CPPL
         LA    2,ECTPCMD
         ATTACH EPLOC=(2),ECB=ECB,SZERO=NO,SHSPV=78,ESTAI=ESTAI
         ST    1,TCBCP
         WAIT  ECB=ECB
         B     CPPOST
         SPACE 3
ATTCHAPF DS    0H
         $APF  ON,LOCK=APFLOCK
         MODESET MODE=SUP              NEED SUPERVISOR STATE
         $APF  OFF                     BUT WITHOUT APF
         LA    1,CPPL
         LA    2,ECTPCMD
         ATTACH EPLOC=(2),ECB=ECB,SZERO=NO,SHSPV=78,ESTAI=ESTAI,       X
               RSAPF=YES
         ST    1,TCBCP
         WAIT  ECB=ECB
         MODESET MODE=PROB
         $UNLOCK $ECTAPFL,APFLOCK      RELEASE APF-LOCK
CPPOST   DS    0H
         L     15,ECB
         STCM  15,B'0111',ECTRTCD      SET RETURN CODE
         L     1,TCBCP                 A(SUBTASK TCB)
         LTR   1,1                     SUBTASK ALIVE ?
         BZ    GETLINE                 NO ... REMOVED DURING TIMEOUT
         XR    3,3
         CS    1,3,TCBCP
         BNE   GETLINE
         ST    1,TCBA
         DETACH TCBA                   REMOVE SUBTASK
         B     GETLINE
         SPACE 3
NOTFOUND DS    0H
         L     3,$ECTCUPT
         LA    4,=CL8'%'
         L     15,$ECTVCS
         CALL  (15),(CPPL,TSO,(3),(4)),VL
         LTR   15,15
         BNZ   GETLINE
*
         L     14,CPPLCBUF
         USING $CBUF,14
         XC    $CBUFO,$CBUFO           CLEAR OFFSET
         NI    $ECTFLG1,FF-$ECTVPG     RESET FLAG
         OI    MYFLAG,ATTEXEC+EXECP
         B     LINKEXEC
         DROP  14
*
SETRC12  DS    0H
         MVI   ECTRCDF,X'00'
         LA    15,12
         STCM  15,B'0111',ECTRTCD
         B     GETLINE
         EJECT
*---------------------------------------------------------------------*
FINISHED DS    0H
*---------------------------------------------------------------------*
         TM    MYFLAG,STOPPING+STOPPED    TERMINATING ?
         BZ    ONCEMORE                   NO ...
         BO    RC00                       YES ...
ENDSTACK DS    0H
         OI    MYFLAG,STOPPED
         CLC   $ECTTPSC,=C'QC'
         BE    NOPURG
         PCB   RESP
         LTR   3,3
         BZ    NOPURG
         L     15,$ECTVDLI
         CALL  (15),(PURG,(3)),VL,MF=(E,MFL),ID=99
         CLC   ALTSC,=C'  '
         BNE   PCBERROR
NOPURG   DS    0H
         STIMERM CANCEL,ID=ALL
         LA    15,ENDINSTL
         ST    15,CPPLCBUF
         OI    $ECTFLG1,$ECTVPG        SET FLAG FOR INT. VPUT REQUEST
         MVC   $ECTCUPT,$ECTIUPT       GET PROFILE OF CMD
         B     LINKEXEC
         SPACE 2
ENDINSTL DC    H'13'
         DC    H'0'
         DC    CL9'%$$END'
         EJECT
*---------------------------------------------------------------------*
*        EXCEPTIONAL CONDITIONS
*---------------------------------------------------------------------*
         SPACE 3
BADPCB   DS    0H
         WTO   'CMD031E  INVALID PCB LIST, EXECUTION TERMINATED,'      X
               ROUTCDE=11
         B     RC12
BADIX    WTO   'CMD032E  BAD RETURN CODE FROM CMDIX, EXECUTION TERMINATX
               ED',ROUTCDE=11
         B     RC12
BADIXENV WTO   'CMD033E  CMDIX INITIALIZATION ERROR, EXECUTION TERMINATX
               ED',ROUTCDE=11
         B     RC12
BADAPF   WTO   'CMD034E  INVALID APF ROUTINES, EXECUTION TERMINATED',  X
               ROUTCDE=11
         B     RC12
BADENV   WTO   'CMD035E  TSO ENVIRONMENT REQUIRED, EXECUTION TERMINATEDX
               ',ROUTCDE=11
         B     RC12
BADTSO   WTO   'CMD036E  TSO/E VERSION 1 RELEASE 4 IS A PREREQUISITE FOX
               R CMD',ROUTCDE=11
         B     RC12
BADOPEN  WTO   'CMD037E  OPEN FAILED FOR FILE SYSPROC, EXECUTION TERMINX
               ATED',ROUTCDE=11
         B     RC12
BAD$$I   WTO   'CMD038E  MEMBER $$INIT NOT FOUND IN SYSPROC, EXECUTION X
               TERMINATED',ROUTCDE=11
         B     RC12
BAD$$C   WTO   'CMD038E  MEMBER $$CMD NOT FOUND IN SYSPROC, EXECUTION TX
               ERMINATED',ROUTCDE=11
         B     RC12
BAD$$A   WTO   'CMD038E  MEMBER $$AOI NOT FOUND IN SYSPROC, EXECUTION TX
               ERMINATED',ROUTCDE=11
         B     RC12
BADIDENT WTO   'CMD039E  IDENTIFY OF CMDGCPPL FAILED, EXECUTION TERMINAX
               TED',ROUTCDE=11
         B     RC12
BADGCPPL WTO   'CMD040E  CMDGCPPL FAILED, EXECUTION TERMINATED',       X
               ROUTCDE=11
         B     RC12
         SPACE 3
*
BADTEXT  DC    CL53'CMD000E  COMMAND TERMINATED  ........ R15=X''......X
               ..'''
*
BADRC    DS    0H
         L     4,$ECTODLI
         USING $OUTPUT,4
         MVC   $OUTLL,=H'57'
         MVC   $OUTMSG(53),BADTEXT
         MVC   $OUTMSG+29(8),0(14)
         $HEX  $OUTMSG+44(8),(15)
*
ISRTMSG  DS    0H
         XC    $OUTZZ,$OUTZZ
         PCB   RESP
         L     15,$ECTVDLI
         CALL  (15),(ISRT,(3),(4)),VL,MF=(E,MFL),ID=7
         CLC   ALTSC,=C'  '
         BNE   PCBERROR
         B     RC12
         DROP  4
*
PCBERROR DS    0H
         LA    4,2(14)                 GET A(CALL ID)
         PCB   RESP
         LTR   3,3
         BNZ   SETRESP1
         PCB   TP
SETRESP1 DS    0H
*        LINK  EP=ITS1AER,PARAM=(TRXNAME,(4),$ECT1OPT,MFL),VL=1,       X
               ERRET=....
         L     15,$ECTVAER
         CALL  (15),(TRXNAME,(4),$ECT1OPT,MFL),VL
         L     2,$ECTUPT
         L     3,$ECTECT
         L     15,$ECTSTCK
         XC    ECB,ECB
         STACK PARM=STPB,              DELETE CURRENT PROC STACK       X
               UPT=(2),                                                X
               ECT=(3),                                                X
               ECB=ECB,                                                X
               DELETE=PROC,                                            X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
         B     FINISHED
*
RC12     LA    3,12
         B     CLEANUP
RC00     LA    3,0
*
CLEANUP  DS    0H
         LTR   8,8                     ECT AVAILABLE ?
         BZ    BPAMCLS                 NO ...
*
TERMTT   DS    0H                      TERMINATE CMDTT
         L     15,=V(CMDTT)
         LTR   15,15                   CMDTT AVAILABLE ?
         BZ    TERMSS                  NO ...
         L     4,TTTCB                 A(CMDTT TCB)
         LTR   4,4                     SUBTASK ALIVE ?
         BZ    TERMSS                  NO ...
         XR    3,3
         CS    4,3,TTTCB
         BNE   TERMSS
         POST  $ECTTCQC                POST CLEANUP PROCESSING
         WAIT  ECB=TTECB               AND WAIT FOR TERMINATION
         ST    4,TCBA
         DETACH TCBA                   REMOVE SUBTASK
*
TERMSS   DS    0H                      TERMINATE SUBSYSTEM SERVICE
         TM    $ECTFLG1,$ECTAPF+$ECTEST
         BNO   DELESTAE
         L     15,=V(CMDSS)
         LTR   15,15
         BZ    DELESTAE
         MVC   $ECTPCMD,=CL8'SSTERM'
         XC    CPPLCBUF,CPPLCBUF
         LA    1,CPPL
         BALR  14,15                   CALL CMDSS
*
DELESTAE DS    0H                      REMOVE ESTAE PROTECTION
         TM    $ECTFLG1,$ECTEST
         BNO   DELSTACK
         ESTAE 0
         OI    $ECTFLG1,255-$ECTEST
*
DELSTACK DS    0H
         L     2,$ECTUPT
         L     3,$ECTECT
         L     15,$ECTSTCK
         XC    ECB,ECB
         XC    STPBALSD,STPBALSD
         STACK PARM=STPB,              DELETE BARRIER ELEMENT          X
               UPT=(2),                                                X
               ECT=(3),                                                X
               ECB=ECB,                                                X
               DELETE=BARRIER,                                         X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
*
BPAMCLS  DS    0H
         L     15,$ECTVBP
         CALL  (15),(CLOSE),VL
*
RETURN   DS    0H
         LR    15,3
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         EJECT
*---------------------------------------------------------------------*
*        BAL   ROUTINES
*---------------------------------------------------------------------*
         SPACE 5
TESTAUTH DS    0H
         ST    14,TA14                 SAVE RETURN ADDRESS
         L     15,$ECTAPF1             GET A(APF ON RTN)
         LTR   15,15                   IS ZERO ?
         BZ    TARC04                  YES ...
         BALR  14,15                   BRANCH TO APF ON ROUTINE
         TESTAUTH FCTN=1      TEST JOBSTEP FOR APF AUTHORIZATION
         LTR   15,15                   IS APF ON ?
         BNZ   TARC04                  NO ...
         L     15,$ECTAPF0             GET A(APF OFF RTN)
         LTR   15,15                   IS ZERO ?
         BZ    TARC04                  YES ...
         BALR  14,15                   BRANCH TO APF OFF ROUTINE
         TESTAUTH FCTN=1      TEST JOBSTEP FOR APF AUTHORIZATION
         LTR   15,15                   IS APF OFF ?
         BZ    TARC04                  NO ...
TARC00   DS    0H
         OI    $ECTFLG1,$ECTAPF        SET FLAG
         LA    15,0                    SET RETURN CODE
         B     TARET
TARC04   DS    0H
         NI    $ECTFLG1,FF-$ECTAPF     RESET FLAG
         LA    15,4                    SET RETURN CODE
TARET    DS    0H
         L     14,TA14                 RESTORE RETURN ADDRESS
         BR    14
         SPACE 3
TRANSMSG DS    0H
         STM   14,12,TRANSLSA
         L     14,$ECTIDLI
         USING $INPUT,14
         LH    15,$INLL
         SH    15,=H'4'                  - L'LL - L'ZZ
         LA    14,$INCMD
         DROP  14
         BCTR  15,0                    GET EXECUTABLE LENGTH
         LA    1,255
         L     2,=V(TRTABLE)
TRANS010 DS    0H
         CR    15,1                    LENGTH GREATER THEN 256 ?
         BNH   TRANS015                NO ...
         EX    1,TR                    TRANSLATE NEXT 256 BYTES
         SR    15,1                    L'QBUF -256
         BCTR  15,0
         LA    14,1(1,14)              A(NEXT 256 BYTES)
         B     TRANS010
TRANS015 DS    0H
         EX    15,TR                   TRANSLATE REMAINDER OF QBUF
TRANSRET DS    0H
         LM    14,12,TRANSLSA
         BR    14
*
TR       TR    0(0,14),0(2)
TRANSLSA DS    15A
*
         SPACE 5
GUPT     DS    0H                      GET A(PROPER $UPT)
         STM   1,14,GUPTSA
***            R1=A(USERID)
***            R2=A(LTERM)
         LR    8,1                     GET A(USERID)
         LR    9,2                     GET A(LTERM)
         L     4,$ECT$UPT              A(FIRST PROFILE)
         USING $UPT,4
         CLI   0(8),C' '               USERID AVAILABLE ?
         BNE   GUPT000                 YES ...
         CLI   0(9),C' '               LTERM AVAILABLE ?
         BE    DFLT$UPT                NO ...  USE DEFAULT PROFILE
         LR    8,9                     SEARCH PROFILE FOR LTERM
*
GUPT000  DS    0H
         LTR   4,4                     IS ZERO ?
         BZ    DFLT$UPT                YES ... NO PROFILE FOUND
         CLC   $UPTUID(L'$UPTUID),0(8) PROFILE FOUND ?
         BE    GUPT020                 YES ...
         TM    $UPTFLG1,$UPTGRP        $UPTUID IS GROUP NAME ?
         BNO   GUPT010                 NO ...
         SR    5,5
         IC    5,$UPTUIDL              GET LENGTH OF GROUP NAME
         BCTR  5,0
         EX    5,GUPTCLC               PROFILE FOUND ?   IS GROUP NAME
         BE    GUPT020                 YES ...
GUPT010  DS    0H
         L     4,$UPTNEXT              GET NEXT PROFILE
         B     GUPT000
GUPT020  DS    0H                      CHECK IF LTERM RESTRICTED $UPT
         L     5,$UPTLTN               A(LTERM LIST)
         LTR   5,5                     LTERM LIST AVAILABLE ?
         BZ    GUPT090                 NO ...
         LA    6,6(5)                  START OF CURRENT NAME IN LIST
         LH    7,4(5)                  LENGTH OF LTERM LIST
         SH    7,=H'6'                  - L'LIST PREFIX
GUPT021  DS    0H
         LA    14,8                    MAX LENGTH OF LTNMASK
         LR    5,6
GUPT022  DS    0H
         CLI   0(5),C' '               END OF NAME
         BE    GUPT024                 YES ...
         LA    5,1(5)
         BCT   14,GUPT022
GUPT024  DS    0H
         SR    5,6                     GET LENGTH OF LTNMASK
         MVI   LTNMASK,C' '
         MVC   LTNMASK+1(7),LTNMASK    CLEAR LTNMASK
         BCTR  5,0
         EX    5,GUPTMVC               INIT LTNMASK
         CLI   0(9),C' '               LTERM AVAILABLE ?
         BE    GUPT090                 NO ... DONT CHECK EXCLUDE LIST
         LA    1,0(9)                  GET A(LTERM)
         LA    2,LTNMASK
         BAL   14,MATCHLTN             MATCH FOUND ?
         BE    GUPT090                 YES ...
         LA    5,2(5)                  UNDO EX LENGTH + ONE BLANK
         SR    7,5                     LTERM LIST EXHAUSTED ?
         BZ    GUPT010                 YES ... VERIFY NEXT PROFILE
         LA    6,0(5,6)                GET NEXT LTERM NAME IN LIST
         B     GUPT021
         SPACE 3
DFLT$UPT DS    0H                      USE DEFAULT PROFILE
         L     4,$ECTDUPT
GUPT090  DS    0H
         ST    4,$ECTCUPT              SAVE A(PROFILE) AS CURRENT PROF
         LTR   4,4                     NO PROFILE ?
         BZ    GUPTRET                 YES ...
         OI    $UPTFLG1,$UPTUSE        THIS $UPT IS IN USE
*
GUPTRET  DS    0H
         LR    15,4                    RETURN A($UPT) OR ZERO
         LM    1,14,GUPTSA
         BR    14
*
GUPTSA   DS    15A
GUPTCLC  CLC   $UPTUID(0),0(8)
GUPTMVC  MVC   LTNMASK(0),0(6)
LTNMASK  DS    CL8
*
         DROP  4
*
         SPACE 5
MATCHLTN DS    0H
*              INPUT:     R1=A(TPLTERM)
*                         R2=A(LTNMASK)
*              OUTPUT:    CONDITION CODE IS SET AS THE FOLLOWING
*                         INSTRUCTION WOULD DO:
*                            CLC  TPLTERM,LTNMASK
*                            BH   ...           TPLTERM IS HIGH
*                            BL   ...           TPLTERM IS LOW
*                            BE   ...           TPLTERM MATCHES MASK
         STM   14,12,MATCHSA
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
         BE    MATCHRET                YES ... TPLTERM MATCHES MASK
         CLC   0(1,2),0(1)             SPECIFIC CHARACTER
         BNE   MATCHRET                NO ... TPLTERM IS LOW OR HIGH
MATCHING DS    0H
         LA    1,1(1)
         LA    2,1(2)
         BCT   3,MATCHBEG
         B     MATCHRET                TPLTERM MATCHES MASK
MATCHX40 DS    0H
         CLI   0(1),X'40'              SAME LENGTH ?
         B     MATCHRET                TPLTERM MATCHES MASK OR IS HIGH
MATCHAN  DS    0H
         CLI   0(1),X'40'              ANY CHAR BUT BLANK ?
         BE    MATCHLOW                NO ...
         CLC   0(1,1),0(1)             SET CONDITION CODE TO EQUAL
         B     MATCHING
MATCHLOW DS    0H
         CLI   0(1),X'FF'              TPLTERM IS SHORTER THAN MASK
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
         BCT   5,MATCHMSK              TPLTERM IS HIGH OR LOW
MATCHRET DS    0H
         LM    14,12,MATCHSA
         BR    14
*
MATCHSA  DS    15A
ALPHA    DC    C'#$ABCDEFGHIJKLMNOPQRSTUVWXYZ'
NUMERIC  DC    C'#0123456789'
*
         SPACE 5
PUTLINE  DS    0H
         ST    14,PUTLRET
         XC    2(2,2),2(2)
         XC    ECB,ECB
         L     3,$ECTUPT
         L     4,$ECTECT
         L     15,$ECTPUTL
         PUTLINE OUTPUT=((2),SINGLE,DATA),                             X
               TERMPUT=(EDIT,WAIT),                                    X
               UPT=(3),                                                X
               ECT=(4),                                                X
               ECB=ECB,                                                X
               PARM=PTPB,                                              X
               ENTRY=(15),                                             X
               MF=(E,IOPL)
         L     14,PUTLRET
         LTR   15,15
         BZR   14
         LA    14,=CL8'PUTLINE'
         B     BADRC
         EJECT
         DROP  8,10,11,12
*---------------------------------------------------------------------*
TIMEOUT  DS    0H                      TIMER COMPLETION EXIT
*---------------------------------------------------------------------*
         USING TIMEOUT,15
         SAVE  (14,12)
         LM    10,12,TIMERREG
         DROP  15
         USING CMD,10,11,12
         LA    15,TIMELSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
         OI    $ECTFLG1,$ECTIME        SET TIMEOUT OCCURED FLAG
*
         TM    MYFLAG,GETLACT          GETLINE IS ACTIVE ?
         BO    POSTATTN                YES ...
*
         L     1,TCBCP                 A(SUBTASK TCB)
         LTR   1,1                     SUBTASK ALIVE ?
         BZ    TIMEMSG                 NO ...
         STATUS STOP,TCB=TCBCP         SET SUBTASK NONDISPATCHABLE
         XR    3,3
         CS    1,3,TCBCP
         BNE   TIMEMSG
         ST    1,TCBA
         DETACH TCBA                   REMOVE SUBTASK
         L     1,$ECTECT               GET A(ECT)
         MVI   ECTRCDF-ECT(1),X'80'    INDICATE ABEND
*
TIMEMSG  DS    0H
         MVC   MTMSGID,=C'008I'
         L     1,$ECTMTPL
         L     15,$ECTEFF2
         BALR  14,15                   PUT TIMEOUT MESSAGE
         B     TIMECNT
*
POSTATTN DS    0H
         L     2,IOPLECB               GET A(ECB)
         $POST (2)                     AND POST IT
*
TIMECNT  DS    0H
         L     15,$ECTTINT
         AH    15,=H'1'
         ST    15,$ECTTINT             INCREMENT TIMEOUT INTERRUPT CNT
*
         L     7,$ECTZVAR
         USING ZSNDSECT,7
         LA    1,1
         LA    2,Z#TIMOUT
         LA    9,$ECT
         $CALL ASD                     INCREMENT COUNTER
         DROP  7
*
         MVC   MICS,$ECTMICS
         STIMERM SET,                                                  X
               ID=$ECTTMID,                                            X
               MICVL=MICS,                                             X
               WAIT=NO,                                                X
               EXIT=TIMEOUT
*
         L     13,4(13)
         RETURN (14,12),T
*
         EJECT
*---------------------------------------------------------------------*
ESTAI    DS    0H               SUBTASK ABNORMAL END INTERCEPT EXIT
*---------------------------------------------------------------------*
         USING ESTAI,15
         B     ESTAI0
         DC    C'CMD-ESTAI-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS'
ESTAI0   DS    0H
         L     1,$ECTECT-ESTAI(15)     GET A(ECT)
         MVI   ECTRCDF-ECT(1),X'80'    INDICATE ABEND
         LA    12,12
         CR    0,12                    SDWA AVAILABLE ?
         BE    NOSDWA                  NO ...
         SETRP RC=0,DUMP=NO            CONTINUE WITH TERMINATION
         BR    14                      RETURN TO CP
NOSDWA   DS    0H
         LA    15,0                    CONTINUE WITH TERMINATION
         BR    14                      RETURN TO CP
         DROP  15
         EJECT
*---------------------------------------------------------------------*
TTESTAI  DS    0H               SUBTASK ABNORMAL END INTERCEPT EXIT
*---------------------------------------------------------------------*
         BALR  10,0
         USING *,10
         B     TTE010
         DC    C'CMDTT-ESTAI-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS'
TTE010   DS    0H
         LA    12,12
         CR    0,12                    SDWA AVAILABLE ?
         BE    TTE020                  NO ...
         SETRP RC=0,DUMP=YES           CONTINUE WITH TERMINATION
         B     TTE030
TTE020   DS    0H
         LA    15,0                    CONTINUE WITH TERMINATION
TTE030   DS    0H
         OI    $ECTFLG2,$ECT2TTA       SET ABEND FLAG
         BR    14                      RETURN TO CP
         DROP  10
         EJECT
*---------------------------------------------------------------------*
*              DECLARATIONS
*---------------------------------------------------------------------*
         SPACE 3
LSA      DS    18A
TIMELSA  DS    18A
*
TIMERREG DS    4A
*
MFL      CALL  ,(,,,,,,,,,,,,,,,,,),MF=L
*
         DS    0A
         DC    C'PCBLIST '
PCBLIST  DS    A                       A(PCB LIST)
PCBPTRS  DS    0A
TPPTR    DS    A                       A(IO PCB)
ALTPTR   DS    A                       A(ALTERNATE PCB)
ALTEPTR  DS    A                       A(EXPRESS ALTERNATE PCB)
ALTCPTR  DS    A                       A(COPY ALTERNATE PCB)
RESPPTR  DS    A                       A(RESPONSE PCB)
*
LWAADDR  DS    A
*
TCBA     DS    F                       A(TCB) TO DETACH
TCBCP    DS    F                       A(TCB) OF ATTACH CP
ECB      DS    F
EXECECB  DS    F
*
F3FL     DS    F
*
PUTLRET  DS    A
TA14     DS    A
*
MYFLAG   DC    X'00'
STOPPING EQU   X'80'                   SHUTDOWN IN PROGRESS
ATTEXEC  EQU   X'40'                   EXEC SUBTASK IS ACTIVE
GETLACT  EQU   X'20'                   GETLINE IS ACTIVE
TSFACT   EQU   X'10'                   TSO SERVICE FACILITY IS ACTIVE
STOPPED  EQU   X'08'                   TERMINATION COMPLETED
QH       EQU   X'04'                   NO RESPONSE DESTINATION
EXECP    EQU   X'02'                   IMPLICIT EXEC OF CP
FF       EQU   X'FF'
*
DLIFLAG  DC    X'00'
TP       EQU   X'80'
ALT      EQU   X'40'
ALTE     EQU   X'20'
MODNAME  EQU   X'10'
COPY     EQU   X'08'
COPYCHNG EQU   X'04'                   CHANGE CALL FOR COPY PCB DONE
*
SYSPROC  DC    CL8'SYSPROC'
OPEN     DC    C'OPEN'
FIND     DC    C'FIND'
CLOSE    DC    C'CLOSE'
*
TSO      DC    C'TSO'
CTL      DC    C'CTL'
*
SHSPL    DC    AL1(2,1,78)             SUBPOOL LIST
*
TRXNAME  DC    CL8'CMD'
GU       DC    C'GU  '
GN       DC    C'GN  '
ISRT     DC    C'ISRT'
CHNG     DC    C'CHNG'
PURG     DC    C'PURG'
GSCD     DC    C'GSCD'
*
DFSMO2   DC    CL8'DFSMO2'
DFSDSPO1 DC    CL8'DFSDSPO1'
ITAAER   DC    CL8'ITAAER'
*
WTO      DC    CL3'WTO'
*
$$INIT   DC    CL8'$$INIT'
$$AOI    DC    CL8'$$AOI'
$$CMD    DC    CL8'$$CMD'
*
         DS    0H
YES      DC    0CL5' ',H'3',C'YES'
         DS    0H
NO       DC    0CL4' ',H'2',C'NO'
         DS    0H
ON       DC    0CL4' ',H'2',C'ON'
         DS    0H
OFF      DC    0CL5' ',H'3',C'OFF'
         DS    0H
LOG      DC    0CL5' ',H'3',C'LOG'
         DS    0H
NOLOG    DC    0CL7' ',H'5',C'NOLOG'
*
TTECB    DC    F'0'                    CMDTT ATTACH ECB
TTTCB    DC    F'0'                    A(TCB) FROM CMDTT ATTACH
*
MICS     DS    D
*
APFLOCK  DS    2F                      LOCK ELEMENT
*
FLAGS    DS    0F
         DC    X'0000'                 RESERVED
         DC    X'00'                   NO DUMP IN CASE OF ABEND
         DC    X'01'                   TSO COMMAND IS BEING INVOKED
BUFFER   DC    C'CMDGCPPL '            CBUF FOR GET CPPL COMMAND
BUFLEN   DC    F'0'                    LENGTH OF COMMAND BUFFER
RETCODE  DC    F'0'                    RETURN CODE FROM COMMAND
RSNCODE  DC    F'0'                    REASON CODE
ABNDCODE DC    F'0'                    ABEND CODE
*
BLDLIST  DS    0H
         DC    H'1'                    NUMBER OF ENTRIES IN LIST
         DC    H'14'                   LENGTH OF EACH ENTRY
BLDLNAME DS    CL8                     MEMBER NAME
BLDLTTR  DS    CL3                     TTR
BLDLK    DS    C                       CONCATENATION NUMBER (1ST=ZERO)
BLDLZ    DS    C                       WHERE THE SYSTEM FOUND THE ENTRY
BLDLZP   EQU   0                         PRIVATE LIBRARY
BLDLZL   EQU   1                         LINK LIBRARY
BLDLZJ   EQU   2                         JOB, TASK, OR STEP LIBRARY
BLDLC    DS    C
*
         $ECT  DSECT=NO
*
         $IXPL DSECT=NO
*
CMD$UPT  DS    0D
         DC    CL4'$UPT'               CONTROL BLOCK ID
         DC    AL1(0)                  SUBPOOL ID
         DC    AL3(0)                  LENGTH OF $UPT
*
         DC    A(0)                    PREV $UPT IN CHAIN
         DC    A(0)                    NEXT $UPT IN CHAIN
*
         DC    AL1($UPTDFLT)           GLOBAL FLAG BYTE 1
         DC    AL1(0)                  GLOBAL FLAG BYTE 2
         DC    AL1(0)                  GLOBAL FLAG BYTE 3
*
         DC    X'08'                   LENGTH OF $UPTUID
         DC    C'CMD',X'FFFFFFFFFF'    PROFILE NAME PADDED WITH X'FF'
         DC    CL8'CMD'                PROFILE NAME
         DC    CL8'CMD'                PROFILE OWNER
         DC    CL8'DFSMO2'             DEFAULT MOD NAME
         DC    CL8' '                  DEFAULT COPY DESTINATION
*
         DC    AL1($UPTASYS+$UPTAIO+$UPTACON)   SUBSYS CONS AUTH
         DC    AL3(0)
*
         DC    A(CMD$UPTI)             IMSCMD AVAILABLE FOR USER
         DC    A(CMD$UPTC)             CTLCMD AVAILABLE FOR USER
         DC    A(CMD$UPTT)             TSOCMD AVAILABLE FOR USER
         DC    A(CMD$UPTL)             PROFILE RESTRICTED TO LTERMS
*
CMD$UPTI DC    C'IMS ',AL2(7),C'*'
CMD$UPTC DC    C'CTL ',AL2(7),C'*'
CMD$UPTT DC    C'TSO ',AL2(7),C'*'
CMD$UPTL DC    C'LTN ',AL2(7),C'*'
*
         DS    0F
         DC    C'CPPL'
CPPL     DS    0F                      COMMAND PROCESSOR PARM BLOCK
CPPLCBUF DS    A
CPPLUPT  DS    A
CPPLPSCB DS    A
CPPLECT  DS    A
*
         DS    0F
         DC    C'IOPL'
IOPL     DS    0F                      I/O PARAMETER BLOCK
IOPLUPT  DS    A
IOPLECT  DS    A
IOPLECB  DS    A
IOPLIOPB DS    A
*
         DS    0F
         DC    C'STPB'
STPB     DS    0F                      STACK PARAMETER BLOCK
         DC    F'0'
STPBALSD DS    A
STPBINDD DC    A(0)
STPBOTDD DC    A(0)
STPBMBRN DC    A(0)
*
         DS    0F
         DC    C'GTPB'
GTPB     DS    0A                      GETLINE PARAMETER BLOCK
         DS    CL4
GTPBIBUF DC    A(0)
*
         DS    0F
         DC    C'PTPB'
PTPB     DS    0F                      PUTLINE PARAMETER BLOCK
         DS    CL4
PTPBOPUT DS    F
PTPBFLN  DS    A
*
         DS    0F
         DC    C'CSPL'
CSPL     DS    0F                      COMMAND SCAN PARAMETER LIST
CSPLUPT  DS    A
CSPLECT  DS    A
CSPLECB  DS    A
CSPLFLG  DS    A
CSPLOA   DS    A
CSPLCBUF DS    A
*
SYNTAX   DC    X'00000000'             SYNTAX CHECK THE COMMAND
NOSYNTAX DC    X'80000000'             DO NOT SYNTAX CHECK THE COMMAND
*
         DS    0F
         DC    C'CSOA'
CSOA     DS    0F                      COMMAND SCAN OUTPUT AREA
CSOACNM  DS    A        PTR TO COMMAND NAME-IF 0 INVALID CMD NAME
CSOALNM  DS    H        LENGTH OF CMD NAME
CSOAFLG  DS    X        FLAGS
CSOAVWP  EQU   X'80'    VALID WITH PARAMETERS
CSOAVNP  EQU   X'40'    VALID NO   PARAMS
CSOAQM   EQU   X'20'    QUESTION MARK
CSOANOC  EQU   X'10'    NO COMMAND
CSOABAD  EQU   X'08'    BAD CMD NAME
CSOAEXEC EQU   X'04'    IMPLICIT EXEC COMMAND NAME              Y30PQJN
         DS    CL1      RESERVED
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLMSGID)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(0)
PPLVEWA  DC    A(0)
*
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
         EJECT
         IKJEFFMT MTDSECT=NO,MTFORMAT=OLD,MTNINST=6
         $MTEQU
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLMSGID IKJPARM
*
CMDKEYWD IKJKEYWD DEFAULT='CMD'
         IKJNAME 'CMD',SUBFLD=CMDSF,ALIAS='COMMAND'
*
LOGKEYWD IKJKEYWD DEFAULT='LOG'
         IKJNAME 'LOG',SUBFLD=LOGSF
*
RUNKEYWD IKJKEYWD DEFAULT='RUN'
         IKJNAME 'RUN',SUBFLD=RUNSF
*
CMDSF    IKJSUBF
CMDSTR   IKJIDENT 'COMMAND STRING',ASTERISK,MAXLNTH=256,DEFAULT='*',   X
               FIRST=ANY,OTHER=ANY,CHAR,UPPERCASE
*CMDSTR   IKJPOSIT STRING,SQSTRING,UPPERCASE,DEFAULT='*'
*
LOGSF    IKJSUBF
LOGKEY   IKJKEYWD DEFAULT='ON'
         IKJNAME 'ON',ALIAS='YES'
         IKJNAME 'OFF',ALIAS='NO'
*
RUNSF    IKJSUBF
RUNKEY   IKJKEYWD DEFAULT='ON'
         IKJNAME 'ON',ALIAS='YES'
         IKJNAME 'OFF',ALIAS='NO'
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        LITERAL POOL
*---------------------------------------------------------------------*
         LTORG
         EJECT
*---------------------------------------------------------------------*
*              TRANSLATE TABLE FOR INPUT MSG
*---------------------------------------------------------------------*
         SPACE 3
TRTABLE  CSECT
         DC    X'40404040404040404040404040404040'  X'00' - X'0F'
         DC    X'40404040404040404040404040404040'  X'10' - X'1F'
         DC    X'40404040404040404040404040404040'  X'20' - X'2F'
         DC    X'40404040404040404040404040404040'  X'30' - X'3F'
         DC    X'404040404040404040404A4B4C4D4E4F'  X'40' - X'4F'
         DC    X'504040404040404040405A5B5C5D5E5F'  X'50' - X'5F'
         DC    X'60614040404040404040406B6C6D6E6F'  X'60' - X'6F'
         DC    X'404040404040404040407A7B7C7D7E7F'  X'70' - X'7F'
         DC    X'40C1C2C3C4C5C6C7C8C98A8B8C8D8E8F'  X'80' - X'8F'
         DC    X'90D1D2D3D4D5D6D7D8D99A9B9C9D9E9F'  X'90' - X'9F'
         DC    X'A0A1E2E3E4E5E6E7E8E9AAABACADAEAF'  X'A0' - X'AF'
         DC    X'B0B1B2B3B4B5B6B7B8B9BABBBCBDBEBF'  X'B0' - X'BF'
         DC    X'40C1C2C3C4C5C6C7C8C9404040404040'  X'C0' - X'CF'
         DC    X'40D1D2D3D4D5D6D7D8D9404040404040'  X'D0' - X'DF'
         DC    X'4040E2E3E4E5E6E7E8E9404040404040'  X'E0' - X'EF'
         DC    X'F0F1F2F3F4F5F6F7F8F9404040404040'  X'F0' - X'FF'
         EJECT
*---------------------------------------------------------------------*
*        CREATE DSECT FOR FIRST $SNTAB
*---------------------------------------------------------------------*
         SPACE 3
         $ZVARS DSECT=YES
         EJECT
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
ALTPCB   DSECT
ALTLTERM DS    CL8
         DS    CL2
ALTSC    DS    CL2
ALTPCBL  EQU   *-ALTPCB
         SPACE 3
PDE      DSECT
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)
PDELEN   DS    H                       L'PARAMETER
PDEFLAG  DS    X                       FLAG
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT
PDERSVD  DS    X                       RESERVED
PDECHAIN DS    A                       LIST CHAIN
         SPACE 3
         $CBUF
         $CTL
         $INPUT
         $OUTPUT
         $SNTAB
         $SVTAB
         $UPT
         $DA
         SPACE 3
         PRINT ON,GEN
         IKJPSCB                       SUBPOOL 252   KEY 0
         SPACE 2
         IKJUPT                        SUBPOOL   0   KEY 8
         SPACE 2
         IKJECT                        SUBPOOL   0   KEY 8
         SPACE 2
         IKJLSD                        SUBPOOL  78   KEY 8
         SPACE 2
         IKJEFLWA
         SPACE 5
         PRINT NOGEN
         IHAASCB
         IHAASXB
         IHASDWA
         CVT   DSECT=YES
         IKJTSVT
*
         END   CMD
