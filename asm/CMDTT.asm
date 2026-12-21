CMDTT    TITLE 'CMDTT      CREATE TIMER TICK FOR TIMED COMMANDS'
CMDTT    CSECT
         SAVE  (14,12),,CMDTT-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15                   LOAD FIRST BASE REGISTER
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)             LOAD SECOND BASE REGISTER
         USING CMDTT,10,11
         LA    15,LSA
         ST    15,8(13)                SAVE IN HSA
         ST    13,4(15)                SAVE IN LSA
         LR    13,15
*
         USING CPPL,1
         L     9,CPPLECT
         USING ECT,9
         L     9,ECTUSER
         USING $ECT,9                  ESTABLISH PERM. BASE FOR $ECT
         LTR   9,9                     $ECT AVAILABLE ?
         BZ    RC20                    NO ...
         DROP  1
*
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BNO   RC20                    NO ...
*
         L     8,$ECT$TCQ              GET QUEUE HEADER BLOCK
         LTR   8,8                     $TCQH AVAILABLE ?
         BNZ   BLDECBL                 YES ...
*
         LA    0,$TCQL                 GET LENGTH OF $TCQH
         ICM   0,B'1000',=AL1($TCQSUBP) SUBPOOL ID
         GETMAIN R,LV=(0)
         ST    1,$ECT$TCQ              SET ADDRESS IN $ECT
         LR    2,1
         LR    3,0
         SR    14,14
         SR    15,15
         MVCL  2,14                    CLEAR STORAGE
         LR    8,1
         USING $TCQH,8
         MVC   $TCQID,=C'$TCQ'         INIT EQE CATCHER
         MVI   $TCQSBP,$TCQSUBP        SET SUBPOOL ID
         STCM  0,B'0111',$TCQLEN       SET LENGTH
         XC    $TCQECBQ,$TCQECBQ       CLEAR ECB
         XC    $TCQCTR,$TCQCTR         CLEAR CURRENT TIMER REQUEST
         XC    $TCQECBM,$TCQECBM       CLEAR ECB
         XC    $TCQECBT,$TCQECBT       CLEAR ECB
*
         L     14,$ECTIXPL
         USING $IXPL,14
         TM    $IXPFLG1,$IXP1OSW       USE OS WTOR ?
         BNO   TOSM                    NO ...
         OI    $TCQFLG1,$TCQ1OSW
         B     BLDECBL
TOSM     DS    0H
         TM    $IXPFLG1,$IXP1OSM       USE OS MODIFY ?
         BNO   BLDECBL                 NO ...
         OI    $TCQFLG1,$TCQ1OSM
         DROP  14
*
BLDECBL  DS    0H
         LA    14,$ECTTCQC
         LA    15,$TCQECBQ
         LA    0,$TCQECBM
         LA    1,$TCQECBT
         O     1,=X'80000000'
         STM   14,1,ECBS
*
SETMID   DS    0H
         $WTO  4,'CMDTT:   SETMID POSTED'
*
         XC    $TCQECBM,$TCQECBM       CLEAR ECB
         LA    0,$TCQECBM
         ST    0,MIDECB
         STIMERM SET,                                                  X
               ID=MIDNID,                                              X
               TOD=MIDNIGHT,                                           X
               EXIT=TIMEXIT,                                           X
               PARM=MIDECB
*
         L     15,$ECTVDAT
         CALL  (15),((8)),VL
*
         SLR   1,1
         IC    1,$TCQDAYW              GET DAY OF WEEK
         LA    0,X'0100'               X'00000100'
         SRL   0,0(1)
         STC   0,$TCQDAY1              SET FLAG BYTE
*
         LA    1,32
         SLR   0,0
         IC    0,$TCQDAY               GET DAY OF MONTH
         SR    1,0                     32-DAY OF MONTH
         LA    0,1                     X'00000001'
         SLL   0,0(1)
         ST    0,$TCQDAYM              SET FLAG BYTE
*
         SLR   1,1
         IC    1,$TCQMON               GET MONTH
         LA    0,1                     X'00000001'
         SLL   0,16                    X'00010000'
         SRL   0,0(1)
         STH   0,$TCQMNTH              SET FLAG BYTES
*
STM010   DS    0H
         L     1,=V(CMDHD)
         WXTRN CMDHD
         LTR   1,1
         BZ    STM018
*
         LH    0,0(,1)                 GET NUMBER OF HOLIDAYS
         LA    1,2(1)                  POINT TO FIRST ENTRY
         LTR   0,0                     ANY HOLIDAYS ?
         BZ    STM018                  NO ... MY GOOD, WHAT A COUNTRY !
STM011   DS    0H
         ZAP   P,0(2,1)
         TM    P+1,X'03'               FIXED HOLIDAY ?  (IF SIGN=C)
         BNZ   STM012                  NO ...
         TM    $TCQFLGT,$TCQLEAP       CURRENT YEAR IS LEAP YEAR ?
         BNO   STM013                  NO ...
         CP    P,=P'59'
         BNH   STM013
         AP    P,=P'1'
         B     STM013
STM012   DS    0H
         AP    P,$TCQESON+2(2)
STM013   DS    0H
         CP    P,$TCQDATE+2(2)
         BE    STM019
         LA    1,2(,1)
         BCT   0,STM011
STM018   DS    0H                      NO HOLIDAY
         OI    $TCQDAY2,NHOLIDAY
         NI    $TCQDAY2,X'FF'-HOLIDAY
         B     STM020
STM019   DS    0H                      HOLIDAY
         OI    $TCQDAY2,HOLIDAY
         NI    $TCQDAY2,X'FF'-NHOLIDAY
*
STM020   DS    0H
         L     7,$TCQTRQ               GET FIRST $TCQE
         B     SETTIMER
*
*
*
WAIT     DS    0H
         $WTO  4,'CMDTT:   WAITING'
         WAIT  1,ECBLIST=ECBS,LONG=YES
*
         $WTO  4,'CMDTT:   POSTED'
         TM    $TCQECBT,POSTED         TIMER INTERVAL EXPIRED ?
         BO    SETCMD
         TM    $TCQECBQ,POSTED         $TCQE QUEUE MANIPULATION ?
         BO    SETQUEUE
         TM    $TCQECBM,POSTED         HURREY, ITS AN NEW DAY ?
         BO    SETCMD
         TM    $ECTTCQC,POSTED         CLEANUP REQUEST ?
         BO    CLEANUP
         B     RC20
*
*
*
SETCMD   DS    0H
         $WTO  4,'CMDTT:   SETCMD POSTED'
