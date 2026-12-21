CTLPROF  TITLE 'CTLPROF    *PROFILE COMMAND PROCESSOR'
CTLPROF  CSECT
         SAVE  (14,12),,CTLPROF-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT NOGEN
         LR    10,15
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)
         USING CTLPROF,10,11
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
         MVI   MYFLAG,0                RESET FLAG
         MVI   AUTHF,0                 RESET FLAG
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
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME)     CHECK SECURITY WITHOUT VL
         LTR   15,15
         BNZ   TESTOPT
         OI    MYFLAG,AUTH
         SPACE
TESTOPT  DS    0H
         CLC   OPTION,=H'1'            OPTION IS LIST ?
         BE    LISTPROF                YES ...
         CLC   OPTION,=H'2'            OPTION IS ALTER ?
         BE    ALTPROF                 YES ...
CHECKCS  DS    0H
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
*
         CLC   OPTION,=H'3'            OPTION IS DEFINE ?
         BE    DEFPROF                 YES ...
         CLC   OPTION,=H'4'            OPTION IS DELETE ?
         BE    DELPROF                 YES ...
*
         EJECT
*---------------------------------------------------------------------*
DEFPROF  DS    0H                      DEFINE A NEW PROFILE
*---------------------------------------------------------------------*
         L     1,$ECTMTPL
         USING MTPLPTR,1
         L     15,PROFILE
         CLI   0(15),C'*'              GENERIC PROFILE NAME ?
         BNE   DEFP000                 NO ...
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BE    DEFP000                 YES ...
         MVC   MTMSGID,=C'806I'
         ST    15,MTINSRT1
         LH    15,PROFILE+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15                   ISSUE   INVALID PROFILE NAME
         B     RC12
*
DEFP000  DS    0H
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BNE   DEFP010                 YES ...
         L     15,$ECTDUPT             A(DEFAULT PROFILE)
         LTR   15,15                   DEFAULT PROFILE AVAILABLE ?
         BZ    GETPROF                 NO ...
         MVC   MTMSGID,=C'810D'
         B     DEFP020
DEFP010  DS    0H
         BAL   14,SRCHPROF             SEARCH PROFILE IN $UPT CHAIN
         LTR   15,15                   PROFILE ALREADY DEFINED ?
         BZ    GETPROF                 NO ...
         MVC   MTMSGID,=C'810I'
DEFP020  DS    0H
         L     15,PROFILE
         ST    15,MTINSRT1
         LH    15,PROFILE+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15                   ISSUE   PROFILE ALREADY DEFINED
         B     RC12
         DROP  1
         EJECT
*---------------------------------------------------------------------*
ALTPROF  DS    0H                      ALTER AN EXISTING PROFILE
*---------------------------------------------------------------------*
         OI    MYFLAG,ALTREQ           SET FLAG
         L     1,$ECTMTPL
         USING MTPLPTR,1
         CLC   TYPE,=H'4'              CURRENT KEYWORD DEFINED ?
         BE    ALTP000                 YES ...
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BNE   ALTP010                 NO ...
         L     15,$ECTDUPT             A(DEFAULT PROFILE)
         LTR   15,15                   DEFAULT PROFILE AVAILABLE ?
         BNZ   ALTP030                 YES ...
         MVC   MTMSGID,=C'812D'
         B     ALTP020
ALTP000  DS    0H                      ALTER CURRENT
         L     15,$ECTCUPT
         LTR   15,15
         BNZ   ALTP030
         MVC   MTMSGID,=C'812C'
         B     ALTP020
ALTP010  DS    0H
         L     15,PROFILE
         CLI   0(15),C'*'
         BNE   ALTP011
         L     15,$ECT$UPT             A(FIRST $UPT)
         LTR   15,15
         BNZ   ALTP030
         MVC   MTMSGID,=C'811*'
         B     ALTP020
ALTP011  DS    0H
         BAL   14,SRCHPROF             SEARCH PROFILE IN $UPT CHAIN
         LTR   15,15                   PROFILE ALREADY DEFINED ?
         BNZ   ALTP030                 YES ...
         MVC   MTMSGID,=C'812I'
ALTP020  DS    0H
         L     15,PROFILE
         ST    15,MTINSRT1
         LH    15,PROFILE+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15                   ISSUE   PROFILE NOT DEFINED
         B     RC12
         DROP  1
ALTP030  DS    0H
         LR    6,15
         USING $UPT,6
         TM    MYFLAG,AUTH
         BO    GETPROF
         L     14,$ECTCUPT
         LTR   14,14
         BZ    CHECKCS
         CLC   $UPTUID,$UPTUID-$UPT(14)
         BE    GETPROF
         CLC   $UPTOWNR,$UPTUID-$UPT(14)
         BE    GETPROF
         B     CHECKCS
         DROP  6
*
         EJECT
*---------------------------------------------------------------------*
GETPROF  DS    0H
*---------------------------------------------------------------------*
         L     15,PPLCBUF              A(CBUF)
         LH    15,0(15)                GET LENGTH OF COMMAND BUFFER
         TM    MYFLAG,ALTREQ           ALTER $UPT REQUESTED?
         BNO   GET$UPT                 NO ...
         SR    0,0
         ICM   0,B'0111',$UPTLEN-$UPT(6)  GET LENGTH OF $UPT TO ALTER
         LTR   0,0                     IS IT SYSTEM DEFAULT PROFILE ?
         BZ    GET$UPT                 YES ...
         AR    15,0
         B     GET$UPT1
GET$UPT  DS    0H
         LA    15,$UPTHDRL(15)         ADD LENGTH OF $UPT PREFIX
GET$UPT1 DS    0H
         LA    0,7(15)                 GET NEXT MULTIPLE OF 8
         SRL   0,3                      .
         SLL   0,3                      .
         ICM   0,B'1000',=AL1($UPTSUBP) SUBPOOL ID
         GETMAIN R,LV=(0)
         LR    2,1
         LR    3,0
         SR    14,14
         SR    15,15
         MVCL  2,14                    CLEAR STORAGE
         USING $UPT,1
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   GETP000                 NO ...
         MVC   $UPT($UPTHDRL),0(6)     R6=A($UPT TO BE ALTERED)
GETP000  DS    0H
         MVC   $UPTID,=C'$UPT'         INIT EYE CATCHER
         MVI   $UPTSBP,$UPTSUBP        SET SUBPOOL ID
         STCM  0,B'0111',$UPTLEN       SET LENGTH
*
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BO    GETP010                 YES ...
         MVI   $UPTUID,X'40'
         MVC   $UPTUID+1(7),$UPTUID
         MVI   $UPTKEY,X'FF'
         MVC   $UPTKEY+1(7),$UPTKEY
         L     14,PROFILE              A(PROFILE NAME)
         LH    15,PROFILE+4            LENGTH OF PROFILE NAME
         STC   15,$UPTUIDL
         BCTR  15,0
         EX    15,MVCPROF              MOVE PROFILE NAME
         EX    15,MVCKEY               MOVE PROFILE KEY
GETP010  DS    0H
         CLC   FID,=H'1'               DISPLAY FID REQUESTED ?
         BNE   GETP011                 NO ...
         OI    $UPTFLG1,$UPTFID
         B     GETP020
GETP011  DS    0H
         CLC   FID,=H'2'               DO NOT DISPLAY FID REQUESTED ?
         BNE   GETP020                 NO ...
         NI    $UPTFLG1,FF-$UPTFID
GETP020  DS    0H
         CLC   TYPE,=H'1'              PROFILE IS USER PROFILE
         BNE   GETP022                 NO ...
