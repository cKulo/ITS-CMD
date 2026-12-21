         MACRO
&LABEL   MAXCC &RC
         LCLC  &L
&L       SETC  '&SYSNDX'
&LABEL   LA    0,&RC
         C     0,MAXCC
         BNH   MCC&L.A
         ST    0,MAXCC
MCC&L.A  DS    0H
         MEND
*
CMDVPOOL TITLE '*** CMDVPOOL  CMD VARIABLE POOL HANDLER ***'
CMDVPOOL CSECT
CMDVPOOL AMODE 24
CMDVPOOL RMODE 24
*
*        FUNCTION:
*           THIS MODULE PROVIDES THE FOLLOWING FUNCTIONS:
*
*              VINIT      INIT STORAGE FOR VARIABLE SERVICES
*        N/A   VCREATE    ..... CREATE PROFILE POOL FROM CMDPROF
*              VCOPY      DEFINE SYSTEM FUNCTION VARIABLES
*              VGET       SET A CLIST VARIABLE
*              VPUT       PUT A CLIST VARIABLE INTO THE VAR. POOL
*              VDELETE    DEL A CLIST VARIABLE FROM THE VAR. POOL
*              VLIST      SEQUENTIAL RETRIEVE OF VARIABLES
*        N/A   VSAVE      ..... SAVE PROFILE POOL INTO CMDPROF
*
*
*
*        ON ENTRY:
*           R1=A(CPPL)
*           R13=ADDRESS OF SAVE AREA
*           R14=RETURN ADDRESS
*           R15=MY ENTRY POINT ADDRESS
*
*        ON RETURN:
*           R0-R14 UNCHANGED
*           R15=RETURN CODE
*               0 ...
*               4 ...
*               8 ...
*              12 ...
*              16 ...
*              20 ...
*
*
*
         USING *,15
         SAVE  (14,12),,CMDVPOOL-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LA    13,0(13)
         L     1,=A(AMODE31+X'00000000')   +X'80000000'
         BSM   0,1                     CONDITIONALY SET AMODE=31
         LTORG
AMODE31  LA    10,0(15)                LOAD FIRST BASE REGISTER
         DROP  15
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)             LOAD SECOND BASE REGISTER
         LA    12,0(15,11)             LOAD THIRD BASE REGISTER
         USING CMDVPOOL,10,11,12
         LA    15,LSA
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         XC    MAXCC,MAXCC             RESET MAXCC
*
         L     1,4(13)                 ADDRESS OF HSA
         L     1,24(1)                 RESTORE PARM REGISTER
         ST    1,CPPLA
         USING CPPL,1
         L     9,CPPLECT
         USING ECT,9
         L     9,ECTUSER
         USING $ECT,9                  ESTABLISH PERM. BASE FOR $ECT
         LTR   9,9                     $ECT AVAILABLE ?
         BZ    RC20                    NO ...
*
         L     1,CPPLA                 GET A(CPPL)
         ST    1,GFCPPLP               PREPARE PARM FOR IKJEFF19
         USING CPPL,1
         L     14,CPPLCBUF             INIT PPL
         ST    14,PPLCBUF
         L     14,CPPLUPT
         ST    14,PPLUPT
         L     14,CPPLECT
         ST    14,PPLECT
         DROP  1
*
         LA    15,X'FF'
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*                                                                       00002900
         CLC   $ECTPCMD,=CL8'VPUT'
         BE    VPUT
         CLC   $ECTPCMD,=CL8'VGET'
         BE    VGET
         CLC   $ECTPCMD,=CL8'VDELETE'
         BE    VDELETE
         CLC   $ECTPCMD,=CL8'VLIST'
         BE    VLIST
         CLC   $ECTPCMD,=CL8'VINIT'
         BE    VINIT
         CLC   $ECTPCMD,=CL8'VCOPY'
         BE    VCOPY
         B     RC20
         SPACE 3
BADPARS  DS    0H
         ST    15,GFRCODE
         XC    ECB,ECB
         LA    15,ECB
         ST    15,GFECBP
         LINK  EP=IKJEFF19,PARAM=GNRLFAIL
         B     RC20
*
         SPACE 3
RC00     DS    0H
         MVC   MAXCC,=F'0'
         B     RETURN
RC04     DS    0H
         MVC   MAXCC,=F'4'
         B     RETURN
RC08     DS    0H
         MVC   MAXCC,=F'8'
         B     RETURN
RC12     DS    0H
         MVC   MAXCC,=F'12'
         B     RETURN
RC16     DS    0H
         MVC   MAXCC,=F'16'
         B     RETURN
RC20     DS    0H
         MVC   MAXCC,=F'20'
RETURN   DS    0H
         IKJRLSA ANS
         L     13,4(13)
         L     14,12(13)               RESTORE REGISTER
         L     15,MAXCC
         LM    0,12,20(13)             RESTORE REGISTERS
         BSM   0,14                    BRANCH AND SET MODE
         EJECT
VINIT    DS    0H
*
*        FUNCTION:
*           REQUEST THE CREATION OF THE $SNTAB AND $SVTAB REQUIRED
*           FOR THE SYSTEM FUNCTION VARIABLES.
*
         BAS   14,VDEFINE
         BAS   14,VREFRESH
         B     RETURN
         EJECT
VCOPY    DS    0H
*
*        FUNCTION:
*           REQUEST SYSTEM FUNCTION VARIABLES REFRESH AND
*           COPY SYSTEM FUNCTION VARIABLES INTO THE CLIST VARIABLE
*           POOL USING THE CLIST VARIABLE ACCESS ROUTINE IKJCT441.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R10,R11,R12 BASE REGISTER
*
*        ON RETURN:
*           R15=RETURN CODE
*               0 ... FUNCTION COMPLETED
*               4 ... SOME VARIABLES NOT DEFINED (BAD RC FROM IKJCT441)
*
*
*
         BAS   14,VREFRESH             REFRESH SYSTEM FUNCTION VARS.
*
         L     8,$ECTSNTA              POINT TO FIRST $SNTAB
         USING $SNTAB,8
VCOP010  DS    0H
         LA    7,$SNELFST              POINT TO FIRST $SNELEM IN $SNTAB
         USING $SNELEM,7
*
VCOP020  DS    0H
         L     6,$SNSVEA               POINT TO ASSIGNED $SVELEM
         USING $SVELEM,6
VCOP030  DS    0H
         LA    14,$SNDATA              A(VARIABLE NAME)
         LH    15,$SNLNG               L'VARIABLE NAME
         LA    0,$SVDATA               A(VARIABLE VALUE)
         LH    1,$SVLNG                L'VARIABLE VALUE
         STM   14,1,NAMEPTR
*
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
         LTR   15,15                   RC = 0 ?
         BZ    VCOP040                 YES ...
*        ....
*        PUTLINE ERRORMSG              ANALYZE IKJCT441 RETURN CODE
*        ....
         MAXCC 4
         SPACE 3
VCOP040  DS    0H
         TM    $SNFLG2,$SN2LSYS        LAST SYSTEM FUNCTION $SNELEM ?
         BO    VCOPYR                  YES ...
         TM    $SNFLG2,$SN2LAST        LAST $SNELEM ?
         BO    VCOP050                 YES ...
         AH    7,$SNLNG
         LA    7,$SNDATA               POINT TO NEXT $SNELEM
         B     VCOP020
VCOP050  DS    0H
         L     8,$SNTNXT
         LTR   8,8                     CHAIN POINTER IS ZERO ?
         BNZ   VCOP010                 NO ...  ZERO SHOULD NOT OCCUR
         DROP  6,7,8
VCOPYR   DS    0H
         B     RETURN
         EJECT
VLIST    DS    0H
*
*        FUNCTION:
*           SEQUENTIAL RETRIEVE OF ALL DEFINED VARIABLES TO COPY THE
*           NAME AND VALUE INTO THE CLIST VARIABLE POOL USING THE
*           CLIST VARIABLE ACCESS ROUTINE IKJCT441.
*           THE FUNCTION WILL BE TERMINATED IF ALL VARIABLES ARE COPIED
*           OR THE VALUE OF THE VARIABLE NAMED ZVARIABLES IS EQUAL TO
*           THE NUMBER OF VARIABLES RETRIEVED FROM THE $SNTAB.
*
*
*        ON ENTRY:
*           R9=A($ECT)
*           R10,R11,R12 BASE REGISTER
*
*        ON RETURN:
*           R15=RETURN CODE
*               0 ... FUNCTION COMPLETED
*               4 ... NOT ALL VARIABLES COPYIED TO CLIST VAR. POOL
*
*           ZVARNAME...   NAME OF THE COPYIED VAR.
*           ZVALUE...     VALUE OF THE COPYIED VAR.
*           ZVARTYPE      TYPE OF THE VAR. (FUNCTION,SHARED,PROFILE)
*
         L     1,=A(PPLVLIST)
         ST    1,PPLPCL
         LA    1,PPL
         L     15,$ECTPARS             CALL COMMAND PARS ROUTINE
         BASR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING VLISTPDL,8
         MVI   VLSTM,X'00'
VLST001  DS    0H
         CLC   POOLTYPE,=H'1'          ALL
         BNE   VLST002
         OI    VLSTM,$SN1SYS+$SN1PROF+$SN1SHR
         B     VLST008
VLST002  DS    0H
         CLC   POOLTYPE,=H'2'          SHARED
         BNE   VLST003
         OI    VLSTM,$SN1SHR
         B     VLST008
VLST003  DS    0H
         CLC   POOLTYPE,=H'3'          PROFILE
         BNE   VLST004
         OI    VLSTM,$SN1PROF
         B     VLST008
VLST004  DS    0H
         CLC   POOLTYPE,=H'4'          FUNCTION
         BNE   VLST005
         OI    VLSTM,$SN1SYS
         B     VLST008
VLST005  DS    0H
         CLC   POOLTYPE,=H'5'          DELETE
         BNE   VLST008
         OI    VLSTM,$SN1DEL
         DROP  8
