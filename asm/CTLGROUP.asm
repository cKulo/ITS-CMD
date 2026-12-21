CTLGROUP TITLE 'CTLGROUP  *GROUP COMMAND PROCESSOR'
CTLGROUP CSECT
         SAVE  (14,12),,CTLGROUP-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         USING CTLGROUP,10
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
         MVI   MYFLAG,X'00'            RESET FLAG
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING IKJPARMD,8
*
         CLC   OPTION,=H'1'            OPTION=LIST ?
         BE    LISTGRP                 YES ...
*
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL      CHECK SECURITY
         LTR   15,15
         BNZ   RC12
*
         CLC   OPTION,=H'2'            OPTION=DELETE ?
         BE    DELGRP                  YES ...
*
         L     15,GROUP
         CLI   0(15),C'*'              GENERIC GROUP NAME SPECIFIED ?
         BE    BADGRP                  YES ...
*
         CLC   OPTION,=H'3'            OPTION=DEFINE ?
         BE    DEFGRP                  YES ...
*
         CLC   OPTION,=H'4'            OPTION=ALTER ?
         BE    ALTGRP                  YES ...
*
         B     RC20                    INVALID OPTION
         EJECT
*---------------------------------------------------------------------*
DEFGRP   DS    0H
*---------------------------------------------------------------------*
         BAL   14,SRCHGRP              SEARCH FOR GROUP
         LTR   15,15                   GROUP ALREADY EXISTS ?
         BZ    GETGRP                  NO ...
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'510I'        ISSUE GROUP ALREADY EXISTS
         LA    2,GROUP
         USING PDE,2
         L     15,PDEADDR
         ST    15,MTINSRT1
         LH    15,PDELEN
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15                   ISSUE MESSAGE
         B     RC12
         DROP  1,2
         EJECT
*---------------------------------------------------------------------*
ALTGRP   DS    0H
*---------------------------------------------------------------------*
         OI    MYFLAG,ALTREQ           SET FLAG
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'509I'
         L     15,$ECTGRPA             A(FIRST GRP CONTROL BLOCK)
         LTR   15,15                   ANY GROUP DEFINED ?
         BZ    NOGRP                   NO ...
         BAL   14,SRCHGRP              SEARCH FOR GROUP
         LTR   15,15                   VALID GROUP ?
         BZ    NOTFOUND                NO ...
         LR    6,15                    SET BASE FOR GROUP TO CHANGE
         B     GETGRP
         DROP  1
         EJECT
*---------------------------------------------------------------------*
GETGRP   DS    0H
*---------------------------------------------------------------------*
         L     15,PPLCBUF
         LH    15,0(15)                GET LENGTH OF COMMAND BUFFER
         TM    MYFLAG,ALTREQ           ALTER GROUP REQUESTED ?
         BNO   GETGRP1                 NO ...
         SR    0,0
         ICM   0,B'0111',$GRPLEN-$GRP(6) GET LENGTH OF $GRP TO ALTER
         AR    15,0
         B     GETGRP2
GETGRP1  DS    0H
         LA    15,$GRPHDRL(15)         ADD LENGTH OF $GRP PREFIX
GETGRP2  DS    0H
         LA    0,7(15)                 GET NEXT MULTIPLE OF 8
         SRL   0,3                      .
         SLL   0,3                      .
         ICM   0,B'1000',=AL1($GRPSUBP) SUBPOOL ID
         GETMAIN R,LV=(0)
         LR    2,1
         LR    3,0
         SR    14,14
         SR    15,15
         MVCL  2,14                    CLEAR STORAGE
         USING $GRP,1
         TM    MYFLAG,ALTREQ           ALTER GROUP REQUESTED ?
         BNO   GETG010                 NO ...
         LR    2,1
         LA    3,$GRPHDRL
         LR    14,6
         LR    15,3
         MVCL  2,14                    INIT FIXED PART OF GRP
GETG010  DS    0H
         MVC   $GRPID,=C'$GRP'         INIT EYE CATCHER
         MVI   $GRPSBP,$GRPSUBP        SET SUBPOOL ID
         STCM  0,B'0111',$GRPLEN       SET LENGTH