GETP020D DS    0H
         OI    $UPTFLG1,$UPTUSER
         B     GETP030
GETP022  DS    0H
         CLC   TYPE,=H'2'              PROFILE IS GROUP PROFILE ?
         BNE   GETP023                 NO ...
         OI    $UPTFLG1,$UPTGRP
         B     GETP030
GETP023  DS    0H
         CLC   TYPE,=H'3'              PROFILE IS DEFAULT PROFILE ?
         BNE   GETP024                 NO ...
         OI    $UPTFLG1,$UPTDFLT
         MVC   $UPTUID,=C'**DFLT**'
         MVI   $UPTUIDL,X'08'
         B     GETP030
GETP024  DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   GETP020D                NO ...   USER IS DEFAULT
GETP030  DS    0H
         CLC   COPY,=H'1'              COPY DESTINATION DEFINED ?
         BNE   GETP032                 NO ...
         TM    COPYID+6,X'80'          PARAMETER IS PRESENT
         BNO   GETP032                 NO ...
         L     14,COPYID
         LH    15,COPYID+4
         BCTR  15,0
         EX    15,MVCCOPY
         B     GETP040
GETP032  DS    0H
         CLC   COPY,=H'2'              NOCOPY DEFINED ?
         BNE   GETP033
GETP030D DS    0H
         MVC   $UPTCOPY,=CL8' '
         B     GETP040
GETP033  DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   GETP030D                NO ...
GETP040  DS    0H
         CLC   PCBK,=H'1'              PCB(IO) ?
         BNE   GETP042                 NO ...
GETP040D DS    0H
         OI    $UPTFLG2,$UPTIO
         NI    $UPTFLG2,FF-($UPTALT+$UPTEXPR)
         B     GETP050
GETP042  DS    0H                      PCB(ALTERNATE) ?
         CLC   PCBK,=H'2'              NO ...
         BNE   GETP043
         OI    $UPTFLG2,$UPTALT
         NI    $UPTFLG2,FF-($UPTIO+$UPTEXPR)
         B     GETP050
GETP043  DS    0H
         CLC   PCBK,=H'3'              PCB(EXPRESS) ?
         BNE   GETP044                 NO ...
         OI    $UPTFLG2,$UPTEXPR
         NI    $UPTFLG2,FF-($UPTIO+$UPTALT)
         B     GETP050
GETP044  DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   GETP040D                NO ...
GETP050  DS    0H
         CLC   MFSMOD,=H'1'            MFSMOD PARAMETER DEFINED ?
         BNE   GETP052                 NO ...
         TM    MFSID+6,X'80'           PARAMETER IS PRESENT ?
         BNO   GETP052                 NO ...
         MVC   $UPTMOD,=CL8' '
         L     14,MFSID                A(MFSMOD PARM)
         LH    15,MFSID+4              L'MFSMOD PARM
         BCTR  15,0
         EX    15,MVCMOD               INIT $UPTMOD
         B     GETP060
GETP052  DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BO    GETP060                 YES ...
         MVC   $UPTMOD,=CL8'DFSMO2'    DEFAULT IS   MFSMOD(DFSMO2)
GETP060  DS    0H
         CLC   OWNER,=H'1'             OWNER PARAMETER DEFINED ?
         BNE   GETP062                 NO ...
         TM    OWNID+6,X'80'           PARAMETER IS PRESENT ?
         BNO   GETP062                 NO ...
         MVC   $UPTOWNR,=CL8' '
         L     14,OWNID                A(OWNER PARM)
         LH    15,OWNID+4              L'OWNER PARM
         BCTR  15,0
         EX    15,MVCOWNR              INIT $UPTOWNR
         B     GETP070
GETP062  DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BO    GETP070                 YES ...
         L     15,$ECTCUPT             A(CURRENT $UPT)
         LTR   15,15                   NO CURRENT PROFILE ?
         BZ    GETP070                 YES ...
         MVC   $UPTOWNR,$UPTUID-$UPT(15)  DEFAULT IS CURRENT PROFILE
GETP070  DS    0H
         CLC   COUNTER,=H'1'           DISPLAY COUNTER REQUESTED ?
         BNE   GETP071                 NO ...
         OI    $UPTFLG1,$UPTDCTR
         B     GETP080
GETP071  DS    0H
         CLC   COUNTER,=H'2'           DO NOT DISPLAY CTR REQUESTED ?
         BNE   GETP080                 NO ...
         NI    $UPTFLG1,FF-$UPTDCTR
GETP080  DS    0H
         CLC   MC,=H'1'                MVS CMD AUTH DEFINED ?
         BNE   GETP080D                NO ...
         TM    AUTHF,$UPTANON          AUTH=NONE DEFINED ?
         BO    GETP080N                YES ...
         L     2,$ECTCUPT
         CLI   $UPTAUTH-$UPT(2),$UPTANON   SUFFICIENT AUTH FOR GRANT ?
         BE    GETP080N                NO ... AUTH=NONE
         MVC   $UPTAUTH,AUTHF          SET COMMAND AUTHORITY
         NC    $UPTAUTH,$UPTAUTH-$UPT(2) ONLY LESS OR EQUAL AUTHORITY
         B     GETP081
GETP080D DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BO    GETP081                 YES ...
GETP080N DS    0H
         MVI   $UPTAUTH,$UPTANON       AUTH=NONE
GETP081  DS    0H
*
         LA    2,$UPTCMDL              START OF VARIABLE PART OF $UPT
*
IMSC     DS    0H
         CLC   IC,=H'1'                IMSCMD PARAMETER DEFINED ?
         BNE   IMSC1                   NO ...
         TM    ICID+6,X'80'            PARAMETER IS PRESENT ?
         BNO   CTLC                    NO ...
         MVC   0(4,2),=C'IMS '
         LA    3,ICID                  A(FIRST PDE)
         BAL   14,INITCMDL
         LTR   15,15
         BZ    IMSCD
         ST    2,$UPTIMSC              SET A(IMS COMMAND LIST)
         LR    2,15                    A(NEXT FREE SPACE IN $UPT)
         B     CTLC
IMSC1    DS    0H
         CLC   IC,=H'2'
         BNE   IMSC2
IMSCD    DS    0H
         XC    $UPTIMSC,$UPTIMSC
         B     CTLC
IMSC2    DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   IMSCD                   NO ....
         L     14,$UPTIMSC-$UPT(6)
         LTR   14,14
         BZ    IMSCD
         LH    15,4(14)
         LR    4,2
         LR    5,15
         ST    2,$UPTIMSC
         MVCL  4,14                    COPY COMMAND LIST FROM OLD $UPT
         LR    2,4
CTLC     DS    0H
         CLC   CC,=H'1'                CTLCMD PARAMETER DEFINED ?
         BNE   CTLC1                   NO ...
         TM    CCID+6,X'80'            PARAMETER IS PRESENT ?
         BNO   CTLC1                   NO ...
         MVC   0(4,2),=C'CTL '
         LA    3,CCID                  A(FIRST PDE)
         BAL   14,INITCMDL
         LTR   15,15
         BZ    CTLCD
         ST    2,$UPTCTLC              SET A(CONTROL COMMAND LIST)
         LR    2,15                    A(NEXT FREE SPACE IN $UPT)
         B     TSOC
CTLC1    DS    0H
         CLC   CC,=H'2'
         BNE   CTLC2
CTLCD    DS    0H
         XC    $UPTCTLC,$UPTCTLC
         B     TSOC