*
VLST008  DS    0H
         LA    14,ZVARS
         LA    15,L'ZVARS
         ST    14,NAMEPTR              SET POINTER TO VARIABLE NAME
         ST    15,NAMELEN              SET LENGTH OF VARIABLE NAME
         SR    0,0
         ST    0,VALUEPTR
         ST    0,VALUELEN
         L     15,$ECT441
         CALL  (15),(NOIMP,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
         LTR   15,15                   RC = 0 ?
         BZ    VLST010                 YES ...
         MAXCC 8
         CH    15,=H'52'               VARIABLE DOES NOT EXIST ?
         BE    VLISTR                  YES ... GOING HOME
         MAXCC 20                      BAD RETURN CODE FROM IKJCT441
         B     VLISTR
VLST010  DS    0H
         L     3,VALUEPTR              GET VARIABLE VALUE
         L     4,VALUELEN              GET LENGTH OF VARIABLE VALUE
         CH    4,=H'0'                 ZERO LENGTH ?
         BE    VLST011                 YES ...
         CH    4,=H'5'                 MAX LENGTH EXCEEDED ?
         BL    VLST012                 NO ...
VLST011  DS    0H
         MAXCC 12
         B     VLISTR
VLST012  DS    0H
         LR    14,4                    GET LENGTH OF VALUE
         LR    15,3                    POINT TO VARIABLE VALUE
VLST013  DS    0H
         CLI   0(15),C'0'              &DATATYPE(&VARIABLE)=NUM ?
         BL    VLST011
         CLI   0(15),C'9'
         BH    VLST011
         LA    15,1(15)
         BCT   14,VLST013
         BCTR  4,0
         EX    4,PACKVAL
         ZAP   ZSUFFIX,=P'0'
         L     8,$ECTSNTA              POINT TO FIRST $SNTAB
         USING $SNTAB,8
VLST020  DS    0H
         LA    7,$SNELFST              POINT TO FIRST $SNELEM IN $SNTAB
         USING $SNELEM,7
VLST030  DS    0H
         L     6,$SNSVEA               POINT TO ASSIGNED $SVELEM
         USING $SVELEM,6
VLST040  DS    0H
         IC    1,VLSTM
         EX    1,TM$SN1
         BZ    VLST050
         CLI   VLSTM,$SN1DEL           *VLIST () DELETED ?
         BE    VLST041                 YES ...
         TM    $SNFLG1,$SN1DEL         VAR IS LOGICAL DELETED ?
         BO    VLST050                 YES ...
*
VLST041  DS    0H
         CP    MSUFFIX,ZSUFFIX         NUMBER OF VAR EXHAUSTED
         BNH   VLST070
         AP    ZSUFFIX,=P'1'
         MVC   SUFFIX,=X'402020202020'
         EDMK  SUFFIX,ZSUFFIX
         LA    2,SUFFIX+L'SUFFIX
         SR    2,1                     GET LENGTH OF SUFFIX
         LA    14,L'ZVAR-5(2)
         ST    14,ZVARL
         LA    14,L'ZTYP-5(2)
         ST    14,ZTYPL
         LA    14,L'ZVAL-5(2)
         ST    14,ZVALL
         BCTR  2,0
         EX    2,MVCSUF1
         EX    2,MVCSUF2
         EX    2,MVCSUF3
*
         LA    14,ZVAR                 A(VARIABLE NAME)
         L     15,ZVARL                L'VARIABLE NAME
         LA    0,$SNDATA               A(VARIABLE VALUE)
         LH    1,$SNLNG                L'VARIABLE VALUE
         STM   14,1,NAMEPTR
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
*
         LA    14,ZTYP                 A(VARIABLE NAME)
         L     15,ZTYPL                L'VARIABLE NAME
         LA    0,=C'F'                 A(VARIABLE VALUE)
         TM    $SNFLG1,$SN1SYS         SYSTEM FUNCTION VARIABLE ?
         BO    VLST042                 YES ...
         LA    0,=C'S'                 A(VARIABLE VALUE)
         TM    $SNFLG1,$SN1SHR         SHARED VARIABLE ?
         BO    VLST042                 YES ...
         LA    0,=C'P'                 A(VARIABLE VALUE)
         TM    $SNFLG1,$SN1PROF        PROFILE VARIABLE ?
         BO    VLST042                 YES ...
         LA    0,=C'?'                 SHOULD NOT OCCUR !!!!
VLST042  DS    0H
         LA    1,1                     L'VARIABLE VALUE
         STM   14,1,NAMEPTR
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
*
         TM    $SNFLG1,$SN1DEL         VAR IS LOGICAL DELETED ?
         BO    VLST050                 YES ... DEFINE NO VAR VALUE
         LA    14,ZVAL                 A(VARIABLE NAME)
         L     15,ZVALL                L'VARIABLE NAME
         LA    0,$SVDATA               A(VARIABLE VALUE)
         LH    1,$SVLNG                L'VARIABLE VALUE
         STM   14,1,NAMEPTR
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
         SPACE 3
VLST050  DS    0H
         TM    $SNFLG2,$SN2LAST        LAST $SNELEM ?
         BO    VLST060                 YES ...
         AH    7,$SNLNG
         LA    7,$SNDATA               POINT TO NEXT $SNELEM
         B     VLST030
VLST060  DS    0H
         L     8,$SNTNXT
         LTR   8,8                     CHAIN POINTER IS ZERO ?
         BNZ   VLST020                 NO ...
         B     VLST072
         DROP  6,7,8
VLST070  DS    0H
         MAXCC 4
VLST072  DS    0H
         LA    14,ZVARS                A(VARIABLE NAME)
         LA    15,L'ZVARS              L'VARIABLE NAME
         MVC   SUFFIX,=X'402020202120'
         LA    1,SUFFIX+L'SUFFIX-1
         EDMK  SUFFIX,ZSUFFIX
         LR    0,1
         LA    1,SUFFIX+L'SUFFIX
         SR    1,0                     GET LENGTH OF SUFFIX
         STM   14,1,NAMEPTR
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
VLISTR   DS    0H
         B     RETURN
         SPACE 3
PACKVAL  PACK  MSUFFIX,0(0,3)
MVCSUF1  MVC   ZVAR+L'ZVAR-5(0),0(1)
MVCSUF2  MVC   ZTYP+L'ZTYP-5(0),0(1)
MVCSUF3  MVC   ZVAL+L'ZVAL-5(0),0(1)
TM$SN1   TM    $SNFLG1-$SNELEM(7),X'00'
VLSTM    DC    X'00'
         EJECT
VPUT     DS    0H
*
*        FUNCTION:
*           COPY THE NAME AND THE VALUE OF ONE OR MORE CLIST VARIABLES
*           FROM THE CLIST VARIABLE POOL INTO THE CMD VARIABLE POOL
*           USING THE CLIST VARIABLE ACCESS ROUTINE IKJCT441.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R10,R11,R12 BASE REGISTER
*
*        ON RETURN:
*           MAXCC
*
*
         SPACE 3
         L     1,=A(PPLVPG)
         ST    1,PPLPCL
         LA    1,PPL
         L     15,$ECTPARS             CALL COMMAND PARS ROUTINE
         BASR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING VPGPDL,8
*
         TM    $ECTFLG1,$ECTVPG        INTERNAL ENTRY TO VAR SERVICES ?
         BO    VPUT100                 YES ...  BYPASS SECURITY
*
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         LA    4,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),(4)),VL      CHECK SECURITY
         LTR   15,15                           WORKS ONLY WITH AMODE 24
         BZ    VPUT100
         MAXCC 12
         B     RETURN
*
VPUT100  DS    0H
         LA    5,VARNAME
         USING $PDE,5
         TM    $PDEFLG,$PDEFND         PARAMETER IS DEFINED ?
         BNO   RETURN                  NO ...
VPUT110  DS    0H
         L     14,$PDEADDR
         LH    15,$PDELEN
         ST    14,NAMEPTR              SET POINTER TO VARIABLE NAME
         ST    15,NAMELEN              SET LENGTH OF VARIABLE NAME
         SR    0,0
         ST    0,VALUEPTR
         ST    0,VALUELEN
         L     15,$ECT441
         CALL  (15),(NOIMP,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
         L     1,NAMELEN               GET LENGTH OF VAR NAME
         L     2,NAMEPTR               GET ADDRESS OF VAR NAME
         LTR   15,15                   RC = 0 ?
         BZ    VPUT140                 YES ...
         SPACE 3
         CH    15,=H'36'               1 < L'VARIABLE < 252 ?
         BE    VPUT140                 YES ...  CONTINUE WITH NEXT VAR
         CH    15,=H'52'               VARIABLE DOES NOT EXIST
         BE    VPUT140                 YES ...
*        ....
*        PUTLINE ERRORMSG              ANALYZE IKJCT441 RETURN CODE
*        ....
         MAXCC 20
         B     RETURN
         SPACE 3
VPUT140  DS    0H
         $CALL ASN
         USING $SNELEM,15
VPUT141  DS    0H
         TM    $SNFLG2,$SN2AUTH        UPDATE FOR AUTH. VAR. ?
         BNO   VPUT142                 NO ...
         MAXCC 8                       SET MAXCC
         B     VPUT180
VPUT142  DS    0H
         TM    $SNFLG1,$SN1SYS+$SN1PROF   FUNCTION OR PROFILE VAR ?
         BNZ   VPUT160                 YES ...
         CLC   VARTYPE,=H'3'           VPUT (V) PROFILE ?
         BE    VPUT150                 YES ...
         OI    $SNFLG1,$SN1SHR         VAR IN SHARED POOL
         B     VPUT160
VPUT150  DS    0H
         NI    $SNFLG1,FF-$SN1SHR      RESET FLAG
         OI    $SNFLG1,$SN1PROF        VAR IN PROFILE POOL
         DROP  15
VPUT160  DS    0H
         LA    1,1                     USE LENGTH FROM IKJCT441
         LR    2,15                    RELOAD A($SNELEM)
         L     3,VALUEPTR              GET ADDRESS OF VAR VALUE
         L     4,VALUELEN              GET LENGTH OF VAR VALUE
*        LTR   4,4                     LENGTH IS ZERO ?
*        BZ    VPUT180                 YES ... DONT CREATE $SVELEM
         $CALL ASV
VPUT180  DS    0H
         L     5,$PDENEXT              GET NEXT VAR NAME IN LIST
         C     5,=X'FF000000'          WAS LAST ?
         BNE   VPUT110                 NO ...
         B     RETURN
         DROP  5,8
         EJECT
VGET     DS    0H
*
*        FUNCTION:
*           COPY THE NAME AND THE VALUE OF ONE OR MORE CLIST VARIABLES
*           FROM THE CMD VARIABLE POOL INTO THE CLIST VARIABLE POOL
*           USING THE CLIST VARIABLE ACCESS ROUTINE IKJCT441.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R10,R11,R12 BASE REGISTER
*
*
*
         SPACE 3
         L     1,=A(PPLVPG)
         ST    1,PPLPCL
         LA    1,PPL
         L     15,$ECTPARS             CALL COMMAND PARS ROUTINE
         BASR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING VPGPDL,8
*
         LA    5,VARNAME
         USING $PDE,5
         TM    $PDEFLG,$PDEFND         PARAMETER IS DEFINED ?
         BNO   RETURN                  NO ...
VGET110  DS    0H
         LH    1,$PDELEN
         L     2,$PDEADDR
         $CALL GSN
         LTR   6,15
         BZ    VGET115
         USING $SNELEM,6
         LA    14,$SNDATA
         ST    14,NAMEPTR              SET POINTER TO VARIABLE NAME
         LH    14,$SNLNG
         ST    14,NAMELEN              SET LENGTH OF VARIABLE NAME
         L     7,$SNSVEA
         USING $SVELEM,7
         LA    14,$SVDATA
         ST    14,VALUEPTR
         LH    14,$SVLNG
         ST    14,VALUELEN
         DROP  6,7
         L     15,$ECT441
         CALL  (15),(UPDT,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL
         LTR   15,15                   RC = 0 ?
         BZ    VGET120                 YES ...
         SPACE 3
*        ....
*        PUTLINE ERRORMSG              ANALYZE IKJCT441 RETURN CODE
*        ....
         MAXCC 20
         B     RETURN
         SPACE 3
VGET115  DS    0H
         MAXCC 4
         SPACE 3
VGET120  DS    0H
         L     5,$PDENEXT              GET NEXT VAR NAME IN LIST
         C     5,=X'FF000000'          WAS LAST ?
         BNZ   VGET110                 NO ...
         B     RETURN
         SPACE 3
         DROP  5,8
         EJECT
VDELETE  DS    0H
*
*        FUNCTION:
*           DELETE ONE OR MORE VARIABLES FROM THE CMD VARIABLE POOL.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R10,R11,R12 BASE REGISTER
*
*        ON RETURN:
*           MAXCC
*
*
         SPACE 3
         L     1,=A(PPLVPG)
         ST    1,PPLPCL
         LA    1,PPL
         L     15,$ECTPARS             CALL COMMAND PARS ROUTINE
         BASR  14,15
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING VPGPDL,8
*
         TM    $ECTFLG1,$ECTVPG        INTERNAL ENTRY TO VAR SERVICES ?
         BO    VDEL100                 YES ...  BYPASS SECURITY
*
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         LA    4,$ECTPCMD
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),(4)),VL      CHECK SECURITY
         LTR   15,15                           WORKS ONLY WITH AMODE 24
         BZ    VDEL100
         MAXCC 12
         B     RETURN