*
         L     7,$TCQCTR               GET A(CURRENT $TCQE)
         LTR   7,7                     IS ZERO ?
         BZ    SETMID                  YES ...
         USING $TCQE,7
*
         $LOCK $TCQLOCK,STCLREQ        OBTAIN $TCQE QUEUE LOCK
         $WTO  4,'CMDTT:   STC $TCQE LOCK OBTAINED'
*
SETCMDL  DS    0H                      ENTER WITH LOCK OBTAINED
*
         TM    $TCEFLG1,$TCE1DEL       THIS $TCQE IS TO BE DELETED ?
         BNO   STC010                  NO ...
         $WTO  4,'CMDTT:   $TCQE IS TO BE DELETED',ROUTCDE=11
         B     STC099
STC010   DS    0H
         TM    $TCEFLG1,$TCE1HLD       THIS $TCQE IS HELD ?
         BNO   STC012                  NO ...
         $WTO  4,'CMDTT:   $TCQE IS HELD',ROUTCDE=11
         B     STC020
STC012   DS    0H
         TM    $TCQFLG1,$TCQ1HLD       $TCQE QUEUE IS HELD ?
         BNO   STC014                  NO ...
         $WTO  4,'CMDTT:   $TCQE QUEUE IS HELD',ROUTCDE=11
         B     STC020