CTLC2    DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   CTLCD                   NO ....
         L     14,$UPTCTLC-$UPT(6)
         LTR   14,14
         BZ    CTLCD
         LH    15,4(14)
         LR    4,2
         LR    5,15
         ST    2,$UPTCTLC
         MVCL  4,14                    COPY COMMAND LIST FROM OLD $UPT
         LR    2,4
TSOC     DS    0H
         CLC   TC,=H'1'                TSOCMD PARAMETER DEFINED ?
         BNE   TSOC1                   NO ...
         TM    TCID+6,X'80'            PARAMETER IS PRESENT ?
         BNO   TSOC1                   NO ...
         MVC   0(4,2),=C'TSO '
         LA    3,TCID                  A(FIRST PDE)
         BAL   14,INITCMDL
         LTR   15,15
         BZ    TSOCD
         ST    2,$UPTTSOC              SET A(TSO COMMAND LIST)
         LR    2,15                    A(NEXT FREE SPACE IN $UPT)
         B     LTNL
TSOC1    DS    0H
         CLC   TC,=H'2'
         BNE   TSOC2
TSOCD    DS    0H
         XC    $UPTTSOC,$UPTTSOC
         B     LTNL
TSOC2    DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   TSOCD                   NO ....
         L     14,$UPTTSOC-$UPT(6)
         LTR   14,14
         BZ    TSOCD
         LH    15,4(14)
         LR    4,2
         LR    5,15
         ST    2,$UPTTSOC
         MVCL  4,14                    COPY COMMAND LIST FROM OLD $UPT
         LR    2,4
         SPACE  3
LTNL     DS    0H
         CLC   LTERM,=H'1'             LTERM PARAMETER DEFINED ?
         BNE   LTNL1                   NO ...
         TM    LTNID+6,X'80'           PARAMETER IS PRESENT ?
         BNO   LTNL1                   NO ...
         MVC   0(4,2),=C'LTN '
         LA    3,LTNID                 A(FIRST PDE)
         BAL   14,INITCMDL
         LTR   15,15
         BZ    LTNLD
         ST    2,$UPTLTN               SET A(LTERM LIST)
         LR    2,15                    A(NEXT FREE SPACE IN $UPT)
         B     GETP090
LTNL1    DS    0H
         CLC   LTERM,=H'2'             NOLTERM PARAMETER DEFINED ?
         BNE   LTNL2                   NO ...
LTNLD    DS    0H
         XC    $UPTLTN,$UPTLTN
         B     GETP090
LTNL2    DS    0H
         TM    MYFLAG,ALTREQ           ALTER PROFILE REQUESTED ?
         BNO   LTNLD                   NO ....
         L     14,$UPTLTN-$UPT(6)
         LTR   14,14
         BZ    LTNLD
         LH    15,4(14)
         LR    4,2
         LR    5,15
         ST    2,$UPTLTN
         MVCL  4,14                    COPY LTERM LIST FROM OLD $UPT
         LR    2,4
         SPACE  3
GETP090  DS    0H                      FREE UNUSED SPACE OF $UPT
         LR    3,1                     SAVE BASE OF $UPT
         LA    2,7(2)                  GET NEXT DOUBLEWORD BOUNDARY
         SRL   2,3                      .
         SLL   2,3                      .
         SR    2,1                     GET LENGTH OF UNUSED SPACE
         SR    0,0
         ICM   0,B'0111',$UPTLEN       GET ALLOCATED LENGTH FOR $UPT
         CR    0,2                     UNUSED SPACE ?
         BNH   CHAINPRF                NO ...
         SR    0,2                     GET LENGTH OF UNUSED SPACE
         CH    0,=H'8'                 UNUSED SPACE IS TO SMALL ?
         BL    CHAINPRF                YES ...
         AR    1,2                     START OF UNUSED SPACE
         ICM   2,B'0111',$UPTLEN-$UPT(3) GET NEW LENGTH OF $UPT
         SR    2,0                        .
         STCM  2,B'0111',$UPTLEN-$UPT(3)  .
         ICM   0,B'1000',=AL1($UPTSUBP) SUBPOOL ID
         FREEMAIN R,LV=(0),A=(1)
         SPACE  3
CHAINPRF DS    0H
         LR    1,3                     RESTORE BASE OF $UPT
         LA    15,ADDPROF              ADD A PROFILE
         TM    $UPTFLG1,$UPTDFLT
         BNO   CHAINIT
         LA    15,ADFLT                ADD A DEFAULT PROFILE
CHAINIT  DS    0H
         BALR  14,15
         DROP  1
         LR    2,1
         USING  $UPT,2
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'803I'
         ST    15,MTINSRT2             'ADDED' / 'ALTERED'
         LA    15,$UPTUID
         ST    15,MTINSRT1
         IC    15,$UPTUIDL
         STC   15,MTLEN1
         MVI   MTLEN2,8
         L     15,$ECTEFF2
         BALR  14,15
*
         L     15,PROFILE
         CLI   0(15),C'*'              ALTER * REQUESTED ?
         BNE   RC00
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BE    RC00
         CLC   TYPE,=H'4'              CURRENT KEYWORD DEFINED ?
         BE    RC00
         L     15,$UPTNEXT
         LTR   15,15
         BZ    RC00
         B     ALTP030
         DROP  1,2
         EJECT
*---------------------------------------------------------------------*
LISTPROF DS    0H                      LIST PROFILE
*---------------------------------------------------------------------*
         L     15,$ECTMTPL
         MVC   MTMSGID-MTPLPTR(4,15),=C'807I'
         CLC   TYPE,=H'4'              CURRENT KEYWORD DEFINED ?
         BE    LISTCURR                YES ...
         L     3,$ECT$UPT
         USING $UPT,3
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BNE   LISTSPEC                NO ...
         L     3,$ECTDUPT
         LTR   3,3
         BZ    NODPROF
         B     LISTHDR
LISTCURR DS    0H
         L     1,$ECTMTPL
         L     3,$ECTCUPT
         LTR   3,3
         BNZ   LISTHDR2
         MVC   MTMSGID-MTPLPTR(4,1),=C'802C'
         B     NOTCURR
LISTSPEC DS    0H
         LTR   3,3
         BZ    NOPROF
LISTLOOP DS    0H
         L     14,PROFILE              A(PROFILE NAME)
         CLI   0(14),C'*'              LIST ALL REQUESTED ?
         BE    LISTHDR                 YES ...
LISTLOOK DS    0H
         LH    1,PROFILE+4             L'PROFILE NAME
         CLM   1,B'0001',$UPTUIDL      SAME LENGTH ?
         BNE   LISTNEXT                NO ...
         BCTR  1,0
         EX    1,CLCPROF               SAME NAME ?
         BE    LISTHDR                 YES ...
LISTNEXT DS    0H
         L     3,$UPTNEXT
         LTR   3,3
         BZ    NOTFOUND
         B     LISTLOOP
LISTHDR  DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         CLC   TYPE,=H'1'              USER KEYWORD DEFINED ?
         BE    LISTHDRU                YES ...
         CLC   TYPE,=H'2'              GROUP KEYWORD DEFINED ?
         BNE   LISTHDR1                NO ...
         TM    $UPTFLG1,$UPTGRP        GROUP PROFILE ?
         BNO   LISTEND                 NO ...
         B     LISTHDR1
LISTHDRU DS    0H
         TM    $UPTFLG1,$UPTUSER       USER PROFILE ?
         BNO   LISTEND                 NO ...