*
VDEL100  DS    0H
         LA    5,VARNAME
         USING $PDE,5
         TM    $PDEFLG,$PDEFND         PARAMETER IS DEFINED ?
         BNO   RETURN                  NO ...
VDEL110  DS    0H
         LH    1,$PDELEN               GET LENGTH OF VARNAME
         L     2,$PDEADDR              A(VARNAME)
         $CALL GSN                     LOCATE VAR IN POOL
         LTR   1,15                    VAR FOUND ?
         BZ    VDEL174                 NO ...
         USING $SNELEM,1
VDEL120  DS    0H
         TM    $SNFLG1,$SN1SYS         FUNCTION VAR ?
         BO    VDEL178                 YES ...
         CLC   VARTYPE,=H'1'           VDEL (V) ASIS ?
         BE    VDEL150                 YES ...
         TM    $SNFLG1,$SN1SHR         SHARED VAR ?
         BO    VDEL130                 YES ...
         TM    $SNFLG1,$SN1PROF        PROFILE VAR ?
         BO    VDEL140                 YES ...
         MAXCC 20                      SET MAXCC
         B     RETURN
VDEL130  DS    0H
         CLC   VARTYPE,=H'2'           VDEL (V) SHARED ?
         BNE   VDEL174                 NO ...
         B     VDEL150
VDEL140  DS    0H
         CLC   VARTYPE,=H'3'           VDEL (V) PROFILE ?
         BNE   VDEL174                 NO ...
VDEL150  DS    0H
         OI    $SNFLG1,$SN1DEL         LOGICAL DELETE $SNELEM
         $CALL DVE
         B     VDEL180
VDEL174  DS    0H
         MAXCC 4                       SET MAXCC
         B     VDEL180
VDEL178  DS    0H
         MAXCC 8                       SET MAXCC
VDEL180  DS    0H
         L     5,$PDENEXT              GET NEXT VAR NAME IN LIST
         C     5,=X'FF000000'          WAS LAST ?
         BNE   VDEL110                 NO ...
         B     RETURN
         DROP  8
*
         EJECT
VDEFINE  DS    0H
*
*        FUNCTION:
*           CREATE $SNELEM AND $SVELEM FOR DEFINED SYSTEM
*           FUNCTION VARIABLES THAT NEED NOT TO BE REFRESHED
*           BEFORE A VCOPY REQUEST.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R13=A(SAVE AREA)
*           R14=RETURN ADDRESS
*           R10,R11,R12 BASE REGISTER
*
*        ON RETURN:
*           MAXCC=
*               0 ... FUNCTION COMPLETED
*               4 ... SOME VARIABLES NOT DEFINED (NO APF AUTHORIZATION)
*
*
*
         BASR  15,0
         SAVE  (14,12),,CMDVPOOL-VDEFINE
         LA    15,LSAVDEF
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         L     8,$ECTZVAR              GET BASE FOR ZSNDSECT
         LTR   8,8                     GET REQUEST NEEDED ?
         BNZ   VDEF005                 NO ...
         $CALL GNT
         L     8,$ECTZVAR              GET BASE FOR ZSNDSECT
         USING ZSNDSECT,8
*
VDEF005  DS    0H
         LA    1,0
         LA    2,ZCPUID                ZCPUID
         L     3,PSAPCCAV-PSA(0)       A(PCCA)
         LA    3,PCCACPID+3-PCCA(3)    A(SMFID)
         LA    4,9
         $CALL ASV
         LA    1,0
         LA    2,ZSMFID                ZSMFID
         L     3,16                    A(CVT)
         L     3,CVTSMCA-CVT(3)        A(SMCA)
         LA    3,SMCASID-SMCABASE(3)   A(SMFID)
         LA    4,4
         $CALL ASV
         SPACE 3
VDEF100  DS    0H
         L     6,$ECT$DA               A(DATA AREA)
         USING  $DA,6
         LA    15,4                    PRESET RETURN CODE
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BO    VDEF210                 YES ...
         MAXCC 4
         B     NOAPF
         SPACE 3
VDEF210  DS    0H                      ZIMSID
         LA    1,0
         LA    2,ZIMSID
         LA    3,$DAIMSNM
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF220  DS    0H                      ZRACFID
         LA    1,0
         LA    2,ZRACFID
         LA    3,$DARACID
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF230  DS    0H                      ZMASTER
         LA    1,0
         LA    2,ZMASTER
         LA    3,$DAPMTRM
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF240  DS    0H                      ZSECONDARY
         LA    1,0
         LA    2,ZSECOND
         LA    3,$DASMTRM
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF250  DS    0H                      ZWTOR
         LH    1,$DAROUT
         LA    2,WTOCODE
         BAS   14,DECODE
         LA    1,0
         LA    2,ZWTOR
         LA    3,WTOCODE
         LR    4,15
         $CALL ASV
         SPACE 3
VDEF260  DS    0H                      ZWTOD
         LH    1,$DADESC
         LA    2,WTODESC
         BAS   14,DECODE
         LA    1,0
         LA    2,ZWTOD
         LA    3,WTOCODE
         LR    4,15
         $CALL ASV
         SPACE 3
VDEF270  DS    0H                      ZWTOID
         LA    1,0
         LA    2,ZWTOID
         LA    3,$DAIMID
         LA    4,4
         $CALL ASV
         SPACE 3
VDEF280  DS    0H                      ZDLISAS
         LA    1,0
         LA    2,ZDLISAS
         LA    3,$DADLIJN
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF290  DS    0H                      ZDBRC
         LA    1,0
         LA    2,ZDBRC
         LA    3,$DABRCJN
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF300  DS    0H                      ZIRLM    SET TO &Z
         LA    1,0
         LA    2,ZIRLM
         LA    3,$DARLMNM
         LA    4,4
         $CALL ASV
         SPACE 3
VDEF310  DS    0H                      ZCTL
         LA    1,0
         LA    2,ZCTL
         LA    3,$DACTLJN
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF320  DS    0H                      ZJOB
         LA    1,0
         LA    2,ZJOB
         LA    3,$DANJOB
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF330  DS    0H                      ZSTEP
         LA    1,0
         LA    2,ZSTEP
         LA    3,$DANSTEP
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF340  DS    0H                      ZPGM
         LA    1,0
         LA    2,ZPGM
         LA    3,$DANPGM
         LA    4,8
         $CALL ASV
         SPACE 3
VDEF350  DS    0H                      ZTRX
         LA    1,0
         LA    2,ZTRX
         LA    3,$DATRNCD
         LA    4,8
         $CALL ASV
         SPACE 3
NOAPF    DS    0H
         LA    1,8
         LA    2,ZAPPL                 ZAPPL
         LA    3,=CL8'CMDPROF'
         LA    4,8
         $CALL ASV
         SPACE 3
         LA    1,17
         LA    2,ZMODID                ZMODID
         LA    3,0
         LA    4,0
         $CALL ASV
         SPACE 3
         LA    1,3
         LA    3,=CL2'ON'
         LA    4,2
         LA    2,Z$$AOI                Z$$AOI
         $CALL ASV
         LA    2,Z$$CMD                Z$$CMD
         $CALL ASV
         LA    2,Z$$LOG                Z$$LOG
         $CALL ASV
         LA    2,Z$$END                Z$$END
         $CALL ASV
         SPACE 3
         LA    1,3
         LA    2,ZRUN                  ZRUN
         LA    3,=CL3'N/A'
         LA    4,3
         $CALL ASV
         LA    2,ZLOG                  ZLOG
         $CALL ASV
         LA    1,256
         LA    2,ZACTION               ZACTION
         $CALL ASV
         SPACE 3
         LA    1,8
         LA    3,=CL1'0'
         LA    4,1
         LA    2,Z#TOTAL               Z#TOTAL
         $CALL ASV
         LA    2,Z#CMD                 Z#CMD
         $CALL ASV
         LA    2,Z#AOI                 Z#AOI
         $CALL ASV
         LA    2,Z#AOIIGN              Z#AOIIGNORE
         $CALL ASV
         LA    2,Z#CMDIGN              Z#CMDIGNORE
         $CALL ASV
         LA    2,Z#ON                  Z#ON
         $CALL ASV
         LA    2,Z#OFF                 Z#OFF
         $CALL ASV
         LA    2,Z#LOG                 Z#LOG
         $CALL ASV
         LA    2,Z#NOLOG               Z#NOLOG
         $CALL ASV
         LA    2,Z#FLOG                Z#FLOG
         $CALL ASV
         LA    2,Z#BAD                 Z#BAD
         $CALL ASV
         LA    2,Z#BAD                 Z#BADACT
         $CALL ASV
         LA    2,Z#OTHER               Z#OTHER
         $CALL ASV
         LA    2,Z#ERROR               Z#ERROR
         $CALL ASV
         LA    2,Z#TIMOUT              Z#TIMEOUT
         $CALL ASV
         LA    2,Z#SEGM                Z#SEGM
         $CALL ASV
         SPACE 3
         LA    1,15
         LA    3,=CL1'0'
         LA    4,1
         LA    2,Z#AREA                Z#AREA
         $CALL ASV
         LA    2,Z#DBD                 Z#DBD
         $CALL ASV
         LA    2,Z#DBS                 Z#DBS
         $CALL ASV
         LA    2,Z#LINE                Z#LINE
         $CALL ASV
         LA    2,Z#LINK                Z#LINK
         $CALL ASV
         LA    2,Z#LTERM               Z#LTERM
         $CALL ASV
         LA    2,Z#MSNAME              Z#MSNAME
         $CALL ASV
         LA    2,Z#NODE                Z#NODE
         $CALL ASV
         LA    2,Z#PGM                 Z#PGM
         $CALL ASV
         LA    2,Z#PSB                 Z#PSB
         $CALL ASV
         LA    2,Z#RTC                 Z#RTC
         $CALL ASV
         LA    2,Z#TRAN                Z#TRAN
         $CALL ASV
         SPACE 3
         LA    1,8
         LA    3,=CL1'0'
         LA    4,1
         LA    2,Z#CE                  Z#CE
         $CALL ASV
         LA    2,Z#CF                  Z#CF
         $CALL ASV
         LA    2,Z#CG                  Z#CG
         $CALL ASV
         LA    2,Z#CI                  Z#CI
         $CALL ASV
         LA    2,Z#CJ                  Z#CJ
         $CALL ASV
         LA    2,Z#CK                  Z#CK
         $CALL ASV
         LA    2,Z#CL                  Z#CL
         $CALL ASV
         SPACE 3
         LA    1,0
         LA    2,Z                     Z
         LA    3,0
         LA    4,0
         $CALL ASV
         SPACE 3