*
STC014   DS    0H
         MVI   MODCBUF,C' '
         MVC   MODCBUF+1(L'MODCBUF-1),MODCBUF    CLEAR COMMAND BUFFER
         MVI   MODFLG1,X'80'
         MVC   MODFLG2,=AL2(MOD2TOK)
*
         TM    $TCQFLG1,$TCQ1OSM       USE MODIFY FOR TIMER TICK ?
         BO    STCOSM
         TM    $TCQFLG1,$TCQ1OSW       USE WTOR FOR TIMER TICK ?
         BO    STCOSW
*
         B     STCOSW                  GOTO DEFAULT ACTION
*
STCOSM   DS    0H                      USE OS MODIFY FOR TIMER TICK
         MVI   MODCBUF,C'F'
         LA    5,MODCBUF+2             SET CURRENT POSITION
*
         L     6,$ECTSNTA              A(FIRST $SNTAB)
         USING $SNTAB,6
         LA    6,$SNELFST
         USING ZSNDSECT,6
         LA    6,ZMODID                A($SNELEM)
         USING $SNELEM,6
         L     6,$SNSVEA
         LTR   6,6                     ZMODID AVAILABLE ?
         BZ    STC200                  NO ...
         USING $SVELEM,6
         LH    1,$SVLNG
         LTR   1,1                     ZMODID AVAILABLE ?
         BZ    STC200                  NO ...
         BCTR  1,0
         LA    14,0(0,5)
         LA    15,$SVDATA              A(ZMODID VALUE)
         EX    1,MVC                   MOVE MODIFY ID
         LA    5,1(1,5)                SET CURRENT POSITION
         MVI   0(5),C','
         LA    5,1(0,5)                SET CURRENT POSITION
         LH    1,$TCECMDL
         LTR   1,1                     COMMAND LENGTH=0 ?
         BZ    STC020                  YES ...
         BCTR  1,0
         LA    14,0(0,5)
         LA    15,$TCECMD              A(COMMAND STRING)
         EX    1,MVC
         LA    5,1(1,5)                SET CURRENT POSITION
         MVC   0(4,5),=C' ID='
         MVC   4(8,5),$TCERQID
         LA    5,12(0,5)               SET CURRENT POSITION
         MVC   0(4,5),=C'CMD '         SET MODTOKEN
         LA    0,MODIFY
         SR    5,0
         STCM  5,B'0001',MODLEN
         DROP  6
*
         $APF  ON,LOCK=APFLOCK
*
         MODESET KEY=ZERO
         MGCR  MODIFY
         MODESET KEY=NZERO
*
         $APF  OFF,LOCK=APFLOCK
         B     STC020
*
STCOSW   DS    0H
         MVC   MODCBUF(5),=C'R ..,'
         LA    5,MODCBUF+5             SET CURRENT POSITION
*
         L     6,$ECTSNTA              A(FIRST $SNTAB)
         USING $SNTAB,6
         LA    6,$SNELFST
         USING ZSNDSECT,6
         LA    6,ZTRX                  A($SNELEM)
         USING $SNELEM,6
         L     6,$SNSVEA
         LTR   6,6                     ZTRX AVAILABLE ?
         BNZ   STCW002                 YES ...
         $WTO  4,'CMDTT:   $SVELEM FOR ZTRX NOT FOUND'
         B     STC200
STCW002  DS    0H
         USING $SVELEM,6
         LH    1,$SVLNG
         LTR   1,1                     ZTRX AVAILABLE ?
         BNZ   STCW003                 YES ...
         $WTO  4,'CMDTT:   $SVELEM FOR ZTRX NOT FOUND'
         B     STC200
STCW003  DS    0H
         BCTR  1,0
         LA    14,0(0,5)
         LA    15,$SVDATA              A(ZTRX VALUE)
         EX    1,MVC                   MOVE TRANSACTION CODE
         LA    5,2(1,5)                SET CURRENT POSITION
         LH    1,$TCECMDL
         LTR   1,1                     COMMAND LENGTH=0 ?
         BNZ   STCW004                 NO ...
         $WTO  4,'CMDTT:   $TCQE COMMAND LENGTH=0'
         B     STC020
STCW004  DS    0H
         BCTR  1,0
         LA    14,0(0,5)
         LA    15,$TCECMD              A(COMMAND STRING)
         EX    1,MVC
         LA    5,1(1,5)                SET CURRENT POSITION
         MVC   0(4,5),=C'CMD '         SET MODTOKEN
         LA    0,MODIFY
         SR    5,0
         STCM  5,B'0001',MODLEN
         DROP  6
*
         $APF  ON,LOCK=APFLOCK
         MODESET KEY=ZERO
         L     5,$ECT$DA               GET A($DA)
         LH    5,$DAKAIDC-$DA(5)       GET ASID NUMBER OF IMS CTL
*
         L     2,16                    A(CVT)
         L     2,CVTCUCB-CVT(2)        A(UCM)
         LA    4,10                    SET RETRY LIMIT
STCW010  DS    0H
         L     3,UCMRPYQ-UCM(2)        ADDRESS OF FIRST ORE (REPLY-Q)
         USING OREF,3
STCW011  DS    0H
         CH    5,OREASID               ORE FOR IMS WTOR ?
         BNE   STCW012                 NO ...
         CLI   ORELNTH,X'7A'           ORELNTH=122 ?
         BE    STCW020                 YES ...
         MODESET KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
         WTO   'CMD072A  IMS/VS WTOR DFS996I MISSING',ROUTCDE=10
         B     STC020
*
STCW012  DS    0H
         L     3,ORELKP                GET A(NEXT ORE)
         LTR   3,3                     END OF CHAIN ?
         BNZ   STCW011                 NO ...
*
         STIMERM SET,                  WAIT A LITTLE                   X
               ID=TIMERID,                                             X
               BINTVL=HSECS,                                           X
               WAIT=YES
         BCT   4,STCW010               AND TRY AGAIN WITHIN LIMIT
*
STCW013  DS    0H
         MODESET KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
         WTO   'CMD073A  IMS/VS HAS NO OUTSTANDING WTOR',ROUTCDE=10
         B     STC020
*
STCW020  DS    0H
         MVC   MODCBUF+2(2),OREID       'R ..,'
         DROP  3
*
         MGCR  MODIFY
         LR    3,15
*
         MODESET KEY=NZERO
         $APF  OFF,LOCK=APFLOCK
*
         MVI   MODFLG1,X'00'
         MVC   MODFLG2,=X'8000'        MCS FLAGS
         LA    1,MODIFY
         AH    1,MODIFY
         MVC   0(4,1),=X'00000040'     DESC. & ROUT. CODE
         $WTO  1,MF=(E,MODIFY)
*
STC020   DS    0H                      TEST IF $TCQE IS TO BE DELETED
*
         CLC   $TCEDAT2,$TCQDATE       END DATE > CURRENT DATE ?
         BH    STC030                  YES ...
         CLC   $TCETIM2,$TCQTIME       END TIME > CURRENT TIME ?
         BH    STC030                  YES ...
         B     STC099                  REMOVE & DELETE $TCQE
*
STC030   DS    0H                      REQUEUE $TCQE WITH INTERVAL
*
         L     6,$TCETRQF              GET NEXT $TCQE IN OLD POSITION
         L     5,$TCETRQB              GET PREV $TCQE IN OLD POSITION
         L     4,$TCETIM3              GET REQUEST TIME
*
         L     0,$TCEINTV              LOAD INTERVAL
         LTR   0,0                     INTERVAL = 0 ?
         BNZ   STC040                  NO ...
*
         CLC   $TCEDAT2,$TCQDATE       END DATE = CURRENT DATE ?
         BE    STC099                  YES ...  REMOVE & DELETE $TCQE
         L     0,$TCECNT               GET CURRENT INTERVAL COUNT
         LTR   0,0                     INTERVAL COUNT EXCEEDED ?
         BZ    STC099                  YES ...  REMOVE & DELETE $TCQE
         BM    STC031                  NO ... COUNT WITHOUT LIMIT
         BCTR  0,0                     DECREMENT INTERVAL COUNT
         ST    0,$TCECNT
         B     STC100
*
STC031   DS    0H
         SR    0,0
         ICM   0,B'1100',$TCEMNTH      GET REQUESTED MONTH`S
         LTR   0,0                     MONTH(..) DEFINED ?
         BZ    STC031B                 NO ...
         SR    1,1
         IC    1,$TCQMON               GET CURRENT MONTH
         SLL   0,0(1)
         LTR   0,0                     REQUEST EXPIRED ?
         BNZ   STC100                  NO ...
STC031B  DS    0H
         SR    0,0
         ICM   0,B'1111',$TCEDAYM      GET REQUESTED DAYS
         LTR   0,0                     DAYS(...) DEFINED ?
         BZ    STC031C                 NO ...
         SR    1,1
         IC    1,$TCQDAY               GET CURRENT DAY
         SLL   0,0(1)
         LTR   0,0                     REQUEST EXPIRED ?
         BNZ   STC100                  NO ...
STC031C  DS    0H
         TM    $TCEDAY1,WEEKDAY+WEEKEND
         BNZ   STC100
         TM    $TCEDAY2,HOLIDAY+NHOLIDAY
         BNZ   STC100
         L     0,$TCEDAT2
         LTR   0,0                     UNDEFINED ENDDATE ?
         BNM   STC100                  NO ...
         B     STC099                  REMOVE & DELETE $TCQE
*
STC040   DS    0H
         CLI   $TCETIM2,X'FF'          END TIME UNDEFINED ?
         BNE   STC040A                 NO ...
*
         L     0,$TCECNT               GET CURRENT INTERVAL COUNT
         LTR   0,0                     INTERVAL COUNT EXCEEDED ?
         BZ    STC099                  YES ... REMOVE & DELETE $TCQE
         BM    STC040A                 NO ... UNLIMITED INTERVAL COUNT
         BCTR  0,0                     DECREASE INTERVAL COUNTER
         ST    0,$TCECNT               SET NEW INTERVAL COUNT
*
STC040A  DS    0H
         L     0,$TCETIM3              LOAD CURRENT REQUEST TIME
         A     0,$TCEINTV              ADD INTERVAL
         C     0,=F'8640000'           MORE THAN HSECS A DAY ?
         BNH   STC040B                 NO ...
         S     0,=F'8640000'           GET NEXT REQUEST TIME
         CLC   $TCEDAT2,$TCQDATE       END DATE = CURRENT DATE ?
         BE    STC099                  REMOVE & DELETE $TCQE
*
STC040B  DS    0H
         CL    0,$TCETIM2              REQ. TIME > END TIME ?
         BNH   STC040E                 NO ...
         L     0,$TCECNT               GET CURRENT INTERVAL COUNT
         LTR   0,0                     INTERVAL COUNT EXCEEDED ?
         BZ    STC099                  YES ... REMOVE & DELETE $TCQE
         BM    STC040D                 NO ... UNDEFINED INTERVAL COUNT
         BCTR  0,0                     DECREASE INTERVAL COUNTER
         ST    0,$TCECNT               SET NEW INTERVAL COUNT
         L     0,$TCETIM1              REQ. TIME = START TIME
         B     STC040E
STC040D  DS    0H
         SR    0,0
         ICM   0,B'1100',$TCEMNTH      GET REQUESTED MONTH`S
         LTR   0,0                     MONTH(..) DEFINED ?
         BZ    STC040D1                NO ...
         SR    1,1
         IC    1,$TCQMON               GET CURRENT MONTH
         SLL   0,0(1)
         LTR   0,0                     REQUEST EXPIRED ?
         BNZ   STC040D3                NO ...
STC040D1 DS    0H
         SR    0,0
         ICM   0,B'1111',$TCEDAYM      GET REQUESTED DAYS
         LTR   0,0                     DAYS(...) DEFINED ?
         BZ    STC040D2                NO ...
         SR    1,1
         IC    1,$TCQDAY               GET CURRENT DAY
         SLL   0,0(1)
         LTR   0,0                     REQUEST EXPIRED ?
         BNZ   STC040D3                NO ...
STC040D2 DS    0H
         TM    $TCEDAY1,WEEKDAY+WEEKEND
         BNZ   STC040D3
         TM    $TCEDAY2,HOLIDAY+NHOLIDAY
         BNZ   STC040D3
         CLI   $TCEDAT2,X'FF'          UNDEFINED END DATE?
         BNE   STC040D3                NO ...
         B     STC099                  REMOVE & DELETE $TCQE
STC040D3 DS    0H
         L     0,$TCETIM1              REQ. TIME = START TIME
STC040E  DS    0H
         C     0,$TCETIM3              NEW REQ.TIME=CURRENT REQ.TIME ?
         BE    STC049                  YES ...  INTERVAL(24:00:00)
         ST    0,$TCETIM3
*
STC045   DS    0H                      REENQUEUE OF $TCQE REQUIRED ?
*
         LTR   6,6                     THIS $TCQE WAS LAST ON QUEUE ?
         BZ    STC046                  YES ...
         CLC   $TCETIM3,$TCETIM3-$TCQE(6) NEW INT TIME >= TIME OF NEXT?
         BNL   STC048                  YES ...  REENQUEUE $TCQE
*
STC046   DS    0H
         LTR   5,5                     THIS $TCQE WAS FIRST ON QUEUE ?
         BZ    STC049                  YES ...  $TCQE MOVE NOT REQUIRED
         CLC   $TCETIM3,$TCETIM3-$TCQE(5) NEW INT TIME > TIME OF PREV ?
         BNL   STC049                  YES ...  $TCQE MOVE NOT REQUIRED
*
STC048   DS    0H                      RE-ENQUEUE $TCQE ON REQ. QUEUE
         L     15,$ECTVDEQ
         CALL  (15),((7),(8)),VL
         L     15,$ECTVENQ
         CALL  (15),((7),(8)),VL
         B     STC100
*
STC049   DS    0H                      CURRENT IS NEXT $TCQE TOO
         LTR   6,6
         BZ    STC049A
         C     4,$TCETIM3-$TCQE(6)     EXCEPT IF, NEXT HAS SAME TIME ?
         BE    STC101                  NO ...
STC049A  DS    0H
         LR    6,7
         C     4,$TCETIM3              OLD TIM3 < NEW TIM3 ?
         BL    STC200                  YES ...
         SR    6,6                     REQ TIME ON NEXT DAY
         B     STC200
*
STC099   DS    0H
         L     6,$TCETRQF              GET A(NEXT $TCQE)
         L     4,$TCETIM3              GET REQUEST TIME
         L     15,$ECTVDEQ
         CALL  (15),((7),(8)),VL
         MVC   DEL$TCQE+49(8),$TCERQID
         L     0,$TCELNG               GET LENGTH OF BLOCK
         FREEMAIN R,LV=(0),A=(7)
         $WTO  3,MF=(E,DEL$TCQE)
         B     STC100
*
STC100   DS    0H
         LTR   6,6
         BZ    STC200
         C     4,$TCETIM3-$TCQE(6)     SAME TIME ?
         BNE   STC200                  NO ...
STC101   DS    0H
         LR    7,6                     RELOAD BASE FOR $TCQE
         BAL   14,TESTREQ              VERFIY $TCQE
         BE    STC010
         CLC   $TCETIM3,$TCETIM1       REQ.TIME = START TIME ?
         BE    STC101A                 YES ...
         MVC   $TCETIM3,$TCETIM1       RESET REQ.TIME
         L     6,$TCETRQF              GET NEXT $TCQE IN OLD POSITION
         L     5,$TCETRQB              GET PREV $TCQE IN OLD POSITION
         L     4,$TCETIM3              GET REQUEST TIME
         B     STC045                  AND REENQUEUE THE $TCQE
STC101A  DS    0H
         L     6,$TCETRQF              GET NEXT $TCQE
         B     STC100
*
STC200   DS    0H
         XC    $TCQCTR,$TCQCTR         CLEAR CURRENT TIMER REQUEST
         XC    $TCQECBT,$TCQECBT       CLEAR ECB
*
         $UNLOCK $TCQLOCK              RELEASE $TCQE QUEUE LOCK
         $WTO  4,'CMDTT:   STC $TCQE LOCK RELEASED'
*
         TM    $TCQECBM,POSTED         MIDNIGHT ?
         BO    SETMID                  YES ...
         LR    7,6                     RELOAD A(NEXT $TCQE)
         B     SETTIMER
*
*
*
SETQUEUE DS    0H
         $WTO  4,'CMDTT:   SETQUEUE POSTED'
         XC    $TCQECBQ,$TCQECBQ
*        TEST IF SETTIMER IS NECESSARY
         SR    7,7                     ENFORCE STIMERM RESET
         B     SETTIMER
*
*
*
SETTIMER DS    0H
*
         TM    $TCQFLG1,$TCQ1HLD       QUEUE IS HELD BY REQUEST ?
         BNO   STTLOCK                 NO ...
         $WTO  4,'CMDTT:   $TCQE QUEUE IS HELD',ROUTCDE=11
         B     WAIT
*
STTLOCK  $LOCK $TCQLOCK,STTLREQ        OBTAIN $TCQE QUEUE LOCK
         $WTO  4,'CMDTT:   STT $TCQE LOCK OBTAINED'
         LTR   7,7                     A($TCQE) = 0 ?
         BNZ   STTSET                  YES ...
         USING $TCQE,7                 POST DONE WITH NEXT $TCQE ON Q.
*
STTRESET DS    0H
         L     7,$TCQTRQ
         LTR   7,7                     ANY $TCQE ?
         BZ    STTRELSE                NO ...
*
         L     15,$ECTVDAT
         CALL  (15),((8)),VL
*
STTR010  DS    0H
         TM    $TCEFLG1,$TCE1BYP       BYPASS TIME CHECK ?
         BO    STTR020                 YES ...
         CLC   $TCETIM3,$TCQHSEC       REQUEST TIME > CURRENT TIME ?
         BL    STTR011                 NO ...
         TM    $TCEFLG1,$TCE1HLD       THIS $TCQE HELD BY REQUEST ?
         BNO   STTR020                 NO ...
STTR011  DS    0H
         L     7,$TCETRQF              GET NEXT $TCQE ON TR QUEUE
STTR012  DS    0H
         LTR   7,7
         BZ    STTRELSE
         B     STTR010
*
STTR020  DS    0H
         NI    $TCEFLG1,X'FF'-$TCE1BYP RESET BYPASS TIME CHECK
         L     6,$TCQCTR               GET A(CURRENT $TCQE)
         LTR   6,6                     IS THERE A CURRENT $TCQE ?
         BZ    STTSET                  NO ...
         CR    7,6                     NEW $TCQE = CURRENT $TCQE ?
         BNE   STTCAN                  NO ...
         TM    $TCEFLG1,$TCE1DEL       DELETE CURRENT $TCQE ?
         BNO   STTRELSE                NO ...
STTCAN   DS    0H
         $WTO  4,'CMDTT:   STIMERM CANCEL'
         LA    2,$TCETID-$TCQE(6)
         STIMERM CANCEL,ID=(2)         CANCEL CURRENT TIMER REQUEST
         XC    $TCETID-$TCQE(4,6),$TCETID-$TCQE(6)
*
         TM    $TCEFLG1,$TCE1DEL       DELETE CURRENT $TCQE ?
         BNO   STTSET                  NO ...
*
         XC    $TCQCTR,$TCQCTR         CLEAR CURRENT TIMER REQUEST
         L     7,$TCETRQF-$TCQE(6)     GET A(NEXT $TCQE)
         L     15,$ECTVDEQ
         CALL  (15),((6),(8)),VL
         MVC   DEL$TCQE+49(8),$TCERQID-$TCQE(6)
         L     0,$TCELNG-$TCQE(6)      GET LENGTH OF BLOCK
         FREEMAIN R,LV=(0),A=(6)
         $WTO  3,MF=(E,DEL$TCQE)
         B     STTR012                 GO, LOOK FOR NEXT REQUEST
*
STTSET   DS    0H
         BAL   14,TESTREQ              $TCQE QUALIFIED FOR PROCESSING ?
         BE    STTS020                 YES ...
         CLC   $TCETIM3,$TCETIM1       REQ.TIME = START TIME ?
         BE    STTS010                 YES ...
         MVC   $TCETIM3,$TCETIM1       RESET REQ.TIME
         LR    6,7                     RELOAD BASE OF $TCQE
         L     7,$TCETRQF-$TCQE(6)     GET A(NEXT $TCQE)
         L     15,$ECTVDEQ
         CALL  (15),((6),(8)),VL
         L     15,$ECTVENQ
         CALL  (15),((6),(8)),VL
STTS010  DS    0H
         L     7,$TCETRQF              GET NEXT $TCQE ON TR QUEUE
         LTR   7,7                     END OF REQUEST QUEUE ?
         BZ    STTRELSE                YES ...
         B     STTSET
*
STTS020  DS    0H
         MVC   WTOSET+29(8),$TCERQID
         ST    7,$TCQCTR               SET A(CURRENT $TCQE)
*
         L     15,$ECTVDAT
         CALL  (15),((8)),VL
*
*        TM    $TCQECBM,POSTED         MIDNIGHT ?
*        BO    SETCMDL                 BYPASS STIMERM
*
         L     3,$TCETIM3              GET TCMD HSECS AFTER MIDNIGHT
         S     3,$TCQHSEC              - CURRENT HSECS
         LTR   3,3                     BINTVL EXPIRED BEFORE STIMERM ?
         BNP   SETCMDL                 YES ... BYPASS STIMERM
*
         $WTO  2,MF=(E,WTOSET)
*
         ST    3,$TCEBINT              = BINTVL
         LA    0,$TCQECBT
         ST    0,TCQECB
         LA    2,$TCETID               TIMER ID
         LA    3,$TCEBINT              TIMER INTERVAL
         STIMERM SET,                                                  X
               ID=(2),                                                 X
               BINTVL=(3),                                             X
               EXIT=TIMEXIT,                                           X
               PARM=TCQECB             ADDR OF ECB TO BE POSTED BY EXIT
*
STTRELSE DS    0H
         $UNLOCK $TCQLOCK              RELEASE $TCQE QUEUE LOCK
         $WTO  4,'CMDTT:   STT $TCQE LOCK RELEASED'
         B     WAIT
         DROP  7
*
*
*
CLEANUP  DS    0H
         LA    15,0
         B     RETURN
RC20     DS    0H
         LA    15,20
RETURN   DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
*
*
*
TESTREQ  DS    0H
*
*        R7=A($TCQE)
*        R8=A($TCQH)
*        R10=BASE REG
*        R14=RETURN ADDR
*
*        DESTROYS REG 0,1
*
         USING $TCQE,7
*
         CLC   $TCEDAT1,$TCQDATE       START DATE > CURRENT DATE ?
         BH    TREQNO                  YES ...  SKIP THIS $TCQE
         ICM   0,B'1111',$TCEDAYM
         LTR   0,0                     MONTH MATCH REQU. ?
         BZ    TREQ011                 NO ...
         ICM   1,B'1111',$TCQDAYM
         NR    0,1                     DAY OF MONTH MATCH ?
         BZ    TREQNO                  NO ...
TREQ011  DS    0H
         ICM   0,B'0011',$TCEMNTH
         SLL   0,16
         LTR   0,0                     MONTH MATCH REQU. ?
         BZ    TREQ012                 NO ...
         ICM   1,B'0011',$TCQMNTH
         SLL   1,16
         NR    0,1                     MONTH MATCH ?
         BZ    TREQNO                  NO ...
TREQ012  DS    0H
         IC    0,$TCEDAY1
         SLL   0,24
         LTR   0,0                     DAY OF WEEK MATCH REQU. ?
         BZ    TREQ013                 NO ...
         IC    1,$TCQDAY1
         SLL   1,24
         NR    0,1                     DAY OF WEEK MATCH ?
         BZ    TREQNO                  NO ...
TREQ013  DS    0H
         IC    0,$TCEDAY2
         SLL   0,24
         LTR   0,0                     HOLIDAY MATCH REQU. ?
         BZ    TREQYES                 NO ...
         IC    1,$TCQDAY2
         SLL   1,24
         NR    0,1                     HOLIDAY MATCH ?
         BZ    TREQNO                  NO ...
TREQYES  DS    0H
         LA    0,0
         LTR   0,0                     SET COND=8
         BR    14
TREQNO   DS    0H
         LA    0,1
         LTR   0,0                     SET COND=4
         BR    14
         DROP  7
*
         DROP  11,10,9,8
*
         EJECT
TIMEXIT  DS    0H
         SAVE  (14,12),,CMDTT-TIMEXIT-&SYSDATE-CHRISTIAN-KULOVITS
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
*
         EJECT
LSA      DC    18A(0)
TIMEID   DC    F'0'
MINUTE   DC    Z'00010000'             TIME INTERVAL HHMMSSTH
*
MVC      MVC   0(0,14),0(15)
*
P        DS    PL2
*
ECBS     DS    4F
*
TCQECB   DC    F'0'
*
MIDECB   DC    F'0'
MIDNID   DC    F'0'
MIDNIGHT DC    Z'24000000'
*
TIMERID  DC    F'0'
HSECS    DC    F'100'
*
STTLREQ  DS    2F                      LOCK ELEMENT
STCLREQ  DS    2F                      LOCK ELEMENT
APFLOCK  DS    2F                      LOCK ELEMENT
*
POSTED   EQU   X'40'
WAITING  EQU   X'80'
*
*
DEL$TCQE WTO   'CMD074  $TCQE REMOVED FROM REQUEST QUEUE, ID=........',X
               ROUTCDE=11,MF=L
WTOSET   WTO   'CMD074   STIMERM SET, ID=........',ROUTCDE=11,MF=L
*
*
MODIFY   DS    0H
MODFLG1  DC    X'00'                   FLAGS
MODLEN   DC    AL1(130)                LENGTH OF BUFFER UP TO BUT NOT
*                                      INCLUDING THE TOKEN FIELD,
MODFLG2  DC    X'0000'
MOD2TOK  EQU   X'0800'                 TOKEN IS PRESENT
MOD2NTK  EQU   X'0000'                 TOKEN IS NOT PRESENT
*
MODCBUF  DC    CL126' '
MODTOKEN DC    CL4' '                  TOKEN IDENTIFIES THE ISSUER
*
         LTORG
         EJECT
*
*
*
CMDTTDEQ CSECT
         SAVE  (14,12),,CMDTT-CMDTTDEQ-$TCQE-FROM-TIMER-REQUEST-QUEUE
         LR    10,15
         USING CMDTTDEQ,10
         LM    7,8,0(1)
         USING $TCQE,7
         USING $TCQH,8
         MVC   WTODEQ+46(8),=C'........'
         MVC   WTODEQ+55(8),$TCERQID
         MVC   WTODEQ+64(8),=C'........'
*
         L     1,$TCETRQB              GET PREV FROM OLD
         L     2,$TCETRQF              GET NEXT FROM OLD
         LTR   1,1                     WAS OLD FIRST IN TR QUEUE ?
         BZ    DEQ010                  YES ...
         MVC   WTODEQ+46(8),$TCERQID-$TCQE(1)
         ST    2,$TCETRQF-$TCQE(1)     SET NEXT IN PREV FROM OLD
         B     DEQ020
DEQ010   DS    0H
         ST    2,$TCQTRQ               SET NEW FIRST $TCQE IN TR QUEUE
DEQ020   DS    0H
         LTR   2,2                     WAS OLD $TCQE LAST IN TR QUEUE ?
         BZ    DEQ030                  YES ...
         MVC   WTODEQ+64(8),$TCERQID-$TCQE(2)
         ST    1,$TCETRQB-$TCQE(2)     SET NEXT IN PREV FROM OLD
DEQ030   DS    0H
         XC    $TCETRQF,$TCETRQF
         XC    $TCETRQB,$TCETRQB
         $WTO  3,MF=(E,WTODEQ)
         RETURN (14,12),T,RC=0
         LTORG
         DROP  7,8,10
WTODEQ   WTO   'CMD074   DEQUEUE $TCQE FROM TIMER QUEUE:  ........ ....X
               .... ........',ROUTCDE=11,MF=L
*
*
*
         SPACE 5
CMDTTENQ CSECT
         SAVE  (14,12),,CMDTT-ENQUEUE-$TCQE-ON-TIMER-REQUEST-QUEUE
         LR    10,15
         USING CMDTTENQ,10
         LM    7,8,0(1)
         USING $TCQE,7
         USING $TCQH,8
*
         MVC   WTOENQ+44(8),=C'........'
         MVC   WTOENQ+53(8),$TCERQID
         MVC   WTOENQ+62(8),=C'........'
*
         L     2,$TCQTRQ
         LTR   2,2                     TR QUEUE IS EMPTY ?
         BNZ   ENQ010                  NO ...
         XC    $TCETRQF,$TCETRQF
         XC    $TCETRQB,$TCETRQB
         ST    7,$TCQTRQ
         B     ENQ020
ENQ010   DS    0H
         CLC   $TCETIM3,$TCETIM3-$TCQE(2)   NEW $TCQE IS FIRST ?
         BNL   ENQ012                  NO ...
         ST    2,$TCETRQF
         MVC   WTOENQ+62(8),$TCERQID-$TCQE(2)
         XC    $TCETRQB,$TCETRQB
         ST    7,$TCETRQB-$TCQE(2)
         ST    7,$TCQTRQ               SET NEW $TCQE AS FIRST IN QUEUE
         B     ENQ020
ENQ012   DS    0H
         LR    1,2                     SAVE PREV $TCQE ON TR QUEUE
         L     2,$TCETRQF-$TCQE(2)     GET NEXT $TCQE ON TR QUEUE
         LTR   2,2                     LAST ON QUEUE ?
         BZ    ENQ015                  YES ...
         CLC   $TCETIM3,$TCETIM3-$TCQE(2) NEW INT TIME > TIME OF NEXT ?
         BNL   ENQ012                  YES ...
         ST    7,$TCETRQB-$TCQE(2)     POINT FROM NEXT TO NEW $TCQE
         MVC   WTOENQ+62(8),$TCERQID-$TCQE(2)
ENQ015   DS    0H
         ST    7,$TCETRQF-$TCQE(1)     POINT FROM PREV TO NEW $TCQE
         ST    1,$TCETRQB              POINT FROM NEW TO PREV $TCQE
         ST    2,$TCETRQF              POINT FROM NEW TO NEXT $TCQE
         MVC   WTOENQ+44(8),$TCERQID-$TCQE(1)
ENQ020   DS    0H
         $WTO  3,MF=(E,WTOENQ)
         RETURN (14,12),T,RC=0
         LTORG
         DROP  7,8,10
WTOENQ   WTO   'CMD074   ENQUEUE $TCQE ON TIMER QUEUE:  ........ ......X
               .. ........',ROUTCDE=11,MF=L
*
*
*
         SPACE 5
CMDSDAT  CSECT
         SAVE  (14,10),,CMDTT-CMDSDAT-&SYSDATE-CHRISTIAN-KULOVITS
         LR    10,15
         USING CMDSDAT,10
         L     9,0(1)                  R9=A($TCQH)
         USING $TCQH,9
         USING STDHSA,13
*
*        ATTENTION !!!    DO NOT USE R11 OR R12
*
*
         SPACE 5
*
*   THIS PROCEDURE CONVERTS TOD CLOCK VALUES TO PACKED DATE AND TIME.
*   THE FIRST STEP FACTORS COMPLETE DAYS ELAPSED SINCE THE EPOCHE OUT
*   OF THE HIGH ORDER 39 BITS OF THE TOD CLOCK VALUE, AND THEN CONVERTS
*   TO YEAR AND DAY OF THE YEAR. THE SECOND STEP TAKES THE REMAINDER OF
*   THE FIRST STEP, CONCATENATES IT WITH THE LOW ORDER 13 BITS OF THE
*   TOD CLOCK, AND CONVERTS TO HOUR, MINUTES AND SECONDS ELAPSED SINCE
*   THE LAST MIDNIGHT.
*
         STCK  $TCQCLCK                STORE TOD CLOCK
         LM    4,5,$TCQCLCK
         L     1,16                    A(CVT)
         A     4,CVTTZ-CVT(1)          GET LOCAL TIME
*
*   THE NEXT 2 INSTRUCTIONS EFFECTIVLY SHIFT BIT 51 OF THE TOD CLOCK
*   VALUE TO BIT 63 OF THE DIVIDEND, AND THEN DIVIDE THE RESULTANT
*   MICROSECOND VALUE BY 86 400 000 000, THE NUMBER OF MICROSECONDS
*   IN ONE DAY. THIS DIVISION PROVIDES DAYS ELAPSED SINCE THE EPOCH IN
*   R15, AND THE NUMBER OF 8192 (2**13) MICROSECOND UNITS ELAPSED SINCE
*   THE LAST MIDNIGHT IN R14.
*
         SRDL  4,25                    SHIFT 12 RIGHT AND DIVIDE BY
*                                      12**13
         D     4,DAYSFACT              DIVIDE BY (5**8)*(3**3)
         AL    5,=F'1'
         LR    6,4                     SAVE NUMBER OF 2**13 MICROSECS.
*                                      UNITS SINCE THE LAST MIDNIGHT.
         LR    1,5
         SLR   0,0
         D     0,DAYSWEEK
         STC   0,$TCQDAYW              DAY OF THE WEEK
*
         SLL   5,2                     MULTIPLY DAYS ELAPSED BY 4
         SLR   4,4
         D     4,DAYS4YRS              DIVIDE BY NUMBER OF DAYS OF A
*                                      4 YEARS PERIOD.
*                                         R15 = YEAR OF THE CENTURY
         SRL   4,2                     DIVIDE THE REMAINDER BY 4 GIVING
*                                      THE DAYS ELAPSED SINCE THE BEGIN
*                                      OF THE YEAR (EXCEPT 1900)
         LTR   5,5
         BZ    STD1900
*
         AL    4,=F'1'                 ADD ONE DAY TO MAKE IT 1-ORIGIN
*                                      ALIGNMENT WITH DAYS.
STD1900  DS    0H
         LA    2,19
         CLC   $TCQCLCK(5),=X'B361183F48' 21 CENTURY ?
         BL    STD19XX                 NO ...
         LA    2,20
STD19XX  DS    0H
         STC   2,$TCQCENT
         STC   5,$TCQYEAR
*
*   CONVERT DAY OF THE YEAR TO MONTH OF THE YEAR AND DAY OF THE MONTH.
*
         LA    3,DAYMONTH              GET MONTH TABLE
         MH    2,=H'100'               ADJUST CENTURY
         ALR   2,5                     GET YEAR (BIN)
         LR    1,2
         SLR   0,0
         D     0,=F'4'                 MOD(JAHR,4)=0 ?
         LTR   0,0
         BNZ   STDNLEAP
         LR    1,2
         SLR   0,0
         D     0,=F'100'               MOD(JAHR,100)=0 ?
         LTR   0,0
         BNZ   STDLEAP
         LR    1,2
         SLR   0,0
         D     0,=F'400'               MOD(JAHR,400)=0 ?
         LTR   0,0
         BNZ   STDNLEAP
STDLEAP  OI    $TCQFLGT,$TCQLEAP       SET FLAG
         LA    3,DAYMONTL              GET MONTH TABLE FOR LEAP YEAR
STDNLEAP LR    2,3                     SAVE TABLE IN USE
         LR    1,4                     GET DAY (BIN)
         SR    0,0
STDNMON  IC    0,0(3)                  GET DAYS OF MONTH
         LA    3,1(3)                  INCREMENT INDEX POINTER
         SR    1,0                     DAY OF YEAR - DAY OF MONTH
         BP    STDNMON                 STILL POSITIVE, DO AGAIN
         AR    1,0                     ELSE, ADD IT BACK
         STC   1,$TCQDAY
         SR    3,2                     FIND VALUE OF CURRENT INDEX
         STC   3,$TCQMON
*
         MH    5,=H'1000'              THEN SHIFT YEARS FOR CORRECT
         ALR   5,4                     ADD DAYS TO YEAR
*
         CVD   5,STDDW                 CONVERT TO PACKED DECIMAL
         OI    STDDW+7,X'0F'
         MVC   $TCQDATE,STDDW+4
*
*   CONCATENATE THE LOW ORDER 13 BITS OF THE TOD CLOCK VALUE TO THE
*   REMAINDER FROM THE PREVIOUS DIVISION AND SHIFT THE CONCATENATED
*   VALUE SO THAT TOD CLOCK BIT 51 (1 MICROSECOND) IS IN THE UNITS
*   POSITION OF THE DIVIDEND, BIT 63. THEN DIVIDE BY 1 MILLION TO
*   GIVE THE NUMBER OF SECONDS ELAPSED SINCE THE LAST MIDNIGHT IN R1.
*
         L     1,$TCQCLCK+4            GET LOWORDER BITS FROM TOD CLOCK
         SLL   1,7                     THROW AWAY BITS 33-39 THAT WERE
*                                      USED IN THE INITIAL CALCULATION
         LR    0,6
         SRDL  0,19                    TOD BIT 51 TO DIV. BIT 31
*
         LR    14,0
         LR    15,1
         D     14,HSECMICS             MICS / 10000 = HSEC AFTER MID
         ST    15,$TCQHSEC             SAVE HSECS AFTER MID
*
         D     0,MICSSEC
*
         LR    3,0                     GET MICS SINCE LAST SECOND
         SLR   2,2
         D     2,MILLSEC
*        STC   3,$TCQTH                HSECS IN BINARY
*
*   DIVIDE SECONDS ELAPSED SINCE THE LAST MIDNIGHT BY 60 GIVING
*   SECONDS ELAPSED SINCE THE LAST MINUTE IN R0, AND MINUTES ELAPSED
*   SINCE THE LAST MIDNIGHT IN R1.
*
         SLR   0,0
         D     0,SECSMIN
*
*   DIVIDE MINUTES ELAPSED SINCE THE LAST MIDNIGHT BY 60 GIVING
*   MINUTES ELAPSED SINCE THE LAST HOUR IN R0, AND HOURS ELAPSED
*   SINCE THE LAST MIDNIGHT IN R1.
*
         LR    2,0                     SAVE SECONDS ELAPSED SINCE MIN.
         SLR   0,0
         D     0,MINSHOUR
*
*        STC   1,$TCQHH                HOURS IN BINARY
*        STC   0,$TCQMM                MINUTES IN BINARY
*        STC   2,$TCQSS                SECONDS IN BINARY
*
*   SHIFT HOURS AND MINUTES FOR CORRECT ALIGNMENT AND ADD TO SECONDS.
*   CONVERT TO PACKED.
*
         MH    0,=H'100'               ADJUST MINUTES
         ALR   0,2                     AND ADD TO SECONDS
         MH    1,=H'10000'             ADJUST HOURS
         ALR   0,1                     AND ADD TO MINUTES AND SECONDS
         MH    0,=H'10'                CLEAR TENTH OF SECONDS
*
         CVD   0,STDDW
         OI    STDDW+7,X'0F'
         MVC   $TCQTIME,STDDW+4        X'HHMMSS0F'
*
*        UNPK  $TCQTOD(7),STDDW+4(4)   C'HHMMSS0.'
*        CVD   3,STDDW
*        OI    STDDW+7,X'0F'
*        UNPK  $TCQTOD+6(2),STDDW+6(2) C'......TH'
*
         SPACE 5
*
*   THIS PROCEDURE COMPUTES THE DAY OF THE YEAR FOR THE CHRISTIAN
*   EASTER SUNDAY USING THE ALGORITHM OF THE GERMAN HARTMANN (1865 -
*   1936).
*
*     10 INPUT "Bitte Jahr eingeben: ",J
*     20 A=J MOD 19
*     30 Q=J/4
*     40 M=204: D=13
*     50 C=(M-11*A) MOD 30
*     60 IF C=28 THEN C=27
*     70 IF C=29 THEN C=28
*     80 E=(J+Q+C-D) MOD 7
*     90 T=28+C-E
*     100 IF T > 31 THEN T=T-31: M$=" April": ELSE M$=" M„rz"
*     110 PRINT "Im Jahr";J;"f„llt Ostern auf den";T;".";M$
*
J        EQU   2
A        EQU   3
Q        EQU   4
C        EQU   5
E        EQU   6
T        EQU   7
*
         SR    J,J
         IC    J,$TCQCENT
         MH    J,=H'100'
         SR    0,0
         IC    0,$TCQYEAR
         AR    J,0                     YEAR (BINARY)  E.G.  1988
*
         SR    0,0                     A=J MOD 19
         LR    1,J
         D     0,=F'19'
         LR    A,0
*
         SR    0,0                     Q=J/4
         LR    1,J
         D     0,=F'4'
         LR    Q,1
*
         LR    0,A                     C=(M-11*A) MOD 30
         MH    0,=H'11'
         LA    1,204                   M=204 FOR 1900 - 2099
         SR    1,0
         SR    0,0
         D     0,=F'30'
         LR    C,0
*
         LA    0,28
         CR    C,0                     IF C=28 THEN C=27
         BL    STD2829
         LA    0,29
         CR    C,0                     IF C=29 THEN C=28
         BH    STD2829
         BCTR  C,0
STD2829  DS    0H
*
         LR    1,J                     E=(J+Q+C-D) MOD 7
         AR    1,Q
         AR    1,C
         LA    0,13                    D=13 FOR 1900 - 2099
         SR    1,0
         SR    0,0
         D     0,=F'7'
         LR    E,0
*
         LA    T,28                    T=28+C-E
         AR    T,C
         SR    T,E
*
         LA    T,31+28(T)              31(JAN)+28(FEB)
         TM    $TCQFLGT,$TCQLEAP       THIS YEAR IS A LEAP YEAR ?
         BNO   *+4                     NO ...
         LA    T,1(T)                  31(JAN)+29(FEB)
*
         CVD   T,STDDW
         OI    STDDW+7,X'0F'
         MVC   $TCQESON,STDDW+4        X'0000DDDF'
         MVC   $TCQESON(2),$TCQDATE    X'0CYYDDDF'
*
*
         RETURN (14,10),T,RC=0
         DROP  9,10,13
*
DAYS4YRS DC    F'1461'
DAYSFACT DC    F'10546875'
MICSSEC  DC    F'1000000'
MILLSEC  DC    F'10000'
HSECMICS EQU   MILLSEC
SECSMIN  DC    F'60'
MINSHOUR DC    F'60'
DAYSWEEK DC    F'7'
DAYMONTH DC    AL1(31,28,31,30,31,30,31,31,30,31,30,31)
DAYMONTL DC    AL1(31,29,31,30,31,30,31,31,30,31,30,31)
*
         LTORG
*
STDHSA   DSECT
         DS    A
         DS    A                       A(HSA)
         DS    A                       A(LSA)
STDR14   DS    A
STDR15   DS    A
STDR0    DS    A
STDR1    DS    A
STDR2    DS    A
STDR3    DS    A
STDR4    DS    A
STDR5    DS    A
STDR6    DS    A
STDR7    DS    A
STDR8    DS    A
STDR9    DS    A
STDR10   DS    A
STDDW    DS    0D
STDR11   DS    A
STDR12   DS    A
*
*
*
*
*
         CVT   DSECT=YES
         IEECUCM DSECT=YES
         IHAORE
         IHAWQE
         IKJCPPL
         IKJECT
         $ECT
         $DA
         $TCQ
         $IXPL
         $SNTAB
         $SVTAB
         $ZVARS DSECT=YES
*
         END   CMDTT