LISTHDR1 DS    0H
         TM    MYFLAG,AUTH
         BO    LISTHDR2
         L     14,$ECTCUPT
         LTR   14,14
         BZ    CHECKCS
         CLC   $UPTUID,$UPTUID-$UPT(14)
         BE    LISTHDR2
         CLC   $UPTOWNR,$UPTUID-$UPT(14)
         BE    LISTHDR2
         B     LISTEND
LISTHDR2 DS    0H
         OI    MYFLAG,ANYPROC          SET FLAG
*        OI    MTSW1,MTNOIDSW          NO MESSAGE ID IS NEEDED
         MVC   MTMSGID,=C'880I'        LIST TITLE
         LA    15,$UPTUID
         ST    15,MTINSRT1
         IC    15,$UPTUIDL
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
LISTTYPE DS    0H
         MVC   MTMSGID,=C'881U'
LISTTYPG DS    0H
         TM    $UPTFLG1,$UPTGRP
         BNO   LISTTYPD
         MVC   MTMSGID,=C'881G'
         B     LISTTYP
LISTTYPD DS    0H
         TM    $UPTFLG1,$UPTDFLT
         BNO   LISTTYP
         MVC   MTMSGID,=C'881D'
LISTTYP  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTOWNR DS    0H
         CLI   $UPTOWNR,C' '
         BE    LISTNOWN
         MVC   MTMSGID,=C'882I'
         LA    14,$UPTOWNR
         ST    14,MTINSRT1
         MVI   MTLEN1,8
         B     LISTOWN
LISTNOWN DS    0H
         MVC   MTMSGID,=C'882N'
LISTOWN  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTMOD  DS    0H
         MVC   MTMSGID,=C'883I'
         LA    14,$UPTMOD
         ST    14,MTINSRT1
         MVI   MTLEN1,8
         L     15,$ECTEFF2
         BALR  14,15
LISTCOPY DS    0H
         MVC   MTMSGID,=C'884N'
         CLI   $UPTCOPY,C' '
         BE    LISTNCOP
         MVC   MTMSGID,=C'884I'
         LA    14,$UPTCOPY
         ST    14,MTINSRT1
         MVI   MTLEN1,8
LISTNCOP DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTPCBT DS    0H
         TM    $UPTFLG2,$UPTIO
         BNO   LISTPCBA
         MVC   MTMSGID,=C'885I'
         B     LISTPCB
LISTPCBA DS    0H
         TM    $UPTFLG2,$UPTALT
         BNO   LISTPCBE
         MVC   MTMSGID,=C'885A'
         B     LISTPCB
LISTPCBE DS    0H
         TM    $UPTFLG2,$UPTEXPR
         BNO   LISTFIDT
         MVC   MTMSGID,=C'885E'
LISTPCB  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTFIDT DS    0H
         MVC   MTMSGID,=C'886N'
         TM    $UPTFLG1,$UPTFID
         BNO   LISTFID
         MVC   MTMSGID,=C'886I'
LISTFID  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTCTRT DS    0H
         MVC   MTMSGID,=C'887N'
         TM    $UPTFLG1,$UPTDCTR
         BNO   LISTCTR
         MVC   MTMSGID,=C'887I'
LISTCTR  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
LISTLTN  DS    0H
         L     2,$UPTLTN
         LTR   2,2
         BZ    LISTLTNN
         MVC   MTMSGID,=C'895N'
         LA    14,6(2)
         LH    15,4(2)
         SH    15,=H'6'
LISTLTNC DS    0H
         SR    5,5
         CH    15,=H'40'
         BNH   LISTLTNL
         LR    4,14
         LR    5,15
         LH    15,=H'40'
         LA    2,0(15,14)
LISTLTNB DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LISTLTNB
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LISTLTNL
LISTLTNL DS    0H
         ST    14,MTINSRT1
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         LTR   5,5
         BZ    LISTAUTH
         MVC   MTMSGID,=C'895C'
         LR    14,4
         LR    15,5
         B     LISTLTNC
LISTLTNN DS    0H
         MVC   MTMSGID,=C'895I'
         L     15,$ECTEFF2
         BALR  14,15
LISTAUTH DS    0H
         MVC   MTMSGID,=C'897I'
         L     15,$ECTEFF2
         BALR  14,15
LISTIMS  DS    0H
         MVC   MTMSGID,=C'898I'
         L     2,$UPTIMSC
         LTR   2,2
         BZ    LISTIMSN
         LA    14,6(2)
         LH    15,4(2)
         SH    15,=H'6'
LISTIMSC DS    0H
         SR    5,5
         CH    15,=H'50'
         BNH   LISTIMSL
         LR    4,14
         LR    5,15
         LH    15,=H'50'
         LA    2,0(15,14)
LISTIMSB DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LISTIMSB
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LISTIMSL
LISTIMSN DS    0H
         LA    14,=C'** NONE **'
         LA    15,10
         SR    5,5
LISTIMSL DS    0H
         ST    14,MTINSRT1
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         LTR   5,5
         BZ    LISTCTL
         MVC   MTMSGID,=C'899I'
         LR    14,4
         LR    15,5
         B     LISTIMSC
LISTCTL  DS    0H
         MVC   MTMSGID,=C'898C'
         L     2,$UPTCTLC
         LTR   2,2
         BZ    LISTCTLN
         LA    14,6(2)
         LH    15,4(2)
         SH    15,=H'6'
LISTCTLC DS    0H
         SR    5,5
         CH    15,=H'50'
         BNH   LISTCTLL
         LR    4,14
         LR    5,15
         LH    15,=H'50'
         LA    2,0(15,14)
LISTCTLB DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LISTCTLB
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LISTCTLL
LISTCTLN DS    0H
         LA    14,=C'** NONE **'
         LA    15,10
         SR    5,5
LISTCTLL DS    0H
         ST    14,MTINSRT1
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         LTR   5,5
         BZ    LISTTSO
         MVC   MTMSGID,=C'899C'
         LR    14,4
         LR    15,5
         B     LISTCTLC
LISTTSO  DS    0H
         MVC   MTMSGID,=C'898T'
         L     2,$UPTTSOC
         LTR   2,2
         BZ    LISTTSON
         LA    14,6(2)
         LH    15,4(2)
         SH    15,=H'6'
LISTTSOC DS    0H
         SR    5,5
         CH    15,=H'50'
         BNH   LISTTSOL
         LR    4,14
         LR    5,15
         LH    15,=H'50'
         LA    2,0(15,14)
LISTTSOB DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LISTTSOB
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LISTTSOL
LISTTSON DS    0H
         LA    14,=C'** NONE **'
         LA    15,10
         SR    5,5
LISTTSOL DS    0H
         ST    14,MTINSRT1
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         LTR   5,5
         BZ    LISTMVS
         MVC   MTMSGID,=C'899T'
         LR    14,4
         LR    15,5
         B     LISTTSOC
LISTMVS  DS    0H
         MVC   MTMSGID,=C'898M'
         CLI   $UPTAUTH,$UPTANON
         BNE   LMVS010
         LA    0,=C'NONE'
         ST    0,MTINSRT1
         MVI   MTLEN1,4
         B     LMVS050
LMVS010  DS    0H
         LA    2,AUTHC
         MVC   0(4,2),=C'INFO'
         LA    2,4(2)
         TM    $UPTAUTH,$UPTASYS
         BNO   LMVS020
         MVC   0(5,2),=C', SYS'
         LA    2,5(2)