VDEFINER DS    0H
         L     13,4(13)
         RETURN (14,12),T
         EJECT
VREFRESH DS    0H
*
*        FUNCTION:
*
*           REFRESH $SVELEM FOR ALL SYSTEM FUNCTION VARIABLES
*           AS FLAGED IN SYSTEM FUNCTION TABLE
*
*        ON ENTRY:
*           R9=A($ECT)
*           R13=A(SAVE AREA)
*           R14=RETURN ADDRESS
*           R10,R11,R12 BASE REGISTER
*
*
         BASR  15,0
         SAVE  (14,12),,CMDVPOOL-VREFRESH
         LA    15,LSAVREF
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         L     8,$ECTZVAR              GET BASE FOR ZSNDSECT
         LTR   8,8                     GET REQUEST NEEDED ?
         BNZ   VREF000                 NO ...
         $CALL GNT
         L     8,$ECTZVAR              GET BASE FOR ZSNDSECT
         USING ZSNDSECT,8
*
VREF000  DS    0H
         LA    0,16
         L     14,$ECTCVT
         L     14,CVTPCCAT-CVT(14)
VREF000A DS    0H
         L     15,PCCAT00P-PCCAVT(14)
         LTR   15,15
         BNZ   VREF000B
         LA    14,4(14)
         BCT   0,VREF000A
         OI    $ECTFLG4,$ECT4EXP
         B     VREFRESR
VREF000B DS    0H
         PACK  D,PCCACPID-PCCA+3(9,15)
         CVB   1,D
         SLL   1,1
*
         LA    14,ID
VREF000C DS    0H
         L     2,0(,14)
         LTR   2,2
         BM    VREF000F
         CR    1,2
         BNE   VREF000D
         LA    0,365
         ST    0,$ECTEXPD
         OI    $ECTFLG4,$ECT4VER
         B     VREF005
VREF000D DS    0H
         LA    14,4(,14)
         B     VREF000C
*
VREF000F DS    0H
         $STCK
         B     VREFRESR
*
VREF005  DS    0H
         L     5,$ECTPCBL              ADDRESS OF PCB LIST
         L     5,0(5)                  ADDRESS OF IO PCB
         USING TPPCB,5
         SPACE 3
VREF010  DS    0H                      ZPCBTERM
         LA    1,8
         LA    2,ZPCBTERM
         LA    3,TPLTERM
         LA    4,8
         $CALL ASV
         SPACE 3
VREF020  DS    0H                      ZPCBSC
         LA    1,2
         LA    2,ZPCBSC
         LA    3,$ECTTPSC              GET STATUS CODE FROM GU
         LA    4,2
         $CALL ASV
         SPACE 3
VREF030  DS    0H                      ZPCBDATE
         MVC   DATE,=X'F021204B202020'
         ED    DATE,TPDATE+1
         LA    1,6
         LA    2,ZPCBDATE
         LA    3,DATE+1
         LA    4,6
         $CALL ASV
         SPACE 3
VREF040  DS    0H                      ZPCBTIME
         MVC   TIME,=X'F021207A20207A2020'
         ED    TIME,TPTIME
         LA    1,8
         LA    2,ZPCBTIME
         LA    3,TIME+1
         LA    4,8
         $CALL ASV
         SPACE 3
VREF050  DS    0H                      ZPCBMSG
         MVC   MSGCNT,=X'402020202120'
         L     3,TPMSG#
         CVD   3,D
         OI    D+7,X'0F'
         LA    1,MSGCNT+L'MSGCNT-1
         EDMK  MSGCNT,D+5              E.G. 00012
         LR    3,1
         LA    4,MSGCNT+L'MSGCNT
         SR    4,1
         LA    1,5
         LA    2,ZPCBMSG
         $CALL ASV
         SPACE 3
VREF060  DS    0H                      ZPCBMOD
         LA    1,8
         LA    2,ZPCBMOD
         LA    3,TPMODN
         LA    4,8
         $CALL ASV
         SPACE 3
VREF070  DS    0H                      ZPCBUSER
         LA    1,8
         LA    2,ZPCBUSER
         LA    3,TPUSERID
         LA    4,8
         $CALL ASV
         DROP  5
         SPACE 3
VREF080  DS    0H                      ZPROF
         SR    4,4
         L     15,$ECTCUPT
         LTR   15,15
         BZ    VREF081
         USING $UPT,15
         LA    3,$UPTUID
         ICM   4,B'0001',$UPTUIDL
         DROP  15
VREF081  DS    0H
         LA    1,8
         LA    2,ZPROF
         $CALL ASV
         SPACE 3
VREF090  DS    0H                      ZMODE
         TM    $ECTFLG1,$ECTAOI
         BO    VREF091
         LA    3,=C'TERMINAL'
         LA    4,8
         B     VREF092
VREF091  DS    0H
         LA    3,=C'AOI'
         LA    4,3
VREF092  DS    0H
         LA    1,8
         LA    2,ZMODE
         $CALL ASV
         SPACE 3
VREF100  DS    0H                      ZMSG
         LA    1,8
         LA    2,ZMSG
         LA    3,$ECTMSG
         LA    4,8
         $CALL ASV
         SPACE 3
         L     1,=A($CBUFLNG)          ZCMD
         LA    2,ZCMD
         L     3,$ECTCBUF              A(CBUF)
         USING $CBUF,3
         LH    4,$CBUFL                L'$CBUF
         SH    4,=H'4'
         LA    3,$CBUFDAT
         DROP  3
         $CALL ASV
         SPACE 3
VREF110  DS    0H                      ZQCMD
         LA    2,ZQCMD
         $CALL ASV
         USING $SVELEM,15
         LH    1,$SVLNG                LENGTH OF $SVDATA
         LA    2,$SVDATA
         LTR   1,1                     COMMAND IN BUFFER ?
         BZ    VREF113                 NO ...