*
         TM    MYFLAG,ALTREQ           ALTER GROUP REQUESTED ?
         BO    GETG020                 YES ...
         MVI   $GRPNAME,X'40'
         MVC   $GRPNAME+1(L'$GRPNAME-1),$GRPNAME
         L     14,GROUP                A(GROUP NAME)
         LH    15,GROUP+4              LENGTH OF GROUP NAME
         STC   15,$GRPNAML
         BCTR  15,0
         EX    15,MVCGROUP             MOVE GROUP NAME
*
GETG020  DS    0H
         CLC   DESC,=H'1'              KEYWORD IS PRESENT ?
         BNE   GETG021                 NO ...
         LA    2,DESCID
         USING PDE,2
         TM    PDEFLAG,PRESENT         PARAMETER IS PRESENT ?
         BNO   GETG020D                NO ...
         LH    15,PDELEN
         LTR   15,15                   STRING IS NULL ?
         BZ    GETG020D                YES ...
         MVI   $GRPDESC,C' '
         MVC   $GRPDESC+1(L'$GRPDESC-1),$GRPDESC
         L     14,PDEADDR
         BCTR  15,0
         EX    15,MVCDESC
         EX    15,TRDESC
         B     GETG030
         DROP  2
MVCDESC  MVC   $GRPDESC(0),0(14)
TRDESC   TR    $GRPDESC(0),USCORE
GETG020D DS    0H
         MVI   $GRPDESC,C' '
         MVC   $GRPDESC+1(L'$GRPDESC-1),$GRPDESC
         B     GETG030
GETG021  DS    0H
         TM    MYFLAG,ALTREQ           ALTER GROUP REQUESTED ?
         BNO   GETG020D                NO ...
*
GETG030  DS    0H
         LA    2,$GRPEADR
         USING $GRPE,2
         SPACE 3
         MVC   $GRPETYP,=C'ARE '       INIT $GRPE TYPE
         LA    3,AREA                  A(IKJKEYWD PDE)
         LA    4,AREAID                A(IKJPOSIT PDE)
         LA    5,$GRPAREA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'DBD '
         LA    3,DBD                   A(IKJKEYWD PDE)
         LA    4,DBDID                 A(IKJPOSIT PDE)
         LA    5,$GRPDBDA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'DAT '
         LA    3,DBS                   A(IKJKEYWD PDE)
         LA    4,DBSID                 A(IKJPOSIT PDE)
         LA    5,$GRPDATA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'LIN '
         LA    3,LINE                  A(IKJKEYWD PDE)
         LA    4,LINEID                A(IKJPOSIT PDE)
         LA    5,$GRPLINA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'LNK '
         LA    3,LINK                  A(IKJKEYWD PDE)
         LA    4,LINKID                A(IKJPOSIT PDE)
         LA    5,$GRPLNKA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'LTE '
         LA    3,LTERM                 A(IKJKEYWD PDE)
         LA    4,LTERMID               A(IKJPOSIT PDE)
         LA    5,$GRPLTEA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'MSN '
         LA    3,MSNAME                A(IKJKEYWD PDE)
         LA    4,MSNAMEID              A(IKJPOSIT PDE)
         LA    5,$GRPMSNA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'NOD '
         LA    3,NODE                  A(IKJKEYWD PDE)
         LA    4,NODEID                A(IKJPOSIT PDE)
         LA    5,$GRPNODA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'PRO '
         LA    3,PGM                   A(IKJKEYWD PDE)
         LA    4,PGMID                 A(IKJPOSIT PDE)
         LA    5,$GRPPROA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'PSB '
         LA    3,PSB                   A(IKJKEYWD PDE)
         LA    4,PSBID                 A(IKJPOSIT PDE)
         LA    5,$GRPPSBA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'RTC '
         LA    3,RTCODE                A(IKJKEYWD PDE)
         LA    4,RTCODEID              A(IKJPOSIT PDE)
         LA    5,$GRPRTCA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE
         MVC   $GRPETYP,=C'TRA '
         LA    3,TRAN                  A(IKJKEYWD PDE)
         LA    4,TRANID                A(IKJPOSIT PDE)
         LA    5,$GRPTRAA-$GRP         OFFSET TO $GRPE ANCHOR POINT
         BAL   14,INITGRPE
         SPACE 3
         LR    3,1                     SAVE BASE OF GRP
         LA    2,7(2)                  GET NEXT DOUBLEWORD BOUNDARY
         SRL   2,3                      .
         SLL   2,3                      .
         SR    2,1                     GET LENGTH OF UNUSED SPACE
         SR    0,0
         ICM   0,B'0111',$GRPLEN       GET ALLOCATED LENGTH FOR $GRP
         CR    0,2                     UNUSED SPACE ?
         BNH   CHAINGRP                NO ...
         SR    0,2                     GET LENGTH OF UNUSED SPACE
         CH    0,=H'8'                 UNUSED SPACE IS TO SMALL ?
         BL    CHAINGRP                YES ...
         AR    1,2                     START OF UNUSED SPACE
         ICM   2,B'0111',$GRPLEN-$GRP(3) GET NEW LENGTH OF $GRP
         SR    2,0                        .
         STCM  2,B'0111',$GRPLEN-$GRP(3) .
         ICM   0,B'1000',=AL1($GRPSUBP) SUBPOOL ID
         FREEMAIN R,LV=(0),A=(1)
         SPACE 3
CHAINGRP DS    0H
         LR    1,3                     RESTORE BASE OF GRP
         BAL   14,ADDGRP
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'503I'
         ST    15,MTINSRT2             'ADDED' / 'REPLACED'
         MVI   MTLEN2,8
         L     15,GROUP
         ST    15,MTINSRT1
         LH    15,GROUP+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1,2
         B     RC00
         EJECT
*---------------------------------------------------------------------*
LISTGRP  DS    0H                      R1=A(GRP CONTROL BLOCK)
*---------------------------------------------------------------------*
         L     15,$ECTMTPL
         MVC   MTMSGID-MTPLPTR(4,15),=C'507I'
         L     4,$ECTGRPA
         USING $GRP,4
         LTR   4,4
         BZ    NOGRP
LIST0000 DS    0H
         L     14,GROUP                A(GROUP NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BE    LIST0010                YES ...
         LH    1,GROUP+4               L'GROUP NAME
         CLM   1,B'0001',$GRPNAML      SAME LENGTH ?
         BNE   LIST0005                NO ...
         BCTR  1,0
         EX    1,CLCNAME               SAME NAME ?
         BE    LIST0010                YES ...
LIST0005 DS    0H
         L     4,$GRPNEXT
         LTR   4,4
         BZ    NOTFOUND
         B     LIST0000
LIST0010 DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'504I'        LIST TITLE
         LA    15,$GRPNAME
         ST    15,MTINSRT1
         IC    15,$GRPNAML
         STC   15,MTLEN1
*        OI    MTSW1,MTNOIDSW
         L     15,$ECTEFF2
         BALR  14,15
*        NI    MTSW1,FF-MTNOIDSW
         DROP  1
LISTDES  DS    0H
         LA    7,5
         LA    5,$GRPDESC
LISTDESV DS    0H
         CLI   0(5),C' '               BLANK ?
         BNE   LISTDESC                NO ...
         CLC   1(50,5),0(5)            BLANK ?
         BE    LISTDESB                YES ... SKIP THIS LINE
LISTDESC DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'505I'        LIST DECRIPTION
         ST    5,MTINSRT1
         MVI   MTLEN1,51
         L     15,$ECTEFF2
         BALR  14,15
LISTDESB DS    0H
         LA    5,51(5)
         BCT   7,LISTDESV
LISTAREA DS    0H
         L     1,$GRPAREA
         LTR   1,1
         BZ    LISTDAT
         L     0,=CL4'551I'
         BAL   14,INFOGRP
LISTDAT  DS    0H
         L     1,$GRPDATA
         LTR   1,1
         BZ    LISTDBD
         L     0,=CL4'552I'
         BAL   14,INFOGRP
LISTDBD  DS    0H
         L     1,$GRPDBDA
         LTR   1,1
         BZ    LISTLINE
         L     0,=CL4'553I'
         BAL   14,INFOGRP
LISTLINE DS    0H
         L     1,$GRPLINA
         LTR   1,1
         BZ    LISTLINK
         L     0,=CL4'554I'
         BAL   14,INFOGRP
LISTLINK DS    0H
         L     1,$GRPLNKA
         LTR   1,1
         BZ    LISTLTN
         L     0,=CL4'555I'
         BAL   14,INFOGRP
LISTLTN  DS    0H
         L     1,$GRPLTEA
         LTR   1,1
         BZ    LISTMSN
         L     0,=CL4'556I'
         BAL   14,INFOGRP
LISTMSN  DS    0H
         L     1,$GRPMSNA
         LTR   1,1
         BZ    LISTNODE
         L     0,=CL4'557I'
         BAL   14,INFOGRP
LISTNODE DS    0H
         L     1,$GRPNODA
         LTR   1,1
         BZ    LISTPGM
         L     0,=CL4'558I'
         BAL   14,INFOGRP
LISTPGM  DS    0H
         L     1,$GRPPROA
         LTR   1,1
         BZ    LISTPSB
         L     0,=CL4'559I'
         BAL   14,INFOGRP
LISTPSB  DS    0H
         L     1,$GRPPSBA
         LTR   1,1
         BZ    LISTRTC
         L     0,=CL4'560I'
         BAL   14,INFOGRP
LISTRTC  DS    0H
         L     1,$GRPRTCA
         LTR   1,1
         BZ    LISTTRAN
         L     0,=CL4'561I'
         BAL   14,INFOGRP
LISTTRAN DS    0H
         L     1,$GRPTRAA
         LTR   1,1
         BZ    LIST0090
         L     0,=CL4'562I'
         BAL   14,INFOGRP
LIST0090 DS    0H
         L     14,GROUP                A(GROUP NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BNE   RC00                    NO ...
         L     4,$GRPNEXT
         LTR   4,4
         BNZ   LIST0010
         B     RC00
         EJECT
*---------------------------------------------------------------------*
DELGRP   DS    0H
*---------------------------------------------------------------------*
         L     15,$ECTMTPL
         MVC   MTMSGID-MTPLPTR(4,15),=C'508I'
         L     4,$ECTGRPA
         USING $GRP,4
         LTR   4,4
         BZ    NOGRP
DEL0000  DS    0H
         L     14,GROUP                A(GROUP NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BE    DEL0008                 YES ...
         LH    1,GROUP+4               L'GROUP NAME
         CLM   1,B'0001',$GRPNAML      SAME LENGTH ?
         BNE   DEL0005                 NO ...
         BCTR  1,0
         EX    1,CLCNAME               SAME NAME ?
         BE    DEL0008                 YES ...
DEL0005  DS    0H
         L     4,$GRPNEXT
         LTR   4,4
         BZ    NOTFOUND
         B     DEL0000
DEL0008  DS    0H
         LM    2,3,$GRPPREV            GET LINKAGE POINTERS
         LTR   2,2                     FIRST IN CHAIN ?
         BZ    DEL0010                 YES ...
         ST    3,$GRPNEXT-$GRP(2)      SAVE NEXT AS NEXT OF PREV
         B     DEL0020
DEL0010  DS    0H
         ST    3,$ECTGRPA              SAVE NEXT AS FIRST IN CHAIN
DEL0020  DS    0H
         LTR   3,3                     LAST IN CHAIN ?
         BZ    DEL0030                 YES ...
         ST    2,$GRPPREV-$GRP(3)      SAVE PREV AS PREV OF NEXT
DEL0030  DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'503I'
         LA    15,$GRPNAME
         ST    15,MTINSRT1
         IC    15,$GRPNAML
         STC   15,MTLEN1
         LA    15,=CL7'DELETED'
         ST    15,MTINSRT2
         MVI   MTLEN2,7
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         L     0,$GRPLNG
         LR    1,4
         FREEMAIN R,LV=(0),A=(1)
         LH    1,$ECTGRPS
         BCTR  1,0
         STH   1,$ECTGRPS
         L     14,GROUP                A(GROUP NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BNE   RC00                    NO ...
         L     4,$ECTGRPA
         LTR   4,4                     ALL GROUPS DELETED ?
         BNZ   DEL0008                 NO ...
         B     RC00                    YES ...
         EJECT
*---------------------------------------------------------------------*
*
*---------------------------------------------------------------------*
         SPACE 3
NOGRP    DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         L     15,GROUP
         ST    15,MTINSRT1
         CLI   0(15),C'*'
         BNE   NOSTAR
         MVI   MTMSGID+3,C'*'
NOSTAR   DS    0H
         LH    15,GROUP+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         B     RC12
*
         SPACE 3
NOTFOUND DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'502I'
         L     15,GROUP
         ST    15,MTINSRT1
         LH    15,GROUP+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         B     RC12
*
         SPACE 3
BADGRP   DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'506I'
         ST    15,MTINSRT1
         LH    15,GROUP+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         B     RC12
*
         SPACE 3
BADPARS  DS    0H
         ST    15,GFRCODE
         XC    ECB,ECB
         LA    15,ECB
         ST    15,GFECBP
         LINK  EP=IKJEFF19,PARAM=GNRLFAIL
         B     RC12
*
RC00     DS    0H
         LA    3,0
         B     RETURN
RC12     DS    0H
         LA    3,12
         B     RETURN
RC20     DS    0H
         LA    3,20
RETURN   DS    0H
         IKJRLSA ANS
         LR    15,3
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         EJECT
*---------------------------------------------------------------------*
*        BALR  ROUTINES
*---------------------------------------------------------------------*
INITGRPE DS    0H
         STM   3,14,BALSA
         USING $GRP,1                  R1=A(GRP)
         USING $GRPE,2                 R2=A($GRPE)
*                                      R3=A(IKJKEYWD PDE)
         USING PDE,4                   R4=A(FIRST IKJIDENT PDE)
*                                      R5=A(OFFSET TO $GRPE ANCHOR)
*                                      R6=A(OLD GRP)
INIT000  DS    0H
         CLC   =H'1',0(3)              FIRST KEYWORD SPECIFIED ?
         BNE   INIT020                 NO ...
         TM    PDEFLAG,X'80'           PARAMETER IS PRESENT ?
         BNO   INIT030D                NO ...
         ST    2,0(5,1)                SET $GRPE ANCHOR POINT
         LA    7,$GRPELST
INIT010  DS    0H
         L     14,PDEADDR              A(PARAMETER)
         LH    15,PDELEN               L'PARAMETER
         BCTR  15,0
         EX    15,MVCGRPE              MOVE PARAMETER INTO $GRPE
         LA    7,1(15,7)
         MVI   0(7),C' '
         LA    7,1(7)
         L     4,PDECHAIN              GET A(NEXT PDE)
         SLL   4,8
         SRL   4,8
         LTR   4,4                     DOES ANY EXIST ?
         BNZ   INIT010                 YES ...
         LA    15,0(7)
         SR    7,2
         STH   7,$GRPELEN              SAVE LENGTH OF $GRPE
         LR    2,15
         B     INIT050
INIT020  DS    0H
         CLC   =H'2',0(3)              SECOND KEYWORD SPECIFIED ?
         BNE   INIT040                 NO ...
INIT030D DS    0H
         LA    0,0
         ST    0,0(5,1)                RESET $GRPE ANCHOR POINT
         B     INIT050
INIT040  DS    0H
         TM    MYFLAG,ALTREQ           ALTER GROUP REQUESTED ?
         BNO   INIT030D                NO ...
         L     14,0(5,6)               GET ANCHOR FROM OLD GRP
         LTR   14,14                   $GRPE AVAILABLE ?
         BZ    INIT030D                NO ...
         LH    15,4(14)                LENGTH OF OLD $GRPE
         ST    2,0(5,1)                SET ANCHOR OF NEW GRP
         LR    3,15
         MVCL  2,14                    COPY NAME LIST FROM OLD GRP
INIT050  DS    0H
         LM    3,14,BALSA
         BR    14
         SPACE
MVCGRPE  MVC   0(0,7),0(14)
         DROP  1,2,4
         SPACE 3
ADDGRP   DS    0H
         STM   0,14,BALSA
*        USING $GRP,1                  R1=A(GRP CTL BLOCK)
         L     15,$ECTGRPA             A(FIRST GRP CONTROL BLOCK)
         USING $GRP,15
         LTR   15,15                   NO GROUP DEFINED ?
         BZ    ADD0080                 YES ...
ADD0010  DS    0H
         CLC   $GRPNAME,$GRPNAME-$GRP(1) COMPARE GROUP NAME
         BH    ADD0050
         BE    ADD0060
         L     2,$GRPNEXT
         LTR   2,2                     LAST BLOCK IN CHAIN ?
         BZ    ADD0070                 YES ...
         LR    15,2                    GET A(NEXT BLOCK)
         B     ADD0010
ADD0050  DS    0H                      CHAIN GRP BEFORE CURRENT BLK
         LM    2,3,$GRPPREV            GET LINKAGE POINTERS
         ST    2,$GRPPREV-$GRP(1)      SAVE PREV OF CURR AS PREV IN NEW
         ST    15,$GRPNEXT-$GRP(1)     SAVE CURRENT AS NEXT IN NEW
         ST    1,$GRPPREV              SAVE NEW AS PREV OF CURRENT
         LTR   2,2                     FIRST BLOCK IN CHAIN
         BZ    ADD0052                 YES ...
         ST    1,$GRPNEXT-$GRP(2)      SAVE NEW AS NEXT OF PREV
         B     ADDED
ADD0052  DS    0H
         ST    1,$ECTGRPA              SAVE NEW BLK AS FIRST IN CHAIN
         B     ADDED
ADD0060  DS    0H                      REPLACE EXISTING GRP CTL BLK
         LM    2,3,$GRPPREV            GET LINKAGE POINTERS
         STM   2,3,$GRPPREV-$GRP(1)    SET LINKAGE POINTERS IN NEW BLK
         LTR   2,2                     CURRENT IS FIRST IN CHAIN ?
         BZ    ADD0062                 YES ...
         ST    1,$GRPNEXT-$GRP(2)      SAVE NEW AS NEXT IN PREV BLK
         B     ADD0064
ADD0062  DS    0H
         ST    1,$ECTGRPA              SAVE NEW AS FIRST IN CHAIN
ADD0064  DS    0H
         LTR   3,3                     CURRENT IS LAST IN CHAIN ?
         BZ    ADD0066                 YES ...
         ST    1,$GRPPREV-$GRP(3)      SAVE NEW AS PREV OF NEXT BLK
ADD0066  DS    0H
         L     0,$GRPLNG               GET LENGTH OF CURRENT BLOCK
         LR    1,15                    A(CURRENT BLOCK)
         FREEMAIN R,LV=(0),A=(1)       FREE STORAGE
         B     REPLACED
ADD0070  DS    0H                      LAST IN CHAIN
         ST    1,$GRPNEXT              SAVE NEW AS NEXT OF CURRENT
         ST    15,$GRPPREV-$GRP(1)     SAVE CURRENT AS PREV OF NEW
         B     ADDED
ADD0080  DS    0H                      FIRST BLK (NO CHAIN)
         ST    1,$ECTGRPA
         B     ADDED
REPLACED DS    0H
         LA    15,=CL8'ALTERED'
         B     ADD0090
ADDED    DS    0H
         LA    15,=CL8'ADDED'
         LH    1,$ECTGRPS
         LA    1,1(1)
         STH   1,$ECTGRPS
ADD0090  DS    0H
         LM    0,14,BALSA
         BR    14
         DROP  15
         SPACE 5
SRCHGRP  DS    0H                      SEARCH FOR CURRENT GROUP
         STM   0,14,BALSA
         LA    14,GROUP                A(PDE)
         USING PDE,14
         L     1,PDEADDR               A(GROUP NAME)
         LH    2,PDELEN                LENGTH OF NAME
         LR    3,2                     REAL LENGTH
         BCTR  2,0                     EXECUTABLE LENGTH
         DROP  14
         L     15,$ECTGRPA             A(FIRST GRP CONTROL BLOCK)
         USING $GRP,15
SRCHCOMP DS    0H
         LTR   15,15                   ANY GROUP DEFINED ?
         BZ    SRCHEND                 NO ...
         CLM   3,B'0001',$GRPNAML      SAME LENGTH ?
         BNE   SRCHNEXT                NO ...
         EX    2,SRCHCLC               SAME GROUP NAME ?
         BE    SRCHEND                 YES ...
SRCHNEXT DS    0H
         L     15,$GRPNEXT
         B     SRCHCOMP
SRCHEND  DS    0H
         LM    0,14,BALSA
         BR    14
         SPACE
SRCHCLC  CLC   $GRPNAME(0),0(1)
         DROP  15
         SPACE 3
INFOGRP  DS    0H
         STM   0,14,BALSA
*                                      R0=MSGID
*                                      R1=A($GRPE)
         LR    2,1
         USING $GRPE,2                 A($GRP ELEMENT)
         LTR   2,2
         BZ    INFOGRPN
         L     1,$ECTMTPL
         USING MTPLPTR,1
         ST    0,MTMSGID
         LA    14,6(2)
         LH    15,4(2)
         SH    15,=H'6'
INFOGRPC DS    0H
         SR    5,5
         CH    15,=H'50'
         BNH   INFOGRPL
         LR    4,14
         LR    5,15
         LH    15,=H'50'
         LA    2,0(15,14)
INFOGRPB DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   INFOGRPB
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     INFOGRPL
INFOGRPN DS    0H
         LA    14,=C'** NONE **'
         LA    15,10
         SR    5,5
INFOGRPL DS    0H
         ST    14,MTINSRT1
         STC   15,MTLEN1
*        OI    MTSW1,MTNOIDSW
         L     15,$ECTEFF2
         BALR  14,15
*        NI    MTSW1,FF-MTNOIDSW
         LTR   5,5
         BZ    INFOGRPR
         MVC   MTMSGID,=C'550C'
         LR    14,4
         LR    15,5
         B     INFOGRPC
*
INFOGRPR DS    0H
         LM    0,14,BALSA
         BR    14
         SPACE
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
BALSA    DC    18A(0)
*
USCORE   DS    0H      TRANSLATE  X'6D' TO X'40'
         DC    X'000102030405060708090A0B0C0D0E0F'
         DC    X'101112131415161718191A1B1C1D1E1F'
         DC    X'202122232425262728292A2B2C2D2E2F'
         DC    X'303132333435363738393A3B3C3D3E3F'
         DC    X'404142434445464748494A4B4C4D4E4F'
         DC    X'505152535455565758595A5B5C5D5E5F'
         DC    X'606162636465666768696A6B6C406E6F'
         DC    X'707172737475767778797A7B7C7D7E7F'
         DC    X'808182838485868788898A8B8C8D8E8F'
         DC    X'909192939495969798999A9B9C9D9E9F'
         DC    X'A0A1A2A3A4A5A6A7A8A9AAABACADAEAF'
         DC    X'B0B1B2B3B4B5B6B7B8B9BABBBCBDBEBF'
         DC    X'C0C1C2C3C4C5C6C7C8C9CACBCCCDCECF'
         DC    X'D0D1D2D3D4D5D6D7D8D9DADBDCDDDEDF'
         DC    X'E0E1E2E3E4E5E6E7E8E9EAEBECEDEEEF'
         DC    X'F0F1F2F3F4F5F6F7F8F9FAFBFCFDFEFF'
*
MVCGROUP MVC   $GRPNAME-$GRP(0,1),0(14)
CLCNAME  CLC   $GRPNAME-$GRP(0,4),0(14)
*
CPNAME   DC    CL8'GROUP'
CTL      DC    C'CTL'
*
MYFLAG   DC    X'00'
AUTH     EQU   X'80'                   USER IS AUTHORIZED FOR GROUP
ALTREQ   EQU   X'40'
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLGROUP)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(0)
*
ECB      DC    F'0'
ANS      DC    F'0'
*
FF       EQU   X'FF'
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
*     CMD   *GROUP    GROUPNAME   LIST
*                                 DELETE
*                                 DEFINE
*                                 ALTER
*
*                                 DESCRIPTION(.....)
*
*                                 AREA(.....)
*                                 NOAREA
*                                 DBD(.....)
*                                 NODBD
*                                 DBS(.....)
*                                 NODBS
*                                 LINE(.....)
*                                 NOLINE
*                                 LINK(.....)
*                                 NOLINK
*                                 LTERM(.....)
*                                 NOLTERM
*                                 MSNAME(.....)
*                                 NOMSNAME
*                                 NODE(.....)
*                                 NONODE
*                                 PGM(.....)
*                                 NOPGM
*                                 PSB(.....)
*                                 NOPSB
*                                 RTCODE(.....)
*                                 NORTCODE
*                                 TRAN(.....)
*                                 NOTRAN
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLGROUP IKJPARM
GROUP    IKJIDENT 'GROUP NAME',UPPERCASE,PROMPT='GROUP NAME',          X
               ASTERISK,FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=31
*
OPTION   IKJKEYWD DEFAULT='LIST'
         IKJNAME 'LIST'
         IKJNAME 'DELETE'
         IKJNAME 'DEFINE',ALIAS='ADD'
         IKJNAME 'ALTER'
*
DESC     IKJKEYWD
         IKJNAME 'DESCRIPTION',SUBFLD=DESCSF
*
AREA     IKJKEYWD
         IKJNAME 'AREA',SUBFLD=AREASF
         IKJNAME 'NOAREA'
DBD      IKJKEYWD
         IKJNAME 'DBD',SUBFLD=DBDSF
         IKJNAME 'NODBD'
DBS      IKJKEYWD
         IKJNAME 'DBS',SUBFLD=DBSSF,ALIAS='DATABASE'
         IKJNAME 'NODBS',ALIAS='NODATABASE'
LINE     IKJKEYWD
         IKJNAME 'LINE',SUBFLD=LINESF
         IKJNAME 'NOLINE'
LINK     IKJKEYWD
         IKJNAME 'LINK',SUBFLD=LINKSF
         IKJNAME 'NOLINK'
LTERM    IKJKEYWD
         IKJNAME 'LTERM',SUBFLD=LTERMSF
         IKJNAME 'NOLTERM'
MSNAME   IKJKEYWD
         IKJNAME 'MSNAME',SUBFLD=MSNAMESF
         IKJNAME 'NOMSNAME'
NODE     IKJKEYWD
         IKJNAME 'NODE',SUBFLD=NODESF
         IKJNAME 'NONODE'
PGM      IKJKEYWD
         IKJNAME 'PGM',SUBFLD=PGMSF,ALIAS='PROGRAM'
         IKJNAME 'NOPGM',ALIAS='NOPROGRAM'
PSB      IKJKEYWD
         IKJNAME 'PSB',SUBFLD=PSBSF
         IKJNAME 'NOPSB'
RTCODE   IKJKEYWD
         IKJNAME 'RTCODE',SUBFLD=RTCODESF
         IKJNAME 'NORTCODE'
TRAN     IKJKEYWD
         IKJNAME 'TRANSACTION',SUBFLD=TRANSF
         IKJNAME 'NOTRANSACTION'
*
DESCSF   IKJSUBF
DESCID   IKJIDENT 'DESCRIPTION',CHAR,ASIS,PROMPT='DESCRIPTION',        X
               FIRST=ANY,OTHER=ANY,MAXLNTH=255
*
AREASF   IKJSUBF
AREAID   IKJIDENT 'AREA',UPPERCASE,LIST,PROMPT='AREA VALUE',           X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
DBDSF    IKJSUBF
DBDID    IKJIDENT 'DBD',UPPERCASE,LIST,PROMPT='DBD VALUE',             X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
DBSSF    IKJSUBF
DBSID    IKJIDENT 'DATABASE',UPPERCASE,LIST,PROMPT='DATABASE VALUE',   X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
LINESF   IKJSUBF
LINEID   IKJIDENT 'LINE',UPPERCASE,LIST,PROMPT='LINE VALUE',           X
               FIRST=NUMERIC,OTHER=NUMERIC,MAXLNTH=8
*
LINKSF   IKJSUBF
LINKID   IKJIDENT 'LINK',UPPERCASE,LIST,PROMPT='LINK VALUE',           X
               FIRST=NUMERIC,OTHER=NUMERIC,MAXLNTH=8
*
LTERMSF  IKJSUBF
LTERMID  IKJIDENT 'LTERM',UPPERCASE,LIST,PROMPT='LTERM VALUE',         X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
MSNAMESF IKJSUBF
MSNAMEID IKJIDENT 'MSNAME',UPPERCASE,LIST,PROMPT='MSNAME VALUE',       X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
NODESF   IKJSUBF
NODEID   IKJIDENT 'NODE',UPPERCASE,LIST,PROMPT='NODE VALUE',           X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
PGMSF    IKJSUBF
PGMID    IKJIDENT 'PROGRAM',UPPERCASE,LIST,PROMPT='PROGRAM VALUE',     X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
PSBSF    IKJSUBF
PSBID    IKJIDENT 'PSB',UPPERCASE,LIST,PROMPT='PSB VALUE',             X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
RTCODESF IKJSUBF
RTCODEID IKJIDENT 'RTCODE',UPPERCASE,LIST,PROMPT='RTCODE VALUE',       X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
TRANSF   IKJSUBF
TRANID   IKJIDENT 'TRANSACTION',UPPERCASE,LIST,PROMPT='TRAN VALUE',    X
               FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         $ECT
         $GRP
*
PDE      DSECT
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)
PDELEN   DS    H                       L'PARAMETER
PDEFLAG  DS    X                       FLAG
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT
PDERSVD  DS    X                       RESERVED
PDECHAIN DS    A                       LIST CHAIN
*
         IKJECT
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CTLGROUP