LMVS020  DS    0H
         TM    $UPTAUTH,$UPTAIO
         BNO   LMVS030
         MVC   0(4,2),=C', IO'
         LA    2,4(2)
LMVS030  DS    0H
         TM    $UPTAUTH,$UPTACON
         BNO   LMVS040
         MVC   0(6,2),=C', CONS'
         LA    2,6(2)
LMVS040  DS    0H
         LA    0,AUTHC
         ST    0,MTINSRT1
         SR    2,0
         STC   2,MTLEN1
LMVS050  DS    0H
         L     15,$ECTEFF2
         BALR  14,15
*
LISTEND  DS    0H
*        NI    MTSW1,FF-MTNOIDSW       MESSAGE ID IS NEEDED
         L     14,PROFILE              A(PROFILE NAME)
         CLI   0(14),C'*'              LIST ALL REQUESTED ?
         BNE   LISTRC00                NO ...
         CLC   TYPE,=H'4'              CURRENT KEYWORD DEFINED ?
         BE    LISTRC00                YES ...
         L     3,$UPTNEXT
         LTR   3,3
         BNZ   LISTHDR
         DROP  1,3
LISTRC00 DS    0H
         TM    MYFLAG,ANYPROC          ANY PROFILE PROCESSED ?
         BO    RC00                    YES ...
         B     NOTFOUND
         SPACE 3
         EJECT
*---------------------------------------------------------------------*
DELPROF  DS    0H                      DELETE A PROFILE
*---------------------------------------------------------------------*
         L     15,$ECTMTPL
         MVC   MTMSGID-MTPLPTR(4,15),=C'808I'
         L     3,$ECT$UPT
         USING $UPT,3
         CLC   TYPE,=H'3'              DEFAULT KEYWORD DEFINED ?
         BNE   DELSPEC                 NO ...
         L     3,$ECTDUPT
         LTR   3,3
         BZ    NODPROF
         XC    $ECTDUPT,$ECTDUPT
         B     DELFND1
DELSPEC  DS    0H
         LTR   3,3
         BZ    NOPROF