VREF111  DS    0H
         CLI   0(2),C''''
         BNE   VREF112
         MVI   0(2),C'"'               CHANGE QUOTE TO "
VREF112  DS    0H
         LA    2,1(2)
         BCT   1,VREF111
VREF113  DS    0H
         DROP  15
         SPACE 3
VREF120  DS    0H                ZALPHA, ZNUMERIC, ZALPHANUMERIC, ZANY
         LA    1,1
         LA    2,ZALPHA
         LA    3,$ECTMA                A(MASK BYTE)
         LA    4,1
         $CALL ASV
         LA    2,ZNUMERIC
         LA    3,$ECTMN                A(MASK BYTE)
         $CALL ASV
         LA    2,ZALPHNUM
         LA    3,$ECTMAN               A(MASK BYTE)
         $CALL ASV
         LA    2,ZANY
         LA    3,$ECTMANY              A(MASK BYTE)
         $CALL ASV
         SPACE 3
VREFRESR DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=0
         EJECT
DECODE   DS    0H
*
*        FUNCTION:
*           CONVERT 16 BITS OF A BITSTRING TO THEIR RELATIVE POSITION
*           IF SET ON TO PRINTABLE CHARACTERS SEPARATED BY COMMAS.
*           E.G.    B'1011001100010000'
*                   C'1,3,4,7,8,12'
*
*        ON ENTRY:
*           R1=BITCODE (BYTE 3,4)
*           R2=A(DESTINATION FIELD)
*
*        ON RETURN:
*           R15=CURRENT LENGTH OF DESTINATION FIELD
*
*
*
         BASR  15,0
         SAVE  (14,12),,CMDVPOOL-DECODE
         LA    15,LSADEC
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         SR    3,3                     RESET CODE
         SR    4,4                     RESET LENGTH
         SLL   1,15                    SHIFT CODE LEFT
DEC010   DS    0H
         SLL   1,1                     SHIFT OUT THE LEFTMOST BIT
         LA    3,1(3)                  INCREASE CODE
         LTR   1,1
         BM    DEC020                  LEFTMOST BIT IS ON
         BZ    DEC090                  ALL BITS ARE OFF
         B     DEC010                  TEST THE NEXT
DEC020   DS    0H
         CVD   3,D                     CONVERT CODE
         OI    D+7,X'0F'
         UNPK  D(3),D+6(2)
         MVI   D+3,C','
         CLC   D(2),=C'00'             CODE SMALLER THAN 10 ?
         BNE   DEC030                  NO ...
         MVC   0(2,2),D+2              MOVE CODE & COMMA
         LA    2,2(2)                  ADJUST DESTINATION
         LA    4,2(4)                  ADJUST LENGTH
         B     DEC010                  TEST NEXT BIT
DEC030   DS    0H
         MVC   0(3,2),D+1              MOVE CODE & COMMA
         LA    2,3(2)                  ADJUST DESTINATION
         LA    4,3(4)                  ADJUST LENGTH
         B     DEC010                  TEST NEXT BIT
DEC090   DS    0H
         LTR   1,4                     LENGTH IS ZERO ?
         BZ    DEC091                  YES ...
         BCTR  1,0                     IGNORE TRAILING COMMA
DEC091   DS    0H
         LR    15,1                    RETURN L'DESTINATION
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
*
         SPACE 5
         DROP  10,11,12
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
LSAVDEF  DC    18A(0)
LSAVREF  DC    18A(0)
LSADEC   DC    18A(0)
*
FF       EQU   X'FF'
*
MAXCC    DS    F
*
D        DS    D
CPPLA    DS    A
*
DATE     DC    CL7' '
TIME     DC    CL9' '
MSGCNT   DC    CL6' '
IMSID    DS    CL8
RACID    DS    CL8
DESC     DS    H
ROUT     DS    H
IMID     DS    CL4
DLIJN    DS    CL8
DBRCJN   DS    CL8
RLMNM    DS    CL4
CTLJN    DS    CL8
         ENTRY MTOCNTNM
MTOCNTNM EQU   *
PMTRM    DS    CL8
SMTRM    DS    CL8
NJOB     DS    CL8
NSTEP    DS    CL8
NPGM     DS    CL8
         ENTRY TRANCODE
TRANCODE EQU   *
TRNCD    DS    CL8
WTOCODE  DS    CL39
WTODESC  DS    CL39
*
ID       DS    0F
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0'
         DC    F'0',F'-1'
*
UPDT     DC    A(TSVEUPDT)             UPDATE OR CREATE A CLIST VAR VAL
NOIMP    DC    A(TSVNOIMP)             RETURN A CLIST VAR VALUE ONLY
NAMEPTR  DC    A(0)                    POINTER TO VARIABLE NAME
NAMELEN  DC    A(0)                    LENGTH OF VARIABLE NAME
VALUEPTR DC    A(0)                    POINTER TO VARIABLE VALUE
VALUELEN DC    A(0)                    LENGTH OF VARIABLE VALUE
TOKEN    DC    A(0)                    TOKEN (UNUSED HERE)
*
ZVARS    DC    C'ZVARIABLES'           NUMBER OF MAX VARS TO COPY
ZVAR     DC    C'ZVARIABLE.....'
ZVARL    DC    A(0)
ZTYP     DC    C'ZVARTYPE.....'
ZTYPL    DC    A(0)
ZVAL     DC    C'ZVALUE.....'
ZVALL    DC    A(0)
ZSUFFIX  DC    P'00000'
MSUFFIX  DC    P'00000'
SUFFIX   DC    CL6' '
*
CTL      DC    C'CTL'
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(0)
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
         EJECT
*---------------------------------------------------------------------*
*        COMMAND SYNTAX
*---------------------------------------------------------------------*
*
*     CMD   *VPUT     (NAMELIST)  SHARED
*           *VGET                 PROFILE
*           *VDELETE              ASIS
*
*
*     CMD   *VLIST                SHARED
*                                 PROFILE
*                                 FUNCTION
*                                 ALL
*                                 DELETED
         SPACE 5
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLVPG   IKJPARM DSECT=VPGPDL
*
VARNAME  IKJIDENT 'VARIABLE NAME',LIST,UPPERCASE,                      X
               PROMPT='VARIABLE NAME LIST',                            X
               FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=252
*
VARTYPE  IKJKEYWD DEFAULT='ASIS'
         IKJNAME 'ASIS'
         IKJNAME 'SHARED'
         IKJNAME 'PROFILE'
*
         IKJENDP
         SPACE 5
PPLVLIST IKJPARM DSECT=VLISTPDL
*
POOLTYPE IKJKEYWD DEFAULT='ALL'
         IKJNAME 'ALL'
         IKJNAME 'SHARED'
         IKJNAME 'PROFILE'
         IKJNAME 'FUNCTION'
         IKJNAME 'DELETED'
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        LITERAL POOL
*---------------------------------------------------------------------*
         LTORG
*
         EJECT
CMDVPGVT CSECT
*
*        FUNCTION:
*           ISSUE GETMAIN FOR A NEW $SVTAB BLOCK, INITIALIZE THE
*           TABLE HEADER AND PUT IT IN THE $SVTAB CHAIN.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R13=A(SAVE AREA)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=A($SVTAB)
*           R0-R14 UNCHANGED
*
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPGVT
         LR    10,15
         USING CMDVPGVT,10
         USING $ECT,9
         LA    15,LSAGSVT
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
         LTR   15,15                   AMODE 31 ?
         BM    GSVTA31                 YES ... IF HIGHORDER IS ON
GSVTA24  DS    0H                      ISSUE GETMAIN IN AMODE24
         GETMAIN RU,BNDRY=PAGE,LOC=BELOW,LV=$SVTABL,SP=0
         B     GSVTANY
GSVTA31  DS    0H                      ISSUE GETMAIN IN AMODE31
         GETMAIN RU,BNDRY=PAGE,LOC=ANY,LV=$SVTABL,SP=0
GSVTANY  DS    0H
         LR    15,1                    SAVE ADDRESS OF $SVTAB
         LR    0,15
         XR    1,1
         LR    2,15
         L     3,=A($SVTABL)
         MVCL  2,0                     CLEAR $SVTAB
*
         USING $SVTAB,15
         MVC   $SVTID,=CL8'$SVTAB'
         L     1,=A($SVTABL)
         ST    1,$SVTLNG
         LA    0,$SVTHLNG              LENGTH OF PREFIX
         ST    0,$SVTUSE               SET USED BYTES
         XC    $SVTFRE,$SVTFRE         SET UNUSED BYTES
         DROP  15
*
         SR    0,0
         L     14,$ECTSVTA
         LTR   14,14                   FIRST $SVTAB ?
         BNZ   GSVT010                 NO ...
         ST    15,$ECTSVTA             PUT $SVTAB IN CHAIN
         B     GET$SVTR
GSVT010  DS    0H
         USING $SVTAB,14
         C     0,$SVTNXT               LAST IN CHAIN ?
         BE    GSVT020                 YES ...
         L     14,$SVTNXT
         B     GSVT010
GSVT020  DS    0H
         ST    15,$SVTNXT              PUT $SVTAB IN CHAIN
         DROP  14
*
GET$SVTR DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DROP  9,10
*
LSAGSVT  DC    18A(0)
         LTORG
*
         EJECT
CMDVPGNT CSECT
*
*        FUNCTION:
*           ISSUE GETMAIN FOR A NEW $SNTAB BLOCK, INITIALIZE THE
*           TABLE HEADER AND PUT IT IN THE $SNTAB CHAIN.
*
*        ON ENTRY:
*           R9=A($ECT)
*           R13=A(SAVE AREA)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=A($SNTAB)
*           R0-R14 UNCHANGED
*
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPGNT
         LR    10,15
         USING CMDVPGNT,10
         USING $ECT,9
         LA    15,LSAGSNT
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
         LTR   15,15                   AMODE 31 ?
         BM    GSNTA31                 YES ... IF HIGHORDER IS ON
GSNTA24  DS    0H                      ISSUE GETMAIN IN AMODE24
         GETMAIN RU,BNDRY=PAGE,LOC=BELOW,LV=$SVTABL,SP=0
         B     GSNTANY
GSNTA31  DS    0H                      ISSUE GETMAIN IN AMODE31
         GETMAIN RU,BNDRY=PAGE,LOC=ANY,LV=$SVTABL,SP=0
GSNTANY  DS    0H
         LR    15,1                    SAVE ADDRESS OF $SNTAB
         LR    0,15
         XR    1,1
         LR    2,15
         L     3,=A($SNTABL)
         MVCL  2,0                     CLEAR $SNTAB
*
         USING $SNTAB,15
         MVC   $SNTID,=CL8'$SNTAB'
         MVC   $SNTLNG,=A($SNTABL)
         LA    0,$SNTHLNG              LENGTH OF PREFIX
         ST    0,$SNTUSE
*
         SR    0,0
         L     14,$ECTSNTA
         LTR   14,14                   FIRST $SNTAB ?
         BNZ   GSNT010                 NO ...
         ST    15,$ECTSNTA             PUT $SNTAB IN CHAIN
         L     1,=V(ZSNCSECT)
         LM    0,1,0(1)                ADDR & LENGTH OF SNTAB ELEMENTS
         LA    2,$SNELFST
         ST    2,$ECTZVAR              SET ADDR OF ZSNDSECT
         L     3,$SNTUSE
         AR    3,1                     GET LENGTH OF USED SPACE
         ST    3,$SNTUSE               AND SAVE BACK
         LR    3,1
         MVCL  2,0                     MOVE ZSNCSECT TO $SNTAB
         B     GET$SNTR
         DROP  15
GSNT010  DS    0H
         USING $SNTAB,14
         C     0,$SNTNXT               LAST IN CHAIN ?
         BE    GSNT020                 YES ...
         L     14,$SNTNXT
         B     GSNT010
GSNT020  DS    0H
         ST    15,$SNTNXT              PUT $SNTAB IN CHAIN
         DROP  14
*
GET$SNTR DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DROP  9,10
*
LSAGSNT  DC    18A(0)
         LTORG
*
         EJECT
CMDVPASV CSECT
*
*        FUNCTION:
*           ADD OR UPDATE A $SVELEM FOR A GIVEN $SNELEM. IF UPDATE
*           IS PERFORMED AND THE SIZE OF THE $SVELEM IS INSUFFICIENT,
*           THE $SVELEM IS CLEARED AND MARKED AS REUSABLE OR FRAGMENTED
*           SPACE IN THE $SVTAB. IF NO $SVTAB BLOCK WITH SUFFICIENT
*           SPACE IS FOUND, A REQUEST FOR A NEW BLOCK IS DONE.
*
*        ON ENTRY:
*           R1=LENGTH OF $SVDATA TO RESERVE OR ZERO
*           R2=A($SNELEM)
*           R3=A(VARIABLE VALUE)
*           R4=LENGTH OF VARIABLE VALUE
*           R9=A($ECT)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=A($SVELEM)
*           R0-R14 UNCHANGED
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPASV
         LR    10,15
         USING CMDVPASV,10
         USING $ECT,9
         LA    15,LSAASVE
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
         USING $SNELEM,2
*
         TM    $SNFLG2,$SN2FLNG        VALUE HAS FIXED LENGTH ?
         BO    ASVE030                 YES ...
*
         LA    4,0(4,3)                POINT AFTER FIELD
ASVE010  DS    0H
         CR    3,4                     CURRENT IS START OF FIELD ?
         BE    ASVE020                 YES ... FIELD IS EMPTY
         BCTR  4,0                     DECREASE CURRENT
         CLI   0(4),C' '               IS BYTE EMPTY ?
         BNH   ASVE010                 YES ... PROCESS NEXT BYTE
         LA    4,1(4)                  ADJUST EXEC. LENGTH TO REAL
ASVE020  DS    0H
         SR    4,3                     COMPUTE LENGTH OF FIELD
*
ASVE030  DS    0H
         LTR   1,1                     $SVDATA HAS PRESET LENGTH ?
         BZ    ASVE031                 NO ...
         CR    1,4                     PRESET LENGTH SUFFICIENT ?
         BNL   ASVE040                 YES ...
ASVE031  DS    0H
         LR    1,4                     GET REQUIRED LENGTH FOR $SVDATA
*
ASVE040  DS    0H
         LA    1,4(1)                  ADD LENGTH OF HEADER
         CH    1,=H'4'                 LENGTH BELOW LIMIT ?
         BH    ASVE041                 NO ...
         LA    1,5
ASVE041  DS    0H
         L     5,$SNSVEA               GET POINTER TO $SVELEM
         USING $SVELEM,5
         LTR   5,5                     IS A $SVELEM ASSIGNED ?
         BZ    ASVE200                 NO ... ADD THE ELEMENT TO $SVTAB
         TM    $SNFLG2,$SN2FLNG        VALUE HAS FIXED LENGTH ?
         BNO   ASVE042                 NO ...
         LH    1,$SVELNG               GET FIXED LENGTH
         B     ASVE411
ASVE042  DS    0H
         CH    1,$SVELNG               $SVELEM HAS SUFFICIENT LENGTH ?
         BNH   ASVE410                 YES ...
         TM    $SNFLG2,$SN2MLNG        VALUE WITH MAX LENGTH ?
         BNO   ASVE044                 NO ...
         LH    1,$SVELNG               GET MAX LENGTH
         LR    4,1
         SH    4,=H'4'
         B     ASVE410
*
ASVE044  DS    0H
         LR    0,1                     SAVE LENGTH
         LA    1,$SNELEM
         $CALL DVE
         LR    1,0                     RESTORE LENGTH
*
ASVE200  DS    0H                      SEARCH A FREE SPACE IN $SVTAB
         L     8,$ECTSVTA              A(FIRST $SVTAB)
         LTR   8,8                     $SVTAB ALLOCATED ?
         BZ    ASVE300                 NO ...
         USING $SVTAB,8
*
ASVE210  DS    0H                      TRY TO REUSE AN UNUSED $SVELEM
         C     1,$SVTFRE               REQ. LENGTH > TOTAL FRAGM. ?
         BH    ASVE299                 YES ... SCAN NEXT $SVTAB
         LH    5,$SVTFFRE              GET OFFSET TO FIRST $FRELEM
         LTR   5,5                     OFFSET = ZERO ?
         BNZ   ASVE211                 NO ...
         XC    $SVTFRE,$SVTFRE
         B     ASVE299
ASVE211  DS    0H
         LA    5,0(5,8)                GET ADDRESS OF $FRELEM
         LA    7,5                     PRESET SHORT LENGTH
         CLI   $FRELNG5,X'FF'          SHORT $FRELEM ?
         BE    ASVE212                 YES ...
         LH    7,$FRELNG               GET LENGTH OF $FRELEM
ASVE212  DS    0H
         CR    1,7                     $FRELEM HAS SUFFICIENT LENGTH ?
         BH    ASVE290                 NO ...
         BE    ASVE230                 BRANCH IF LENGTH IS EQUAL ?
ASVE220  DS    0H
         LA    14,5(0,7)               L'FRELEM + L'SHORT $FRELEM
         CR    1,14                    $FRELEM CAN BE SPLIT ?
         BNL   ASVE221                 YES ...
         LR    1,7                     SET REQ. LENGTH TO L'$FRELEM
         B     ASVE230                    AND USE THE WHOLE $FRELEM
ASVE221  DS    0H                      SPLIT $FRELEM
         LH    14,$FRELNG
         SR    14,1                    GET NEW LENGTH OF $FRELEM
         STH   14,$FRELNG
         LA    5,0(14,5)               GET A(SPLITTED $SVELEM)
         B     ASVE409
         SPACE 3
ASVE230  DS    0H                      UNCHAIN $FRELEM
         LH    0,=H'-1'                END OF CHAIN INDICATOR
         LH    14,$FRNXT
         LH    15,$FRPRV
         CR    14,0                    LAST IN CHAIN ?
         BE    ASVE232                 YES ...
         STH   15,$FRPRV-$FRELEM(14,8)    SET PREV IN NEXT
         CR    15,0                    FIRST IN CHAIN ?
         BE    ASVE234                 YES ...
         STH   14,$FRNXT-$FRELEM(15,8)    SET NEXT IN PREV
         B     ASVE240
ASVE232  DS    0H
         CR    15,0                    THIS IS THE ONLY $FRELEM ?
         BE    ASVE233                 YES ...
         STH   15,$SVTLFRE             SET OFFSET TO LAST IN CHAIN
         STH   0,$FRNXT-$FRELEM(15,8)  SET 'END OF CHAIN' IN PREV
         B     ASVE240
ASVE233  DS    0H
         XC    $SVTFFRE,$SVTFFRE       CLEAR CHAIN ANCHORS
         XC    $SVTLFRE,$SVTLFRE
         B     ASVE240
ASVE234  DS    0H
         STH   14,$SVTFFRE             SET OFFSET TO FIRST IN CHAIN
         STH   0,$FRPRV-$FRELEM(14,8)  SET 'END OF CHAIN' IN NEXT
ASVE240  DS    0H
         L     0,$SVTFRE
         SH    0,$FRELNG               DECREASE UNUSABLE BYTE COUNT
         ST    0,$SVTFRE
         B     ASVE409
         SPACE 3
ASVE290  DS    0H                      $FRELEM IS TO SMALL
         LH    5,$FRNXT                GET OFFSET OFF NEXT $FRELEM
         CH    5,=H'-1'                LAST $FRELEM IN CHAIN ?
         BNE   ASVE211                 NO ...
         SPACE 3
ASVE299  DS    0H
         L     0,=A($SVTABL)           L'$SVTAB
         S     0,$SVTUSE                 - USED BYTES
         CR    1,0                     SUFFICIENT UNUSED BYTES ?
         BNH   ASVE400                 YES ...
         SPACE 3
         L     8,$SVTNXT               GET CHAIN POINTER
         LTR   8,8                     THIS $SVTAB IS LAST IN CHAIN ?
         BNZ   ASVE210                 NO ...
*
ASVE300  DS    0H
         $CALL GVT                     REQUEST A NEW $SVTAB BLOCK
         LR    8,15                    LOAD ADDRESS OF NEW $SVTAB
*
ASVE400  DS    0H                      SUFFICIENT SPACE IN $SVTAB
         LA    5,$SVTAB
         A     5,$SVTUSE               GET ADDRESS OF NEW $SVELEM
         L     0,$SVTUSE
         AR    0,1                     ADD LENGTH OF NEW ELEMENT
         ST    0,$SVTUSE
ASVE409  DS    0H
         ST    5,$SNSVEA               SET ADDRESS OF $SVELEM
         STH   1,$SVELNG
ASVE410  DS    0H
         STH   4,$SVLNG
ASVE411  DS    0H
         LA    0,$SVDATA
         SH    1,=H'4'
         LR    14,3
         LR    15,4
         ICM   15,B'1000',=X'40'
         MVCL  0,14                    SET VARIABLE VALUE
         LA    15,$SVELEM
         DROP  2,5,8
*
ADD$SVER DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DROP  9,10
*
LSAASVE  DC    18A(0)
         LTORG
*
         EJECT
CMDVPDVE CSECT
*
*        FUNCTION:
*           DELETE A $SVELEM FOR A GIVEN $SNELEM.
*           THE $SVELEM IS CLEARED AND MARKED AS REUSABLE OR FRAGMENTED
*           SPACE IN THE $SVTAB.
*               DELETED $SVELEM'S ARE CONVERTED TO $FRELEM'S AND
*           MAINTAINED IN A QUEUE ANCHORED IN THE $SVTAB HEADER. THE
*           $FRELEM'S ARE CONNECTED IF POSSIBLE.
*
*
*        ON ENTRY:
*           R1=A($SNELEM)
*           R9=A($ECT)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=RETURN CODE
*           R0-R14 UNCHANGED
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPDVE
         LR    10,15
         USING CMDVPDVE,10
         USING $ECT,9
         LA    15,LSADSVE
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
         USING $SNELEM,1
*
         L     5,$SNSVEA               GET POINTER TO $SVELEM
         LTR   5,5
         BZ    DEL$SVER
         USING $SVELEM,5
         XC    $SNSVEA,$SNSVEA         REMOVE ASSIGNMENT FROM $SNELEM
         DROP  1
$SVT     EQU   8                       BASE REGISTER OF $SVTAB
         L     $SVT,$ECTSVTA           START ADDRESS OF $SVTAB
         USING $SVTAB,$SVT
         LTR   $SVT,$SVT
         BNZ   DSVE010
*        MAXCC 20              *** NO $SVTAB ALLOCATED ***
         B     DEL$SVER
DSVE010  DS    0H
         LA    14,$SVTAB
         A     14,$SVTLNG              END ADDRESS OF $SVTAB
         CR    $SVT,5                  A($SVTAB) GT A($SVELEM) ?
         BH    DSVE012                 YES ...
         CR    5,14                    $SVELEM IS IN THIS $SVTAB ?
         BL    DSVE014                 YES ...
DSVE012  DS    0H
         L     $SVT,$SVTNXT            GET A(NEXT $SVTAB)
         LTR   $SVT,$SVT               IS IT AVAILABLE ?
         BNZ   DSVE010                 YES ...
*        MAXCC 20              *** NO $SVTAB FOR $SVELEM FOUND ***
         B     DEL$SVER
         SPACE 3
DSVE014  DS    0H                      $SVTAB FOR $SVELEM LOCATED
         LA    0,$SVTAB
         A     0,$SVTUSE
         SH    0,$SVELNG
         CR    0,5                     $SVELEM IS LAST IN BLOCK ?
         BNE   DSVE040                 NO ...
         SPACE 5
DSVE030  DS    0H                      $SVELEM IS LAST IN BLOCK
         LH    6,$SVTLFRE
         LA    6,0(6,$SVT)             GET ADDRESS OF LAST $FRELEM
         LA    7,5                     GET SHORT LENGTH
         CLI   $FRELNG5-$FRELEM(6),X'FF'
         BE    DSVE032
         LH    7,$FRELNG-$FRELEM(6)    GET LENGTH OF LAST $FRELEM
DSVE032  DS    0H
         LA    0,0(6,7)                POINT AFTER LAST $FRELEM
         CR    0,5                     PREV $FRELEM TO CONCAT ?
         BNE   DSVE036                 NO ...
         CLC   $FRPRV-$FRELEM(2,6),=H'-1'   THE ONLY $FRELEM ?
         BNE   DSVE034                 NO ...
         XC    $SVTFFRE,$SVTFFRE       CLEAR FORWARD CHAIN
         XC    $SVTLFRE,$SVTLFRE       CLEAR BACKWARD CHAIN
         XC    $SVTFRE,$SVTFRE         RESET UNUSABLE SPACE
         AH    7,$SVELNG               GET TOTAL ELEMENT LENGTH
         B     DSVE037
DSVE034  DS    0H
         LH    1,$FRPRV-$FRELEM(6)     GET PREVIOUS OF LAST $FRELEM
         STH   1,$SVTLFRE              SAVE AS OFFSET TO LAST $FRELEM
         LH    0,=H'-1'
         STH   0,$FRNXT-$FRELEM(1,$SVT)  SET END OF CHAIN
         L     0,$SVTFRE               GET FRAGMENTED SPACE LENGTH
         SR    0,7                     SUBTRACT LENGTH OF LAST $FRELEM
         ST    0,$SVTFRE               DECREASE FRAGMENTED SPACE COUNT
         AH    7,$SVELNG               GET LENGTH OF CONCAT $FRELEMS
         B     DSVE037
DSVE036  DS    0H                      CLEAR SINGLE $FRELEM
         LA    6,$SVELEM
         LH    7,$SVELNG
DSVE037  DS    0H                      CLEAR CONCATENATED $FRELEM'S
         L     0,$SVTUSE
         SR    0,7
         ST    0,$SVTUSE               DECREASE USED BYTES COUNT
         LR    0,6
         SR    1,1
         MVCL  6,0                     RESET TO X'00'
         B     DEL$SVER
         SPACE 5
DSVE040  DS    0H                      DEL OF $SVELEM INCR. FRAGM.SPACE
         L     0,$SVTFRE               GET FRAGMENTED SPACE COUNT
         AH    0,$SVELNG               ADD LENGTH OF $SVELEM
         ST    0,$SVTFRE
         MVI   $FRELNG5,X'FF'          SET SMALL LENGTH
         LH    4,$SVELNG               GET LENGTH OF $SVELEM
         CH    4,=H'5'                 SMALL $SVELEM ?
         BE    DSVE041                 YES ...
         LA    2,$SVDATA
         LH    3,$SVELNG
         SH    3,=H'4'
         LR    0,2
         SR    1,1
         MVCL  2,0                     RESET LARGE $SVELEM TO X'00'
         MVC   $FRELNG,$SVELNG         SET LENGTH
DSVE041  DS    0H
         XC    $FRNXT,$FRNXT
         XC    $FRPRV,$FRPRV           $SVELEM IS CONVERTED TO $FRELEM
         LA    6,$SVELEM
         SR    6,$SVT                  GET OFFSET OF CURRENT $FRELEM
         SPACE 3
         CLC   $SVTFFRE,=H'0'          IS THIS THE FIRST $FRELEM ?
         BNE   DSVE060                 NO ...
         SPACE 3
DSVE050  DS    0H                      THIS IS FIRST $FRELEM
         MVC   $FRNXT,=H'-1'           SET CHAIN POINTER
         MVC   $FRPRV,=H'-1'
         STH   6,$SVTFFRE              SET $FRELEM QUEUE FORWARD PTR
         STH   6,$SVTLFRE              SET $FRELEM QUEUE BACKWARD PTR
         B     DEL$SVER
         SPACE 3
DSVE060  DS    0H
         CH    6,$SVTFFRE              NEW $FRELEM  FIRST IN CHAIN ?
         BL    DSVE080                 YES ...
         CH    6,$SVTLFRE              NEW $FRELEM  LAST IN CHAIN ?
         BH    DSVE090                 YES ...
*
PRV      EQU   7                       OFFSET TO PREVIOUS $FRELEM
CUR      EQU   6                       OFFSET TO CURRENT (NEW) $FRELEM
NXT      EQU   3                       OFFSET TO NEXT $FRELEM
*
         LH    PRV,$SVTFFRE            GET OFFSET TO FIRST $FRELEM
DSVE062  DS    0H
         LH    NXT,$FRNXT-$FRELEM(PRV,$SVT) OFFSET TO NEXT
         CR    CUR,NXT                 NEW OFF > NEXT OFF ?
         BL    DSVE063
         LR    PRV,NXT
         B     DSVE062
DSVE063  DS    0H
         LA    1,0(PRV,$SVT)           GET ADDR OF PREV $FRELEM
         LA    2,5
         CLI   $FRELNG5-$FRELEM(1),X'FF'       SHORT $FRELEM ?
         BE    DSVE064
         LH    2,$FRELNG-$FRELEM(1)     GET LENGTH OF $FRELEM
DSVE064  DS    0H
         LA    0,0(2,PRV)              OFFSET AFTER PREV $FRELEM
         CR    0,CUR                   $FRELEM TO BE CONNECTED ?
         BE    DSVE065                 YES ...
         STH   CUR,$FRNXT-$FRELEM(PRV,$SVT)
         STH   PRV,$FRPRV-$FRELEM(CUR,$SVT)
         B     DSVE070
DSVE065  DS    0H
         AR    2,4                     ADD LENGTH OF LAST AND CURRENT
         STH   2,$FRELNG-$FRELEM(PRV,$SVT)  SET NEW LENGTH
         XC    $FRNXT,$FRNXT           CLEAR CURRENT $FRELEM
         XC    $FRPRV,$FRPRV
         MVI   $FRELNG5,X'00'
         CH    4,=H'5'
         BE    DSVE066
         XC    $FRELNG,$FRELNG
DSVE066  DS    0H
         LR    CUR,PRV                 SET CUR TO CHAINED PRV
         LR    4,2                     SET NEW LENGTH
DSVE070  DS    0H
         LA    1,0(4,CUR)              OFFSET AFTER NEW $FRELEM
         CR    1,NXT                   NEXT IS $FRELEM TO BE CHAINED ?
         BE    DSVE071                 YES ...
         STH   NXT,$FRNXT-$FRELEM(CUR,$SVT)
         STH   CUR,$FRPRV-$FRELEM(NXT,$SVT)
         B     DEL$SVER
DSVE071  DS    0H
         LA    1,0(NXT,$SVT)           GET ADDR OF NEXT $FRELEM
         LA    2,5
         CLI   $FRELNG5-$FRELEM(1),X'FF'   SHORT $FRELEM ?
         BE    DSVE072
         LH    2,$FRELNG-$FRELEM(1)    GET LENGTH OF $FRELEM
DSVE072  DS    0H
         AR    2,4                     ADD LENGTH OF LAST AND CURRENT
         STH   2,$FRELNG-$FRELEM(CUR,$SVT)  SET NEW LENGTH
         LH    0,$FRNXT-$FRELEM(NXT,$SVT)
         STH   0,$FRNXT-$FRELEM(CUR,$SVT)
         XC    $FRNXT-$FRELEM(L'$FRNXT,1),$FRNXT-$FRELEM(1)
         XC    $FRPRV-$FRELEM(L'$FRPRV,1),$FRPRV-$FRELEM(1)
         MVI   $FRELNG5-$FRELEM(1),X'00'
         CH    4,=H'5'
         BE    DSVE073
         XC    $FRELNG-$FRELEM(L'$FRELNG,1),$FRELNG-$FRELEM(1)
DSVE073  DS    0H
         LH    1,$FRNXT-$FRELEM(CUR,$SVT)   GET OFFSET TO NEXT $FRELEM
         CH    1,=H'-1'                CONECTED NXT WAS LAST $FRELEM ?
         BNE   DSVE074                 NO ...
         STH   CUR,$SVTLFRE            SET NEW LAST $FRELEM
         B     DEL$SVER
DSVE074  DS    0H
         LA    1,0(1,$SVT)
         STH   CUR,$FRPRV-$FRELEM(1)
         B     DEL$SVER
         SPACE 3
DSVE080  DS    0H                      NEW $FRELEM IS FIRST IN CHAIN
         MVC   $FRPRV,=H'-1'           SET CHAIN POINTER
         LH    NXT,$SVTFFRE            GET OFFSET TO FIRST $FRELEM
         STH   CUR,$SVTFFRE
         LA    0,0(4,CUR)              POINT AFTER NEW $FRELEM
         CR    0,NXT                   $FRELEM TO CONNECT?
         BE    DSVE081                 YES ...
         STH   NXT,$FRNXT              SET CHAIN POINTER
         STH   CUR,$FRPRV-$FRELEM(NXT,$SVT)
         B     DEL$SVER
         SPACE 3
DSVE081  DS    0H
         LH    1,$FRNXT-$FRELEM(NXT,$SVT)
         STH   1,$FRNXT
         CH    1,=H'-1'                FIRST $FRELEM WAS LAST IN CHAIN?
         BNE   DSVE082                 NO ...
         STH   CUR,$SVTLFRE            FIRST $FRELEM IS THE LAST TOO
         B     DSVE083
DSVE082  DS    0H
         STH   CUR,$FRPRV-$FRELEM(1,$SVT)
DSVE083  DS    0H
         SR    0,0
         STH   0,$FRNXT-$FRELEM(NXT,$SVT) CLEAR CONNECTED $FRELEM
         STH   0,$FRPRV-$FRELEM(NXT,$SVT)
         LA    1,0(NXT,$SVT)           GET A($FRELEM)
         LA    2,5
         CLI   $FRELNG5-$FRELEM(1),X'FF'    SHORT $FRELEM ?
         BE    DSVE084                 YES ...
         LH    2,$FRELNG-$FRELEM(NXT,$SVT)
         STCM  0,B'0011',$FRELNG-$FRELEM(1)  CLEAR LENGTH
DSVE084  DS    0H
         STCM  0,B'0001',$FRELNG-$FRELEM(1)  CLEAR SHORT LENGTH
         AR    4,2
         STH   4,$FRELNG
         B     DEL$SVER
         SPACE 3
DSVE090  DS    0H                      NEW $FRELEM IS LAST IN CHAIN
         LH    PRV,$SVTLFRE            GET OFFSET TO LAST $FRELEM
         LA    1,0(PRV,$SVT)           GET ADDR OF LAST $FRELEM
         LA    2,5
         CLI   $FRELNG5-$FRELEM(1),X'FF'       SHORT $FRELEM ?
         BE    DSVE092
         LH    2,$FRELNG-$FRELEM(PRV,$SVT) GET LENGTH OF $FRELEM
DSVE092  DS    0H
         LA    0,0(2,PRV)              OFFSET AFTER LAST $FRELEM
         CR    0,CUR                   $FRELEM TO BE CONNECTED ?
         BE    DSVE094                 YES ...
         MVC   $FRNXT,=H'-1'           SET CHAIN POINTER
         STH   PRV,$FRPRV              SET CHAIN POINTER IN CURRENT
         STH   CUR,$SVTLFRE            SET OFFSET TO NEW LAST $FRELEM
         STH   CUR,$FRNXT-$FRELEM(PRV,$SVT) SET CHAIN POINTER IN LAST
         B     DEL$SVER
DSVE094  DS    0H
         AR    2,4                     ADD LENGTH OF LAST AND CURRENT
         STH   2,$FRELNG-$FRELEM(PRV,$SVT) SET NEW LENGTH
         XC    $FRNXT,$FRNXT
         XC    $FRPRV,$FRPRV
         MVI   $FRELNG5,X'00'
         CH    4,=H'5'
         BE    DEL$SVER
         XC    $FRELNG,$FRELNG
         SPACE 3
         DROP  5,$SVT
*
DEL$SVER DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=0
         DROP  9,10
*
LSADSVE  DC    18A(0)
         LTORG
*
         EJECT
CMDVPASD CSECT
*
*        FUNCTION:
*           INCREMENT OR DECREMENT THE VALUE OF A DEFINED VARIABLE
*           BY A GIVEN VALUE. THE DATATYPE OF THE VARIABLE MUST BE
*           NUMERIC.
*
*        ON ENTRY:
*           R1=VALUE  (31 BIT + SIGN)
*           R2=A($SNELEM)
*           R9=A($ECT)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=RETURN CODE
*           R0-R14 UNCHANGED
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPASD
         LR    10,15
         USING CMDVPASD,10
         USING $ECT,9
         LA    15,LSAASVD
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
         USING $SNELEM,2
*
         CVD   1,PL8                   CONVERT VALUE
         ZAP   P16,=P'0'
         L     3,$SNSVEA               GET A($SVELEM)
         LTR   3,3                     IS A VALUE ASSIGNED ?
         BZ    ASVD100                 NO ...
         USING $SVELEM,3
         CLC   $SVLNG,=H'0'            NULL VALUE ASSIGNED ?
         BE    ASVD100                 YES ...
         SPACE 5
ASVD010  DS    0H                      VERIFY DATATYPE OF VAR.
         LH    4,$SVLNG
         LA    5,$SVDATA
         ICM   6,B'1000',=X'F0'        PRESET PLUS SIGN
         ICM   7,B'1000',=X'40'        SET FLIP FLOP MASK
         DROP  3
ASVD011  DS    0H
         CLI   0(5),C'+'               PLUS SIGN ?
         BE    ASVD013                 YES ...
         CLI   0(5),C'-'               MINUS SIGN ?
         BE    ASVD012                 YES ...
         B     ASVD020
ASVD012  DS    0H
         XR    6,7                     SET SIGN (FLIP FLOP)
ASVD013  DS    0H
         LA    5,1(5)
         BCT   4,ASVD011
         B     ASVD100                 VALUE IS ZERO !!
ASVD020  DS    0H
         LR    14,4                    REMAINING LENGTH
         LR    15,5                    A(FIRST DIGIT)
ASVD021  DS    0H
         CLI   0(5),C'0'               DIGIT IN RANGE ?
         BL    ADD$SVDR                NO ...
         CLI   0(5),C'9'               DIGIT IN RANGE ?
         BH    ADD$SVDR                NO ...
ASVD022  DS    0H
         LA    5,1(5)
         BCT   4,ASVD021
         BCTR  5,0                     ADDRESS OF LAST DIGIT
         ICM   4,B'1000',0(5)          LOAD ZONED DIGIT
         SLL   4,4                     CLEAR ZONE
         SRL   4,4
         OR    4,6                     MERGE SIGN & NUMERIC
         STCM  4,B'1000',0(5)          STORE SIGNED DIGIT
ASVD030  DS    0H                      &DATATYPE(&VAR) = NUM
         BCTR  14,0
         CH    14,=H'15'               LENGTH EXCEEDS MAXIMUM ?
         BNH   ASVD031                 NO ...
         LA    14,15                   RESET LENGTH
ASVD031  DS    0H                      &DATATYPE(&VAR) = NUM
         EX    14,PACKVAR
         SPACE 3
ASVD100  DS    0H
         AP    P16,PL8
         MVC   ZONED,ASVDMASK
         LA    1,ZONED+L'ZONED-1       FORCED SIGNIFICANT DIGIT
         EDMK  ZONED,P16
         BNM   ASVD200
         BCTR  0,1
ASVD200  DS    0H
         LR    3,1                     RELOAD A(VALUE)
         SR    1,1
         LA    4,ZONED+L'ZONED
         SR    4,3                     GET LENGTH
         $CALL ASV
*
         DROP  2
*
ADD$SVDR DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=0
*
PACKVAR  PACK  P16,0(0,15)
         DROP  9,10
*
LSAASVD  DC    18A(0)
         DS    0D
PL8      DC    PL8'0'
P16      DC    P'1234567890123456'
ZONED    DS    CL18
ASVDMASK DC    X'602020202020202020202020202020202120'
         LTORG
*
         EJECT
CMDVPASN CSECT
*
*        FUNCTION:
*           IF NO $SNELEM FOR A VARIABLE NAME IS FOUND IN THE $SNTAB,
*           A $SNELEM IS ADDED TO THE LAST $SNTAB ON CHAIN.
*           IF NO $SNTAB BLOCK IS ALLOCATED OR THE LAST BLOCK HAS
*           INSUFFICENT SPACE, A REQUEST FOR A NEW BLOCK IS DONE.
*           IF THE $SNELEM FOR A SPECIFIED VARIABLE IS FOUND IN ANY
*           $SNTAB, THE ADDRESS OF THE $SNELEM IS RETURNED.
*
*
*        ON ENTRY:
*           R1=LENGTH OF VARIABLE NAME
*           R2=A(VARIABLE NAME)
*           R9=A($ECT)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=A($SNELEM)
*           R0-R14 UNCHANGED
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPASN
         LR    10,15
         USING CMDVPASN,10
         USING $ECT,9
         LA    15,LSAASNE
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
ASNE010  DS    0H
         SR    6,6                     RESET $SNELEM WITH $SN2LAST
         SR    7,7                     RESET $SNTAB CANDIDATE
         L     8,$ECTSNTA              A(FIRST $SNTAB)
         LTR   8,8                     $SNTAB ALLOCATED ?
         BNZ   ASNE012                 YES ...
ASNE011  DS    0H
         SR    6,6                     RESET $SNELEM WITH $SN2LAST
         $CALL GNT                     REQUEST A NEW $SNTAB BLOCK
         LR    8,15                    LOAD ADDRESS OF NEW $SNTAB
ASNE012  DS    0H
         USING $SNTAB,8
         LA    0,$SNTHLNG              LENGTH OF $SNTAB HEADER
         C     0,$SNTUSE               EMPTY $SNTAB ?
         BE    ASNE100                 YES ... ADD $SNELEM
         L     0,=A($SNTABL)
         S     0,$SNTUSE               UNUSED BYTES IN $SNTAB
         LR    3,1                     GET LENGTH OF VAR. NAME
         AH    3,=AL2($SNDATA-$SNELEM) BYTES NEEDED FOR $SNELEM
         CR    3,0                     SUFFICIENT UNUSED BYTES ?
         BH    ASNE013                 NO ...
         LTR   7,7                     $SNTAB CANDIDATE SELECTED ?
         BNZ   ASNE013                 YES ...
         LR    7,8                     SET $SNTAB CANDIDATE FOR ADD
ASNE013  DS    0H                      SEARCH FOR $SNELEM
         LA    15,$SNELFST             GET FIRST $SNELEM
         USING $SNELEM,15
*
ASNE020  DS    0H
         CH    1,$SNLNG                VARIABLE HAS SAME LENGTH ?
         BNE   ASNE022                 NO ...
         LR    14,1
         BCTR  14,0
         EX    14,C$SNDATA             $SNELEM ALREADY EXISTS ?
         BNE   ASNE022                 NO ...
         NI    $SNFLG1,FF-$SN1DEL      RESET FLAG
         B     ADD$SNER                R15=A($SNELEM)
ASNE022  DS    0H
         TM    $SNFLG2,$SN2LAST        LAST $SNELEM IN $SNTAB ?
         BO    ASNE024                 YES ...
         AH    15,$SNLNG
         LA    15,$SNDATA              POINT TO NEXT $SNELEM
         B     ASNE020                 VERIFY NEXT $SNELEM
         SPACE 2
C$SNDATA CLC   0(0,2),$SNDATA
         SPACE 2
ASNE024  DS    0H
         CR    7,8                     CURRENT IS CANDIDATE $SNTAB ?
         BNE   ASNE026                 NO ...
         LA    6,$SNELEM               SAVE ADDR OF LAST $SNELEM
         DROP  15
ASNE026  DS    0H
         L     8,$SNTNXT               GET NEXT $SNTAB
         LTR   8,8                     WAS LAST ON CHAIN?
         BNZ   ASNE012                 NO ...
         LTR   8,7                     CANDIDATE $SNTAB SELECTED ?
         BZ    ASNE011                 NO ...  REQUEST A NEW BLOCK
*
ASNE100  DS    0H                      ADD A $SNELEM TO $SNTAB
         LA    5,$SNTAB
         A     5,$SNTUSE
         USING $SNELEM,5
         LA    15,$SNELEM              ADDRESS OF $SNELEM TO RETURN
         OI    $SNFLG2,$SN2LAST        MUST BE LAST ELEMENT IN $SNTAB
         STH   1,$SNLNG                SET LENGTH OF VARIABLE NAME
         L     0,$SNTUSE               GET USED BYTES IN $SNTAB
         AR    0,1                     ADD LENGTH OF $SNDATA
         AH    0,=AL2($SNDATA-$SNELEM) ADD LENGTH OF $SNELEM PREFIX
         ST    0,$SNTUSE               SET NEW LENGTH OF $SNTAB
         BCTR  1,0
         EX    1,M$SNDATA              MOVE NAME
         LTR   5,6                     $SN2LAST TO RESET ?
         BZ    ADD$SNER                NO ...
         NI    $SNFLG2-$SNELEM(6),FF-$SN2LAST
         SPACE 2
ADD$SNER DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DROP  9,10
*
LSAASNE  DC    18A(0)
M$SNDATA MVC   $SNDATA(0),0(2)         MOVE VARIABLE NAME TO $SNELEM
         DROP  5,8
*
         LTORG
*
         EJECT
CMDVPGSN CSECT
*
*        FUNCTION:
*           SEARCH THE $SNTAB(S) FOR THE $SNELEM FOR A DEFINED
*           VARIABLE.
*
*        ON ENTRY:
*           R1=LENGTH OF VARIABLE NAME (MINUS FOR NON FUNCTION VARS.)
*           R2=A(VARIABLE NAME)
*           R9=A($ECT)
*           R14=RETURN ADDRESS
*           R15=ENTRY POINT
*
*        ON RETURN:
*           R15=A($SNELEM)    ZERO IF NOT DEFINED
*           R0-R14 UNCHANGED
*
*
         SAVE  (14,12),,CMDVPOOL-CMDVPGSN
         LR    10,15
         USING CMDVPGSN,10
         USING $ECT,9
         LA    15,LSAGSNE
         ST    13,4(15)
         ST    15,8(13)
         LR    13,15
*
         L     8,$ECTSNTA              POINT TO FIRST $SNTAB
         USING $SNTAB,8
GSNE010  DS    0H
         SR    15,15                   PRESET
         LTR   7,1                     VERIFY LENGTH ?
         BZ    GET$SNER                IF ZERO ...
         BM    GSNE012                 IF NEGATIV ...  (SPECIAL ENTRY)
         BCTR  7,0                     GET EXECUTABLE LENGTH
         LA    15,$SNELFST             POINT TO FIRST $SNELEM IN $SNTAB
         B     GSNE020
GSNE012  DS    0H
         LPR   1,1                     GET POSITIV LENGTH
         LR    7,1
         BCTR  7,0                     GET EXECUTABLE LENGTH
         L     15,$ECTZVAR
         LTR   15,15                   VERIFY ADDRESS ?
         BZ    GET$SNER                BAD ENTRY IF ZERO ...
         LA    15,Z-ZSNDSECT(15)
         B     GSNE030
*
         USING $SNELEM,15
GSNE020  DS    0H
         CH    1,$SNLNG                VAR NAME HAS SAME LENGTH ?
         BNE   GSNE030                 NO ...
         EX    7,CLC$SN                REQUESTED VAR FOUND ?
         BNE   GSNE030                 NO ...
         TM    $SNFLG1,$SN1DEL         VAR IS DELETED ?
         BNO   GET$SNER                NO ...
GSNE030  DS    0H
         TM    $SNFLG2,$SN2LAST        LAST $SNELEM ?
         BO    GSNE040                 YES ...
         AH    15,$SNLNG
         LA    15,$SNDATA              POINT TO NEXT $SNELEM
         B     GSNE020
GSNE040  DS    0H
         L     8,$SNTNXT
         LTR   8,8                     CHAIN POINTER IS ZERO ?
         BNZ   GSNE010                 NO ...    ZERO SHOULD NOT OCCUR
         SR    15,15                   NO $SNELEM FOUND
*
GET$SNER DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DROP  9,10
*
LSAGSNE  DC    18A(0)
CLC$SN   CLC   $SNDATA(0),0(2)
         DROP  8,15
*
         LTORG
*
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
ZSNCSECT CSECT
         DC    A(ZSNSTART)
         DC    A(ZSNCSECL)
ZSNSTART EQU   *
         $ZVARS
ZSNCSECL EQU  *-ZSNSTART
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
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
         $ECT
         $DA
         $UPT
         $CBUF
         $SNTAB
         $SVTAB
         $PDE
*
         PRINT NOGEN
         IKJCPPL
         IKJECT
         IKJTSVT
         CVT   DSECT=YES
         IEESMCA
         IHAPCCAT DSECT=YES
         IHAPCCA DSECT=YES
         IHAPSA DSECT=YES
*
         END   CMDVPOOL