DELLOOP  DS    0H
         L     14,PROFILE              A(PROFILE NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BE    DELFND                  YES ...
DELLOOK  DS    0H
         LH    1,PROFILE+4             L'PROFILE NAME
         CLM   1,B'0001',$UPTUIDL      SAME LENGTH ?
         BNE   DELNEXT                 NO ...
         BCTR  1,0
         EX    1,CLCPROF               SAME NAME ?
         BE    DELFND                  YES ...
DELNEXT  DS    0H
         L     3,$UPTNEXT
         LTR   3,3
         BZ    NOTFOUND
         B     DELLOOP
DELFND   DS    0H
         CLC   TYPE,=H'1'              USER KEYWORD DEFINED ?
         BE    DELFNDU                 YES ...
         CLC   TYPE,=H'2'              GROUP KEYWORD DEFINED ?
         BE    DELFNDG                 YES ...
         B     DELFND1                 DEL GROUP & USER PROFILE
DELFNDU  DS    0H
         TM    $UPTFLG1,$UPTUSER       USER PROFILE ?
         BO    DELFND1                 YES ...
         L     3,$UPTNEXT
         B     DELEND
DELFNDG  DS    0H
         TM    $UPTFLG1,$UPTGRP        GROUP PROFILE ?
         BO    DELFND1                 YES ...
         L     3,$UPTNEXT
         B     DELEND
DELFND1  DS    0H
         TM    $UPTFLG1,$UPTUSE        $UPT IS CURRENT $UPT ?
         BNO   DELNCUPT                NO ...
         L     14,$ECTDUPT
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'804W'
         LTR   14,14                   ANY DEFAULT PROFILE ?
         BZ    DELNODEF                NO ...
         MVC   MTMSGID,=C'804I'
         LA    15,$UPTUID-$UPT(0,14)   NAME OF DEFAULT PROFILE
         ST    15,MTINSRT2
         IC    15,$UPTUIDL-$UPT(0,14)
         STC   15,MTLEN2
         OI    $UPTFLG1-$UPT(14),$UPTUSE
DELNODEF DS    0H
         ST    14,$ECTCUPT             SET CURRENT PROFILE TO DEFAULT
         LA    15,$UPTUID
         ST    15,MTINSRT1
         IC    15,$UPTUIDL
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
DELNCUPT DS    0H
         TM    $UPTFLG1,$UPTDFLT       $UPT IS DEFAULT $UPT ?
         BO    DELLINCH                YES ...
         LM    4,5,$UPTPREV            GET LINKAGE POINTERS
         LTR   4,4                     FIRST IN CHAIN ?
         BZ    DELFINCH                YES ...
         ST    5,$UPTNEXT-$UPT(4)      SAVE NEXT AS NEXT OF PREV
         B     DELCHND
DELFINCH DS    0H
         ST    5,$ECT$UPT              SAVE NEXT AS FIRST IN CHAIN
DELCHND  DS    0H
         LTR   5,5                     LAST IN CHAIN ?
         BZ    DELLINCH                YES ...
         ST    4,$UPTPREV-$UPT(5)      SAVE PREV AS PREV OF NEXT
DELLINCH DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'803I'
         LA    15,$UPTUID
         ST    15,MTINSRT1
         IC    15,$UPTUIDL
         STC   15,MTLEN1
         LA    15,=CL7'DELETED'
         ST    15,MTINSRT2
         MVI   MTLEN2,7
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         L     0,$UPTLNG
         LTR   0,0                     IS SYSTEM DEFAULT PROFILE ?
         BZ    RC00                    YES ...
         TM    $UPTFLG1,$UPTUSER       PROFILE IS USER PROFILE ?
         BO    DELUSR                  YES ...
         TM    $UPTFLG1,$UPTGRP        PROFILE IS GROUP PROFILE ?
         BNO   DEL$UPT                 NO ...
DELGRP   DS    0H
         LH    14,$ECTGUPT
         BCTR  14,0
         STH   14,$ECTGUPT
         B     DEL$UPT
DELUSR   DS    0H
         LH    14,$ECTUUPT
         BCTR  14,0
         STH   14,$ECTUUPT
DEL$UPT  DS    0H
         LR    1,3
         L     3,$UPTNEXT
         FREEMAIN R,LV=(0),A=(1)
         CLC   TYPE,=H'3'              DEFAULT SPECIFIED ?
         BE    RC00                    YES ...
DELEND   DS    0H
         L     14,PROFILE              A(PROFILE NAME)
         CLI   0(14),C'*'              DEL ALL REQUESTED ?
         BNE   RC00                    NO ...
         LTR   3,3                     ALL PROFILES DELETED ?
         BNZ   DELFND                  NO ...
         B     RC00
         DROP  3
*
         EJECT
NOPROF   DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         L     15,PROFILE
         ST    15,MTINSRT1
         CLI   0(15),C'*'
         BNE   NOSTAR
         MVI   MTMSGID+3,C'*'
NOSTAR   DS    0H
         LH    15,PROFILE+4
         STC   15,MTLEN1
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         B     RC12
*
NODPROF  DS     0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'801D'
         L     15,$ECTEFF2
         BALR  14,15
         DROP  1
         B     RC12
*
         SPACE 3
NOTFOUND DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'802I'
         L     15,PROFILE
         ST    15,MTINSRT1
         LH    15,PROFILE+4
         STC   15,MTLEN1
NOTCURR  DS    0H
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
         SPACE 3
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
*        BALR  ROUTINES
*---------------------------------------------------------------------*
INITCMDL DS    0H
         STM   0,14,BALSA
         USING $UPT,1                  R1=A($UPT)
*                                      R2=A($UPTCMDL)
         USING PDE,3                   R3=A(FIRST PDE)
         LA    4,6(2)
         L     5,GFCPPLP               A(CPPL)
         L     6,$ECTCUPT
INIT0010 DS    0H
         TM    MYFLAG,ALTREQ
         BNO   INIT0020
         CLC   0(3,2),=C'LTN'
         BNE   INIT0015
         L     15,$ECTVCS
         CALL  (15),((5),CTL,(6),CPNAME),VL     CHECK AUTHORITY
         LTR   15,15
         BNZ   INIT0030
         B     INIT0020
INIT0015 DS    0H
         MVI   CMDVERB,C' '
         MVC   CMDVERB+1(L'CMDVERB-1),CMDVERB
         L     14,PDEADDR
         LH    15,PDELEN
         BCTR  15,0
         EX    15,MVCCMD
         L     15,$ECTVCS
         CALL  (15),((5),(2),(6),CMDVERB),VL     CHECK AUTHORITY
         LTR   15,15
         BNZ   INIT0030
INIT0020 DS    0H
         L     14,PDEADDR
         LH    15,PDELEN
         BCTR  15,0
         EX    15,MVCCMDL
         LA    4,1(15,4)
         MVI   0(4),C' '
         LA    4,1(4)
INIT0030 DS    0H
         L     3,PDECHAIN
         SLL   3,8
         SRL   3,8
         LTR   3,3
         BNZ   INIT0010
INIT0090 DS    0H
         LA    15,0(4)
         SR    4,2
         STH   4,4(2)
         LA    4,6
         CH    4,4(2)
         BL    INIT0100
         SR    15,15
INIT0100 DS    0H
         LM    0,14,BALSA
         BR    14
         SPACE
         DROP  1,3
MVCCMDL  MVC   0(0,4),0(14)
MVCCMD   MVC   CMDVERB(0),0(14)
CMDVERB  DC    CL8' '
         SPACE 3
SRCHPROF DS    0H
         STM   0,14,BALSA
         L     15,$ECT$UPT             A(FIRST $UPT)
         USING $UPT,15
         LTR   15,15                   ANY PROFILE DEFINED ?
         BZ    SRCHEND                 NO ...
         L     14,PROFILE              A(PROFILE NAME)
         LH    1,PROFILE+4             L'PROFILE NAME
         LR    2,1
         BCTR  1,0                     R1=EXECUTABLE LENGTH
SRCHCOMP DS    0H
         CLM   2,B'0001',$UPTUIDL      SAME LENGTH ?
         BNE   SRCHNEXT                NO ...
         EX    1,SRCHCLC               SAME PROFILE NAME ?
         BE    SRCHEND                 YES ...
SRCHNEXT DS    0H
         L     15,$UPTNEXT
         LTR   15,15                   LAST BLOCK IN CHAIN ?
         BNZ   SRCHCOMP
SRCHEND  DS    0H
         LM    0,14,BALSA
         BR    14                      REG15=A($UPT), 0 IF NOT FOUND
         SPACE
SRCHCLC  CLC   $UPTKEY(0),0(14)        COMPARE PROFILE NAME
         DROP  15
         SPACE 3
ADDPROF  DS    0H
         STM   0,14,BALSA
         L     15,$ECT$UPT             A(FIRST $UPT)
         USING $UPT,15
         LTR   15,15                   NO PROFILE DEFINED ?
         BZ    ADD0080                 YES ...
ADD0010  DS    0H
         CLC   $UPTKEY,$UPTKEY-$UPT(1) COMPARE PROFILE NAME
         BH    ADD0050
         BE    ADD0060
         L     2,$UPTNEXT
         LTR   2,2                     LAST BLOCK IN CHAIN ?
         BZ    ADD0070                 YES ...
         LR    15,2                    GET A(NEXT BLOCK)
         B     ADD0010
ADD0050  DS    0H                      CHAIN $UPT BEFORE CURRENT BLK
         LM    2,3,$UPTPREV            GET LINKAGE POINTERS
         ST    2,$UPTPREV-$UPT(1)      SAVE PREV OF CURR AS PREV IN NEW
         ST    15,$UPTNEXT-$UPT(1)     SAVE CURRENT AS NEXT IN NEW
         ST    1,$UPTPREV              SAVE NEW AS PREV OF CURRENT
         LTR   2,2                     FIRST BLOCK IN CHAIN
         BZ    ADD0052                 YES ...
         ST    1,$UPTNEXT-$UPT(2)      SAVE NEW AS NEXT OF PREV
         B     ADDED
ADD0052  DS    0H
         ST    1,$ECT$UPT              SAVE NEW BLK AS FIRST IN CHAIN
         B     ADDED
         SPACE 3
ADD0060  DS    0H                      ALTER EXISTING $UPT CTL BLK
         LM    2,3,$UPTPREV            GET LINKAGE POINTERS
         STM   2,3,$UPTPREV-$UPT(1)    SET LINKAGE POINTERS IN NEW BLK
         LTR   2,2                     CURRENT IS FIRST IN CHAIN ?
         BZ    ADD0062                 YES ...
         ST    1,$UPTNEXT-$UPT(2)      SAVE NEW AS NEXT IN PREV BLK
         B     ADD0064
ADD0062  DS    0H
         ST    1,$ECT$UPT              SAVE NEW AS FIRST IN CHAIN
ADD0064  DS    0H
         LTR   3,3                     CURRENT IS LAST IN CHAIN ?
         BZ    ADD0066                 YES ...
         ST    1,$UPTPREV-$UPT(3)      SAVE NEW AS PREV OF NEXT BLK
ADD0066  DS    0H
         TM    $UPTFLG1,$UPTUSE        PROFILE IN USE ?
         BNO   ADD0068                 NO ...
         ST    1,$ECTCUPT              SAVE NEW AS CURRENT PROFILE
         OI    $UPTFLG1-$UPT(1),$UPTUSE
ADD0068  DS    0H
         L     0,$UPTLNG               GET LENGTH OF CURRENT BLOCK
         LR    1,15                    A(CURRENT BLOCK)
         FREEMAIN R,LV=(0),A=(1)       FREE STORAGE
         B     ALTERED
ADD0070  DS    0H                      LAST IN CHAIN
         ST    1,$UPTNEXT              SAVE NEW AS NEXT OF CURRENT
         ST    15,$UPTPREV-$UPT(1)     SAVE CURRENT AS PREV OF NEW
         B     ADDED
ADD0080  DS    0H                      FIRST BLK (NO CHAIN)
         ST    1,$ECT$UPT
         B     ADDED
ALTERED  DS    0H
         LA    15,=CL8'ALTERED'
         B     ADD0090
ADDED    DS    0H
         LA    15,=CL8'ADDED'
         TM    $UPTFLG1-$UPT(1),$UPTUSER
         BO    ADDEDUSR
ADDEDGRP DS    0H
         LH    14,$ECTGUPT
         LA    14,1(14)
         STH   14,$ECTGUPT
         B     ADD0090
ADDEDUSR DS    0H
         LH    14,$ECTUUPT
         LA    14,1(14)
         STH   14,$ECTUUPT
ADD0090  DS    0H
         LM    0,14,BALSA
         BR    14
         DROP  15
         SPACE 3
ADFLT    DS    0H                      ADD/ALTER DEFAULT PROFILE
         STM   0,14,BALSA
         L     15,$ECTDUPT             A(CURRENT DEFAULT PROFILE)
         USING $UPT,15
         ST    1,$ECTDUPT              SAVE NEW DEFAULT PROFILE
         LTR   15,15                   DEFAULT PROFILE DEFINED ?
         BZ    ADFLTADD                NO ...
         TM    $UPTFLG1,$UPTUSE        PROFILE IN USE ?
         BNO   ADFLTNIU                NO ...
         ST    1,$ECTCUPT              SAVE NEW AS CURRENT PROFILE
         OI    $UPTFLG1-$UPT(1),$UPTUSE
ADFLTNIU DS    0H                      ALTER DEFAULT PROFILE
         L     0,$UPTLNG               GET LENGTH OF DEFAULT PROFILE
         LTR   0,0                     IS IT SYSTEM DEFAULT PROFILE ?
         BZ    ADFLTREP                YES ... NO FREEMAIN NEEDED
         LR    1,15                    A(CURRENT DEFAULT PROFILE)
         FREEMAIN R,LV=(0),A=(1)       FREE $UPT
ADFLTREP DS    0H                      ALTER DEFAULT PROFILE
         LA    15,=CL8'ALTERED'
         B     ADFLTEND
ADFLTADD DS    0H                      ADD DEFAULT PROFILE
         LA    15,=CL8'ADDED'
ADFLTEND DS    0H
         LM    0,14,BALSA
         BR    14
         DROP  15
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
BALSA    DC    18A(0)
*
MVCPROF  MVC   $UPTUID-$UPT(0,1),0(14)
CLCPROF  CLC   $UPTUID-$UPT(0,3),0(14)
MVCKEY   MVC   $UPTKEY-$UPT(0,1),0(14)
MVCMOD   MVC   $UPTMOD-$UPT(0,1),0(14)
MVCCOPY  MVC   $UPTCOPY-$UPT(0,1),0(14)
MVCOWNR  MVC   $UPTOWNR-$UPT(0,1),0(14)
*
CPNAME   DC    CL8'PROFILE'
CTL      DC    C'CTL'
*
AUTHC    DS    CL20
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLPROF)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(0)
*
ECB      DC    F'0'
ANS      DC    F'0'
*
MYFLAG   DC    X'00'
AUTH     EQU   X'80'                   USER IS AUTHORIZED FOR PROFILE
ANYPROC  EQU   X'40'                   ANY PROFILE PROCESSED
ALTREQ   EQU   X'20'                   ALTER PROFILE REQUESTED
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
*     CMD   *PROFILE  ID          USER
*                                 GROUP
*                                 DEFAULT
*                                 CURRENT
*
*                                 LIST
*                                 DELETE
*                                 DEFINE
*                                 ALTER
*
*                                 OWNER(.....)
*
*                                 LTERM(.....)
*                                 NOLTERM
*
*                                 IMSCMD(.....)
*                                 NOIMSCMD
*
*                                 CTLCMD(.....)
*                                 NOCTLCMD
*
*                                 TSOCMD(.....)
*                                 NOTSOCMD
*
*                                 MVSCMD(NONE/SYS/IO/CONS)
*
*                                 COPY(.....)
*                                 NOCOPY
*
*                                 PCB(.....)
*
*                                 MFSMOD(.....)
*
*                                 FID
*                                 NOFID
*
*                                 COUNTER
*                                 NOCOUNTER
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLPROF  IKJPARM
PROFILE  IKJIDENT 'PROFILE NAME',UPPERCASE,PROMPT='PROFILE NAME',      X
               ASTERISK,FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=8
*
TYPE     IKJKEYWD
         IKJNAME 'USER'
         IKJNAME 'GROUP'
         IKJNAME 'DEFAULT'
         IKJNAME 'CURRENT'
*
OPTION   IKJKEYWD DEFAULT='LIST'
         IKJNAME 'LIST'
         IKJNAME 'ALTER'
         IKJNAME 'DEFINE',ALIAS='ADD'
         IKJNAME 'DELETE'
*
OWNER    IKJKEYWD
         IKJNAME 'OWNER',SUBFLD=OWNSF
*
LTERM    IKJKEYWD
         IKJNAME 'LTERM',SUBFLD=LTNSF
         IKJNAME 'NOLTERM'
*
IC       IKJKEYWD
         IKJNAME 'IMSCMD',SUBFLD=ICSF
         IKJNAME 'NOIMSCMD'
*
CC       IKJKEYWD
         IKJNAME 'CTLCMD',SUBFLD=CCSF
         IKJNAME 'NOCTLCMD'
*
TC       IKJKEYWD
         IKJNAME 'TSOCMD',SUBFLD=TCSF
         IKJNAME 'NOTSOCMD'
*
MC       IKJKEYWD
         IKJNAME 'MVSCMD',SUBFLD=MCSF
*
FID      IKJKEYWD
         IKJNAME 'FID',ALIAS='FORMATID'
         IKJNAME 'NOFID',ALIAS='NOFORMATID'
*
COUNTER  IKJKEYWD
         IKJNAME 'COUNTER',ALIAS=('CTR','GENCOUNTER','GENCTR')
         IKJNAME 'NOCOUNTER',ALIAS=('NOCTR','NOGENCOUNTER','NOGENCTR')
*
COPY     IKJKEYWD
         IKJNAME 'COPY',SUBFLD=COPYSF
         IKJNAME 'NOCOPY'
*
PCB      IKJKEYWD
         IKJNAME 'PCB',SUBFLD=PCBSF
*
MFSMOD   IKJKEYWD
         IKJNAME 'MFSMOD',SUBFLD=MFSSF,ALIAS='MODNAME'
*
ICSF     IKJSUBF
ICID     IKJIDENT 'IMS/VS COMMAND',                                    X
               PROMPT='IMSCMD VALUE',ASTERISK,VALIDCK=IMSVCR,          X
               UPPERCASE,LIST,FIRST=ALPHA,OTHER=ALPHA,MAXLNTH=3
*
CCSF     IKJSUBF
CCID     IKJIDENT 'CONTROL COMMAND',                                   X
               PROMPT='CTLCMD VALUE',ASTERISK,VALIDCK=CTLVCR,          X
               UPPERCASE,LIST,FIRST=ALPHA,OTHER=ALPHA,MAXLNTH=8
*
TCSF     IKJSUBF
TCID     IKJIDENT 'TSO COMMAND NAME',                                  X
               PROMPT='TSOCMD VALUE',                                  X
               UPPERCASE,LIST,FIRST=ANY,OTHER=ANY,MAXLNTH=8
*
MCSF     IKJSUBF
MCID     IKJIDENT 'MVS SYSTEM COMMAND GROUP',                          X
               PROMPT='COMMAND GROUP NAME',VALIDCK=VCKAUTH,            X
               UPPERCASE,LIST,FIRST=ALPHA,OTHER=ALPHA,MAXLNTH=4
*
COPYSF   IKJSUBF
COPYID   IKJIDENT 'COPY DESTINATION NAME',                             X
               PROMPT='COPY VALUE',                                    X
               UPPERCASE,FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
PCBSF    IKJSUBF
PCBK     IKJKEYWD DEFAULT='IO'
         IKJNAME 'IO'
         IKJNAME 'ALTERNATE'
         IKJNAME 'EXPRESS'
*
MFSSF    IKJSUBF
MFSID    IKJIDENT 'MFS MESSAGE OUTPUT DESCRIPTOR',                     X
               PROMPT='MFSMOD VALUE',                                  X
               UPPERCASE,FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
OWNSF    IKJSUBF
OWNID    IKJIDENT 'PROFILE OWNER',                                     X
               PROMPT='PROFILE OWNER',                                 X
               UPPERCASE,FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=8
*
LTNSF    IKJSUBF
LTNID    IKJIDENT 'LTERM NAME',                                        X
               PROMPT='LTERM NAME',ASTERISK,                           X
               UPPERCASE,LIST,FIRST=ALPHA,OTHER=ANY,MAXLNTH=8
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS VALIDITY CHECKING ROUTINE
*---------------------------------------------------------------------*
*
IMSVCR   DS    0H
         USING *,15
         SAVE  (14,12),,IMSVCR-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         L     2,=V(IMSCTAB)
         B     VCR
         SPACE 3
*
CTLVCR   DS    0H
         USING *,15
         SAVE  (14,12),,CTLVCR-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         L     2,=V(CTLCTAB)
         SPACE 5
VCR      DS    0H
         BALR  10,0
         USING *,10
         L     4,0(1)                  A(PDE)
         USING PDE,4
         L     5,PDEADDR               A(PARAMETER)
         LH    6,PDELEN                L'PARAMETER
         DROP  4
         SR    15,15
VCR000   DS    0H
         IC    15,0(2)                 LENGTH OF ENTRY
         LTR   15,15                   LENGTH IS ZERO ?
         BZ    VCRRC04                 YES ...
         CR    6,15                    SAME LENGTH ?
         BNE   VCR010                  NO ...
         BCTR  15,0
         EX    15,VCRCLC               VALID COMMAND FOUND ?
         BE    VCRRC00                 YES ...
VCR010   DS    0H
         LA    2,9(2)                  NEXT ENTRY
         B     VCR000
VCRRC04  DS    0H
         LA    15,4
         B     VCRRET
VCRRC00  DS    0H
         LA    15,0
VCRRET   DS    0H
         RETURN (14,12),T,RC=(15)
*
VCRCLC   CLC   0(0,5),1(2)
*
         SPACE 5
VCKAUTH  DS    0H
         SAVE  (14,12),,VCKAUTH-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         BALR  10,0
         USING *,10
         L     4,0(1)                  A(PDE)
         USING PDE,4
         L     5,PDEADDR               A(PARAMETER)
         LH    6,PDELEN                L'PARAMETER
         DROP  4
         SR    15,15
         LA    2,VCATAB
VCA000   DS    0H
         IC    15,0(2)                 LENGTH OF ENTRY
         LTR   15,15                   LENGTH IS ZERO ?
         BZ    VCARC04                 YES ...
         CR    6,15                    SAME LENGTH ?
         BNE   VCA010                  NO ...
         BCTR  15,0
         EX    15,VCACLC               VALID COMMAND FOUND ?
         BNE   VCA010                  NO ...
         OC    AUTHF,5(2)              SET AUTHFLAG
         B     VCARC00                 YES ...
VCA010   DS    0H
         LA    2,6(2)                  NEXT ENTRY
         B     VCA000
VCARC04  DS    0H
         LA    15,4
         B     VCARET
VCARC00  DS    0H
         LA    15,0
VCARET   DS    0H
         RETURN (14,12),T,RC=(15)
*
VCACLC   CLC   0(0,5),1(2)
*
VCATAB   DS    0H
         DC    AL1(4),C'NONE',X'1F'
         DC    AL1(3),C'ALL ',X'E0'
         DC    AL1(4),C'INFO',X'00'
         DC    AL1(3),C'SYS ',X'80'
         DC    AL1(2),C'IO  ',X'40'
         DC    AL1(4),C'CONS',X'20'
         DC    AL1(0),X'FF'
*
AUTHF    DC    X'00'
*
         LTORG
         EJECT
*---------------------------------------------------------------------*
*        VALID IMS COMMAND VERBS
*---------------------------------------------------------------------*
IMSCTAB  CSECT
         DC    AL1(1),C'*       '      ALL COMMANDS
         DC    AL1(3),C'ASS     '      ASSIGN
         DC    AL1(3),C'BRO     '      BROADCAST
         DC    AL1(3),C'CHA     '      CHANGE
         DC    AL1(3),C'CHE     '      CHECKPOINT
         DC    AL1(3),C'CLS     '      CLSDST
         DC    AL1(3),C'COM     '      COMPT
         DC    AL1(3),C'DBD     '      DBDUMP
         DC    AL1(3),C'DBR     '      DBRECOVERY
         DC    AL1(3),C'DEL     '      DELETE
         DC    AL1(3),C'DEQ     '      DEQUEUE
         DC    AL1(3),C'DIS     '      DISPLAY
         DC    AL1(3),C'END     '      END
         DC    AL1(3),C'EXC     '      EXCLUSIVE
         DC    AL1(3),C'EXI     '      EXIT
         DC    AL1(3),C'FOR     '      FORMAT
         DC    AL1(3),C'IDL     '      IDLE
         DC    AL1(3),C'LOC     '      LOCK
         DC    AL1(3),C'LOG     '      LOG
         DC    AL1(3),C'LOO     '      LOOP
         DC    AL1(3),C'MON     '      MONITOR
         DC    AL1(3),C'MSA     '      MSASSIGN
         DC    AL1(3),C'OPN     '      OPNDST
         DC    AL1(3),C'PST     '      PSTOP
         DC    AL1(3),C'PUR     '      PURGE
         DC    AL1(3),C'QUI     '      QUIT
         DC    AL1(3),C'RDI     '      RDISPLAY
         DC    AL1(3),C'RMC     '      RMCHANGE
         DC    AL1(3),C'RMD     '      RMDELETE
         DC    AL1(3),C'RMG     '      RMGENJCL
         DC    AL1(3),C'RMI     '      RMINIT
         DC    AL1(3),C'RML     '      RMLIST
         DC    AL1(3),C'RMN     '      RMNOTIFY
         DC    AL1(3),C'RST     '      RSTART
         DC    AL1(3),C'SMC     '      SMCOPY
         DC    AL1(3),C'SSR     '      SSR
         DC    AL1(3),C'STA     '      START
         DC    AL1(3),C'STO     '      STOP
         DC    AL1(3),C'TES     '      TEST
         DC    AL1(3),C'TRA     '      TRACE
         DC    AL1(3),C'UNL     '      UNLOCK
         DC    AL1(0),X'FF'
         EJECT
*---------------------------------------------------------------------*
*        VALID CTL COMMAND VERBS
*---------------------------------------------------------------------*
CTLCTAB  CSECT
         DC    AL1(1),C'*       '      ALL COMMANDS
         DC    AL1(4),C'CONTROL '
         DC    AL1(3),C'END     '
         DC    AL1(5),C'GROUP   '
         DC    AL1(4),C'INIT    '
         DC    AL1(4),C'MASK    '
         DC    AL1(7),C'PROFILE '
         DC    AL1(6),C'STATUS  '
         DC    AL1(4),C'TCMD    '
         DC    AL1(7),C'TIMEOUT '
         DC    AL1(7),C'VDELETE '
         DC    AL1(4),C'VGET    '
         DC    AL1(5),C'VLIST   '
         DC    AL1(4),C'VPUT    '
         DC    AL1(0),X'FF'
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         $ECT  DSECT=YES
         $UPT  DSECT=YES
*
PDE      DSECT
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)
PDELEN   DS    H                       L'PARAMETER
PDEFLAG  DS    X                       FLAG
PDERSVD  DS    X                       RESERVED
PDECHAIN DS    A                       LIST CHAIN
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
         IKJECT
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CTLPROF
