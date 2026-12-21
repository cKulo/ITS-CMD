CTLTCMD  TITLE 'CTLTCMD    TIMED COMMAND PROCESSOR'
CTLTCMD  CSECT
         SAVE  (14,12),,CTLTCMD-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT ON,GEN
         LR    10,15
         LA    15,2048
         SLL   15,1
         LA    11,0(15,10)
         LA    12,0(15,11)
         USING CTLTCMD,10,11,12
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
         L     7,$ECT$TCQ
         USING $TCQH,7
         ST    7,A$TCQH                SET POINTER TO $TCQH
         DROP  4
*
         LTR   7,7                     $TCQH IS AVAILABLE ?
         BNZ   VERTCB                  YES ...
         MVC   MSGID,=C'908I'
         BAL   14,PUTMSG
         B     RC20
*
VERTCB   DS    0H
         TM    $ECTFLG2,$ECT2TTA       CMDTT HAS ABENDED ?
         BNO   INI$TCQE                NO ...
         MVC   MSGID,=C'900A'
         BAL   14,PUTMSG
         B     RC20
*
INI$TCQE DS    0H
         LA    1,FIX$TCQE              GET A(PROTOTYPE FOR $TCQE)
         LA    0,$TCEL                 GET LENGTH
         LR    2,1
         LR    3,0
         SR    14,14
         SR    15,15
         MVCL  2,14
         USING $TCQE,1
         MVC   $TCEID,=C'$TCE'         INIT EYE CATCHER
         MVI   $TCESBP,$TCESUBP        SET SUBPOOL ID
         STCM  0,B'0111',$TCELEN       SET LENGTH
         SR    0,0
         BCTR  0,0
         ST    0,$TCEDAT1              STARTDATE= -1 HSECS
         ST    0,$TCEDAT2              STARTDATE= -1 HSECS
         ST    0,$TCETIM1              STARTTIME= -1 HSECS
         ST    0,$TCETIM2              ENDTIME= -1 HSECS
*
         DROP  1
*
         LA    15,255
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*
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
         CLC   OPTION,=H'1'            OPTION=LIST
         BE    LST$TCQE
*
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
*
         CLC   OPTION,=H'2'            OPTION=SET
         BE    SET$TCQE
*
         CLC   OPTION,=H'3'            OPTION=DELETE
         BE    DEL$TCQE
*
         CLC   OPTION,=H'4'            OPTION=ALTER
         BE    ALT$TCQE
*
         CLC   OPTION,=H'5'            OPTION=HALT
         BE    HLD$TCQE
*
         CLC   OPTION,=H'6'            OPTION=RESUME
         BE    RES$TCQE
*
         CLC   OPTION,=H'7'            OPTION=TRACE
         BE    TRC$TCQE
*
         B     RC20
*
TRC$TCQE DS    0H
         LA    3,LEVELID
         USING PDE,3
         L     1,PDEADDR
         NI    $TCQFLG1,$TCQ1TL0
         CLI   0(1),C'0'
         BE    TRC020
TRC011   DS    0H
         CLI   0(1),C'1'
         BNE   TRC012
         OI    $TCQFLG1,$TCQ1TL1
         B     TRC020
TRC012   DS    0H
         CLI   0(1),C'2'
         BNE   TRC013
         OI    $TCQFLG1,$TCQ1TL2
         B     TRC020
TRC013   DS    0H
         CLI   0(1),C'3'
         BNE   TRC014
         OI    $TCQFLG1,$TCQ1TL3
         B     TRC020
TRC014   DS    0H
         OI    $TCQFLG1,$TCQ1TL4
TRC020   DS    0H
         MVC   MSGID,=C'012I'
         BAL   14,PUTMSG
         B     RC00
*
ALT$TCQE DS    0H
         CLC   ID,=H'1'                ID KEYWORD DEFINED ?
         BE    ALT010                  YES ...
         CLC   ID,=H'2'                CURRENT KEYWORD DEFINED ?
         BE    ALT020                  YES ...
         CLC   ID,=H'3'                ALL KEYWORD DEFINED ?
         BE    ALT030                  YES ...
ALT010   DS    0H
ALT020   DS    0H
ALT030   DS    0H
         B     RC00
*
*
*
         EJECT
RES$TCQE DS    0H
         OI    MYFLAG,RES
         LA    0,=C'RESUMED'
         ST    0,MSGIN2
         MVI   MSGIN2,7
         B     HLDRES00
*
HLD$TCQE DS    0H
         LA    0,=C'HELD'
         ST    0,MSGIN2
         MVI   MSGIN2,4
HLDRES00 DS    0H
         CLC   ID,=H'1'                ID KEYWORD DEFINED ?
         BE    HLDRES10                YES ...
         CLC   ID,=H'2'                CURRENT KEYWORD DEFINED ?
         BE    HLDRES20                YES ...
         CLC   ID,=H'3'                ALL KEYWORD DEFINED ?
         BE    HLDRES30                YES ...
*
* MSG  CMD...  COMMAND INCOMPLETE;  ENTER ID(...), CURRENT, OR ALL
*
         MVC   MSGID,=C'906I'
         BAL   14,PUTMSG
         B     RC12
*
HLDRES10 DS    0H
         LA    4,IDID                  A(PDE)
         USING PDE,4
         L     0,PDEADDR
         ICM   0,B'1000',PDELEN+1
         ST    0,MSGIN1                SET RQID FOR MSG
*
         $LOCK $TCQLOCK,SETLOCK
         L     1,PDEADDR               A(REQUEST ID)
         LH    2,PDELEN                LENGTH OF ID
         DROP  4
         BAL   14,SRCHTCE              SEARCH FOR $TCQE
         LTR   6,15                    $TCQE FOUND ?
         BZ    HLDRES12                NO ...
         USING $TCQE,6
         TM    MYFLAG,RES
         BO    RES010
HLD010   DS    0H
         OI    $TCEFLG1,$TCE1HLD
         B     HLDRES11
RES010   DS    0H
         NI    $TCEFLG1,FF-$TCE1HLD
HLDRES11 DS    0H
*
* MSG  CMD...  $TCQE ID=........ HELD/RESUMED
*
         MVC   MSGID,=C'903I'
         BAL   14,PUTMSG
         $UNLOCK $TCQLOCK
         B     RC00
*
HLDRES12 DS    0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  $TCQE ID=........ NOT FOUND
*
         MVC   MSGID,=C'902I'
         BAL   14,PUTMSG
         B     RC12
*
HLDRES20 DS    0H
         $LOCK $TCQLOCK,SETLOCK
         L     6,$TCQCTR
         LTR   6,6                     CURRENT $TCQE AVAILABLE ?
         BZ    HLDRES22                NO ...
         TM    MYFLAG,RES
         BO    RES020
HLD020   DS    0H
         OI    $TCEFLG1,$TCE1HLD
         B     HLDRES21
RES020   DS    0H
         NI    $TCEFLG1,FF-$TCE1HLD
HLDRES21 DS    0H
*
* MSG  CMD...  $TCQE ID=........ HELD/RESUMED
*
         MVC   MSGID,=C'903I'
         LA    0,$TCERQID
         ICM   0,B'1000',$TCERQIL
         ST    0,MSGIN1
         BAL   14,PUTMSG
         $UNLOCK $TCQLOCK
         B     RC00
HLDRES22 DS    0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  NO CURRENT $TCQE
*
         MVC   MSGID,=C'901C'
         BAL   14,PUTMSG
         B     RC12
*
HLDRES30 DS    0H
         $LOCK $TCQLOCK,SETLOCK
         L     6,$TCQTRQ
         LTR   6,6                     ANY $TCQE AVAILABLE ?
         BZ    HLDRES30E               NO ...
HLDRES31 DS    0H
         L     5,$TCETRQF              GET FORWARD POINTER
         TM    MYFLAG,RES
         BO    RES030
HLD030   DS    0H
         OI    $TCEFLG1,$TCE1HLD
         B     HLDRES32
RES030   DS    0H
         NI    $TCEFLG1,FF-$TCE1HLD
HLDRES32 DS    0H
*
* MSG  CMD...  $TCQE ID=........ HELD/RESUMED
*
         MVC   MSGID,=C'903I'
         LA    0,$TCERQID
         ICM   0,B'1000',$TCERQIL
         ST    0,MSGIN1
         BAL   14,PUTMSG
         LTR   6,5                     LAST REQUEST IN QUEUE ?
         BNZ   HLDRES31                NO ...
         $UNLOCK $TCQLOCK
         B     RC00
HLDRES30E DS   0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  NO $TCQE FOUND ON QUEUE
*
         MVC   MSGID,=C'901N'
         BAL   14,PUTMSG
         B     RC12
*
*
*
         EJECT
SET$TCQE DS    0H
*
         LA    6,FIX$TCQE              A(MODEL $TCQE)
         USING $TCQE,6
         MVI   $TCERQID,C' '
         MVC   $TCERQID+1(L'$TCERQID-1),$TCERQID
*
         CLC   ID,=H'1'                ID KEYWORD DEFINED ?
         BE    SETID010                YES ...
         CLC   ID,=H'2'                CURRENT KEYWORD DEFINED ?
         BE    SETID020                YES ...
         CLC   ID,=H'3'                ALL KEYWORD DEFINED ?
         BE    SETID020                YES ...
*
SETID005 DS    0H
         L     1,$TCQRQID
         LA    1,1(,1)
         ST    1,$TCQRQID
         CVD   1,DW
         MVC   RQID-1(9),=X'202020202020202020'
         LA    1,RQID+L'RQID-1
         EDMK  RQID-1(9),DW+3
         LR    15,1                    A(ID)
         LA    14,$TCERQID
         LA    1,RQID+L'RQID
         SR    1,15                    GET LENGTH OF ID
         STC   1,$TCERQIL              SET LENGTH
         BCTR  1,0
         EX    1,MVC
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
         LA    1,$TCERQID
         IC    2,$TCERQIL
         BAL   14,SRCHTCE              SEARCH FOR $TCQE
         LR    3,15
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         LTR   3,3                     $TCQE ALREADY EXISTS ?
         BNZ   SETID005                YES ...
         B     SETGM
SETID010 DS    0H
         LA    4,IDID                  A(PDE)
         USING PDE,4
         L     15,PDEADDR              A(REQUEST ID)
         LH    1,PDELEN                LENGTH OF ID
         LA    14,$TCERQID
         STC   1,$TCERQIL              SET LENGTH
         BCTR  1,0
         EX    1,MVC                   MOVE REQUEST ID
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
         L     1,PDEADDR               A(REQUEST ID)
         LH    2,PDELEN                LENGTH OF ID
         DROP  4
         BAL   14,SRCHTCE              SEARCH FOR $TCQE
         LR    6,15
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         LTR   6,6                     $TCQE ALREADY EXISTS ?
         BZ    SETGM                   NO ...
*
* MSG  CMD...  DUPLICATE REQUEST ID; $TCQE ID=........
*
         LA    4,IDID                  A(PDE)
         USING PDE,4
         L     0,PDEADDR
         ICM   0,B'1000',PDELEN+1
         ST    0,MSGIN1
         DROP  4
         MVC   MSGID,=C'904I'
         BAL   14,PUTMSG
         B     RC12
*
SETID020 DS    0H
*
* MSG  CMD...  KEYWORD CURRENT/ALL INVALID WITH SET
*
         MVC   MSGID,=C'905I'
         BAL   14,PUTMSG
         B     RC12
         DROP  6
*
SETGM    DS    0H
         LA    0,$TCEL                 GET LENGTH OF $TCQE
         ICM   0,B'1000',=AL1($TCESUBP) SUBPOOL ID
         GETMAIN R,LV=(0)
         LR    2,1
         LR    3,0
         LA    14,FIX$TCQE
         LR    15,3
         MVCL  2,14                    COPY MODEL $TCQE
         LR    6,1
         USING $TCQE,6
*
         MVC   $TCEID,=C'$TCE'         INIT EYE CATCHER
         MVI   $TCESBP,$TCESUBP        SET SUBPOOL ID
         STCM  0,B'0111',$TCELEN       SET LENGTH
*
         L     15,$ECTVDAT
         CALL  (15),((7)),VL           R7=A($TCQH)
*
         MVC   $TCEDATE,$TCQDATE
         MVC   $TCETIME,$TCQHSEC
*
         XC    $TCETID,$TCETID
*
SETDAT1  DS    0H
         L     0,$TCEDAT1
         LTR   0,0
         BNM   SETTIM1
         MVC   $TCEDAT1,$TCEDATE
*
SETTIM1  DS    0H
         L     0,$TCETIM1
         LTR   0,0                     STARTTIME= -1 ?
         BNM   SETTIM3                 NO ...
         MVC   $TCETIM1,$TCETIME       SET STARTTIME
SETTIM3  DS    0H
         MVC   $TCETIM3,$TCETIM1
*
SETCNT   DS    0H
         L     0,$TCEINTC              GET INTERVAL COUNT
         LTR   0,0                     IS ZERO ?
         BNZ   SETCNT1                 NO ...
**       L     1,$TCEINTV
***      LTR   1,1                     INTERVAL DEFINED ?
**       BZ    SETCNT1                 NO ...
         BCTR  0,0                     SET COUNT = -1
SETCNT1  ST    0,$TCECNT
*
TMON     CLC   WMON,=H'1'
         BNE   TTUE
         OI    $TCEDAY1,MONDAY
TTUE     CLC   WTUE,=H'1'
         BNE   TWED
         OI    $TCEDAY1,TUEDAY
TWED     CLC   WWED,=H'1'
         BNE   TTHU
         OI    $TCEDAY1,WEDDAY
TTHU     CLC   WTHU,=H'1'
         BNE   TFRI
         OI    $TCEDAY1,THUDAY
TFRI     CLC   WFRI,=H'1'
         BNE   TSAT
         OI    $TCEDAY1,FRIDAY
TSAT     CLC   WSAT,=H'1'
         BNE   TSUN
         OI    $TCEDAY1,SATDAY
TSUN     CLC   WSUN,=H'1'
         BNE   TDAY
         OI    $TCEDAY1,SUNDAY
*
TDAY     CLC   WDAY,=H'1'
         BNE   TEND
         OI    $TCEDAY1,WEEKDAY
TEND     CLC   WEND,=H'1'
         BNE   THOLI
         OI    $TCEDAY1,WEEKEND
*
THOLI    CLC   HOLI,=H'1'
         BNE   THOLIN
         OI    $TCEDAY2,HOLIDAY
THOLIN   CLC   HOLIN,=H'1'
         BNE   SETMON
         OI    $TCEDAY2,NHOLIDAY
*
SETMON   DS    0H
         CLC   $TCEDAYM,=X'00000000'   DAYS(...) DEFINED ??
         BE    SETCMD                  NO ...
         CLC   $TCEMNTH,=X'0000'       MONTH(...) DEFINED ?
         BNE   SETCMD                  YES ...
         MVC   $TCEMNTH,=X'FFF0'       SET MONTH(JAN:DEC)
*
SETCMD   DS    0H
         MVI   $TCECMD,C' '
         MVC   $TCECMD+1(L'$TCECMD-1),$TCECMD
         CLC   CMD,=H'1'
         BNE   SETDSC
         LA    14,$TCECMD
         L     15,CMDID                A(COMMAND)
         LH    1,CMDID+4               LENGTH OF COMMAND
         STH   1,$TCECMDL              SET LENGTH
         BCTR  1,0
         EX    1,MVC                   MOVE REQUEST ID
*
SETDSC   DS    0H
         MVI   $TCEDSC,C' '
         MVC   $TCEDSC+1(L'$TCEDSC-1),$TCEDSC
         CLC   DESC,=H'1'
         BNE   SETQUEUE
         LA    14,$TCEDSC
         L     15,DESCID               A(COMMAND)
         LH    1,DESCID+4              LENGTH OF DESCRIPTION
         STH   1,$TCEDSCL              SET LENGTH
         BCTR  1,0
         EX    1,MVC                   MOVE DESCRIPTION
*
SETQUEUE DS    0H
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
*
         BAL   14,TESTREQ              $TCQE QUAL. FOR CURRENT DAY ?
         BNE   STQ020                  NO ...
*
*...     CLC   $TCEDAT1,$TCEDATE       STARTDATE > CURRENT DATE ?
*...     BH    STQ020                  YES ...
         CLC   $TCEDAT2,$TCEDATE       ENDDATE < CURRENT DATE ?
         BL    STQ020A                 YES ...
         CLC   $TCETIM1,$TCETIME       STARTTIME > CURRENT TIME ?
         BH    STQ020                  YES ...
         BE    STQ015                  BRANCH IF STARTTIME=CURRENT TIME
         CLC   $TCETIM2,$TCETIME       ENDTIME < CURRENT TIME ?
         BL    STQ016                  YES ...
         L     0,$TCEINTV              GET INTERVAL IN HSECS
         LTR   0,0                     IS ZERO ?
         BZ    STQ020                  YES ...
         L     1,$TCECNT               GET INTERVAL COUNT
         LTR   1,1                     IS ZERO ?
         BZ    STQ020                  YES ...
*
STQ010   DS    0H                      REQ=ST+((C-ST)/INT+1)*INT
         SR    0,0
         L     1,$TCETIME              CURRENT TIME
         S     1,$TCETIM1              - START TIME
         D     0,$TCEINTV              / INT
         AH    1,=H'1'                 + 1
         L     3,$TCECNT               GET INTERVAL COUNTER EXCEEDED
         LTR   3,3                     UNLIMITED INTERVAL COUNTER ?
         BM    STQ012                  YES ...
         CR    1,3                     INTERVAL COUNTER EXCEEDED ?
         BH    STQ016                  YES ...
         SR    3,1                     GET NEW INTERVAL COUNT
STQ012   DS    0H
         SR    0,0
         M     0,$TCEINTV              * INTERVAL
         A     1,$TCETIM1              + START TIME
         C     1,=F'8640000'           LESS THAN HSECS A DAY ?
         BL    STQ014                  YES ...
         S     1,=F'8640000'
         CLC   $TCEDAT2,$TCEDATE       END DATE = CURRENT DATE ?
         BE    STQ020A                 YES ...
         L     0,$TCETIM2              GET END TIME
         LTR   0,0                     UNLIMITED ENDTIME ?
         BM    STQ013                  YES ...
         C     1,$TCETIM1              REQUEST TIME < START TIME ?
         BL    STQ020                  YES ...
STQ013   DS    0H
         ST    1,$TCETIM3              RESET REQUEST TIME
         ST    3,$TCECNT               RESET CURRENT INTERVAL COUNT
         B     STQ020
STQ014   DS    0H
         ST    1,$TCETIM3              RESET REQUEST TIME
         ST    3,$TCECNT               RESET CURRENT INTERVAL COUNT
STQ015   DS    0H
         OI    $TCEFLG1,$TCE1BYP       BYPASS TIME CHECK FOR THIS $TCQE
         B     STQ020
STQ016   DS    0H
         CLC   $TCEDAT2,$TCEDATE       END DATE = CURRENT DATE ?
         BNE   STQ020                  NO ...
*
STQ020A  DS    0H      $TCQE REQUESTS EVENTS IN THE PAST ONLY
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         B     RC12
*
STQ020   DS    0H
         LR    1,6                     R1=A($TCQE)
         L     15,$ECTVENQ
         CALL  (15),((6),(7)),VL       A($TCQE,$TCQH)
         BAL   14,LST100
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         $POST $TCQECBQ                POST $TCQE QUEUE MANIPULATION
         DROP  6
         B     RC00
*
*
*
         EJECT
LST$TCQE DS    0H
         CLC   ID,=H'1'                ID KEYWORD DEFINED ?
         BE    LST010                  YES ...
         CLC   ID,=H'2'                CURRENT KEYWORD DEFINED ?
         BE    LST020                  YES ...
         CLC   ID,=H'3'                ALL KEYWORD DEFINED ?
         BE    LST030                  YES ...
         CLC   ID,=H'4'                $TCQ KEYWORD DEFINED ?
         BE    LST040                  YES ...
*
* MSG  CMD...  COMMAND INCOMPLETE;  ENTER ID(...), CURRENT, OR ALL
*
         MVC   MSGID,=C'906I'
         BAL   14,PUTMSG
         B     RC12
*
LST010   DS    0H
         LA    4,IDID                  A(PDE)
         USING PDE,4
         L     0,PDEADDR
         ICM   0,B'1000',PDELEN+1
         ST    0,MSGIN1
         $LOCK $TCQLOCK,SETLOCK
         L     1,PDEADDR               A(REQUEST ID)
         LH    2,PDELEN                LENGTH OF ID
         DROP  4
         BAL   14,SRCHTCE              SEARCH FOR $TCQE
         LTR   6,15                    $TCQE FOUND ?
         BZ    LST012                  NO ...
         USING $TCQE,6
         BAL   14,LST100
         $UNLOCK $TCQLOCK
         B     RC00
LST012   DS    0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  $TCQE ID=........ NOT FOUND
*
         MVC   MSGID,=C'902I'
         BAL   14,PUTMSG
         B     RC12
*
LST020   DS    0H
         $LOCK $TCQLOCK,SETLOCK
         L     6,$TCQCTR
         LTR   6,6                     CURRENT $TCQE AVAILABLE ?
         BZ    LST022                  NO ...
         BAL   14,LST100
         $UNLOCK $TCQLOCK
         B     RC00
LST022   DS    0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  NO CURRENT $TCQE
*
         MVC   MSGID,=C'901C'
         BAL   14,PUTMSG
         B     RC12
*
LST030   DS    0H
         $LOCK $TCQLOCK,SETLOCK
         L     6,$TCQTRQ
         LTR   6,6                     ANY $TCQE AVAILABLE ?
         BZ    LST030E                 NO ...
LST032   DS    0H
         L     5,$TCETRQF              GET FORWARD POINTER
         BAL   14,LST100
         LTR   6,5                     LAST REQUEST IN QUEUE ?
         BZ    LST033                  YES ...
         MVC   MSGID,=C'0000'
         SLR   0,0
         ST    0,MSGIN1
         ST    0,MSGIN2
         BAL   14,PUTMSG
         B     LST032
LST033   DS    0H
         $UNLOCK $TCQLOCK
         B     RC00
LST030E  DS    0H
         $UNLOCK $TCQLOCK
*
* MSG  CMD...  NO $TCQE ON QUEUE
*
         MVC   MSGID,=C'901N'
         BAL   14,PUTMSG
         B     RC12
*
LST040   DS    0H
         LR    2,7                     GET A($TCQH)
         SR    3,3
         LA    4,$TCQL                 GET LENGTH
         SRL   4,4                     LENGTH/16
         L     1,$ECTMTPL
         USING MTPLPTR,1
         OI    MTSW1,MTNOIDSW+MTHEXSW
         OI    MTSW2,MTNOXQSW
         MVC   MTMSGID,=C'DUMP'
LST041   DS    0H
         STH   3,0(,13)
         LR    0,13                    OFFSET
         ST    0,MTINSRT1
         MVI   MTLEN1,X'82'
         LA    0,0(3,2)                HEX 1
         ST    0,MTINSRT2
         MVI   MTLEN2,X'84'
         LA    0,4(3,2)                HEX 2
         ST    0,MTINSRT3
         MVI   MTLEN3,X'84'
         LA    0,8(3,2)                HEX 3
         ST    0,MTINSRT4
         MVI   MTLEN4,X'84'
         LA    0,12(3,2)               HEX 4
         ST    0,MTINSRT5
         MVI   MTLEN5,X'84'
*        LA    0,0(3,2)                CHAR
         LA    0,PRNTABLE              CHAR
         ST    0,MTINSRT6
         LA    15,0(3,2)
         MVC   PRNTABLE+1(16),0(15)
         TR    PRNTABLE+1(16),PRNTBL
         MVI   MTLEN6,X'12'
         L     15,$ECTEFF2
         BALR  14,15
         LA    3,16(,3)
         BCT   4,LST041
         NI    MTSW1,FF-MTNOIDSW-MTHEXSW
         NI    MTSW2,FF-MTNOXQSW
         DROP  1
         B     RC00
*
*
*
LST100   DS    0H
         STM   0,15,BALSA
         ST    6,DW
         LA    0,DW
         ST    0,MSGIN1
         MVI   MSGIN1,128+4
         L     1,$TCETIM3
         BAL   14,TIMEHS
         MVC   REQTIM1,0(15)           MOVE HH:MM:SS.TH
         LA    0,REQTIM1
         ST    0,MSGIN2
         MVI   MSGIN2,8                USE HH:MM:SS
         LA    0,$TCERQID
         ICM   0,B'1000',$TCERQIL
         ST    0,MSGIN3
         MVC   MSGID,=C'900H'
         LA    0,0
         C     6,$TCQCTR
         BNE   LST102
         LA    0,=C'CURRENT $TCQE'
         ICM   0,B'1000',=X'0D'
LST102   DS    0H
         ST    0,MSGIN4
         BAL   14,PUTMSG
*
         CLC   FTYP,=H'1'              FORMAT DISPLAY REQU. ?
         BE    LSTFORM                 YES ...
         CLC   FTYP,=H'2'              DUMP DISPLAY REQU. ?
         BE    LSTDUMP                 YES ...
         B     LST199
*
LSTFORM  DS    0H                      LIST FORMATED $TCQE
         L     1,$TCETIME
         BAL   14,TIMEHS
         MVC   REQTIM1,0(15)           MOVE HH:MM:SS.TH
         LA    0,REQTIM1
         ST    0,MSGIN1
         MVI   MSGIN1,8                USE HH:MM:SS
         MVC   REQDAT1,=X'20204B202020'
         ED    REQDAT1,$TCEDATE+1
         LA    0,REQDAT1
         ST    0,MSGIN2
         MVI   MSGIN2,6
         TM    $TCEFLG1,$TCE1HLD
         BO    LSTF011
         LA    0,=C'ACTIVE'
         ICM   0,B'1000',=X'06'
         B     LSTF012
LSTF011  DS    0H
         LA    0,=C'HOLD'
         ICM   0,B'1000',=X'04'
LSTF012  DS    0H
         ST    0,MSGIN3
         MVC   MSGID,=C'900C'
         BAL   14,PUTMSG
*
*
         LA    0,$TCERQID
         ICM   0,B'1000',$TCERQIL
         ST    0,MSGIN1
         MVC   REQDAT1,=X'20204B202020'
         ED    REQDAT1,$TCEDAT1+1
         LA    0,REQDAT1
         ST    0,MSGIN2
         MVI   MSGIN2,6
         SLR   0,0
         CLI   $TCEDAT2,X'FF'
         BE    LSTF021
         MVC   REQDAT2,=X'20204B202020'
         ED    REQDAT2,$TCEDAT2+1
         LA    0,REQDAT2
         ICM   0,B'1000',=X'06'
LSTF021  DS    0H
         ST    0,MSGIN3
*
         L     1,$TCETIM1
         BAL   14,TIMEHS
         MVC   REQTIM1,0(15)           MOVE HH:MM:SS.TH
         LA    0,REQTIM1
         ST    0,MSGIN4
         MVI   MSGIN4,8                USE HH:MM:SS
         SLR   0,0
         CLI   $TCETIM2,X'FF'
         BE    LSTF031
         L     1,$TCETIM2
         BAL   14,TIMEHS
         MVC   REQTIM2,0(15)           MOVE HH:MM:SS.TH
         LA    0,REQTIM2
         ICM   0,B'1000',=X'08'
LSTF031  DS    0H
         ST    0,MSGIN5
*
         MVC   MSGID,=C'900T'
         BAL   14,PUTMSG
*
*
LSTF04   DS    0H
         L     1,$TCEINTV
         BAL   14,TIMEHS
         MVC   REQTIM1,0(15)           MOVE HH:MM:SS.TH
         LA    0,REQTIM1
         ST    0,MSGIN1
         MVI   MSGIN1,8                USE HH:MM:SS
*
         L     0,$TCEINTC
         CVD   0,DW
         OI    DW+7,X'0F'
         UNPK  REQINT,DW
         LA    0,REQINT
         ST    0,MSGIN2
         MVI   MSGIN2,8
*
         MVC   MSGID,=C'900I'
         BAL   14,PUTMSG
*
LSTF05   DS    0H
         MVC   MSGID,=C'9D10'
         LA    14,$TCEDSC
         LH    15,$TCEDSCL
         LTR   15,15
         BZ    LSTF05E
LSTF05C  DS    0H
         SR    5,5
         MVI   MSGID+3,C'0'
         CH    15,=H'65'
         BNH   LSTF05L
         MVI   MSGID+3,C'C'
         LR    4,14
         LR    5,15
         LH    15,=H'65'
         LA    2,0(15,14)
LSTF05B  DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LSTF05B
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LSTF05L
LSTF05N  DS    0H
         SR    14,14
         SR    15,15
         SR    5,5
LSTF05L  DS    0H
         ST    14,MSGIN1
         STC   15,MSGIN1
         BAL   14,PUTMSG
         LTR   5,5
         BZ    LSTF05E
         MVI   MSGID+2,C'2'
         LR    14,4
         LR    15,5
         B     LSTF05C
LSTF05E  DS    0H
*
LSTF06   DS    0H
         MVC   MSGID,=C'9C10'
         LA    14,$TCECMD
         LH    15,$TCECMDL
         LTR   15,15
         BZ    LSTF06E
LSTF06C  DS    0H
         SR    5,5
         MVI   MSGID+3,C'0'
         CH    15,=H'65'
         BNH   LSTF06L
         MVI   MSGID+3,C'C'
         LR    4,14
         LR    5,15
         LH    15,=H'65'
         LA    2,0(15,14)
LSTF06B  DS    0H
         BCTR  2,0
         CLI   0(2),C' '
         BNE   LSTF06B
         LR    14,4
         SR    2,4
         LA    15,1(2)
         LA    4,0(14,15)
         SR    5,15
         B     LSTF06L
LSTF06N  DS    0H
         SR    14,14
         SR    15,15
         SR    5,5
LSTF06L  DS    0H
         ST    14,MSGIN1
         STC   15,MSGIN1
         BAL   14,PUTMSG
         LTR   5,5
         BZ    LSTF06E
         MVI   MSGID+2,C'2'
         LR    14,4
         LR    15,5
         B     LSTF06C
LSTF06E  DS    0H
*
*
LSTF07   DS    0H
         MVI   REQDAY1,C' '
         MVC   REQDAY1+1(L'REQDAY1-1),REQDAY1
         MVI   REQDAY2,C' '
         MVC   REQDAY2+1(L'REQDAY2-1),REQDAY2
         LA    1,REQDAY1
*
         TM    $TCEDAY1,WEEKDAY+WEEKEND
         BNZ   LSTF070
         TM    $TCEDAY2,HOLIDAY+NHOLIDAY
         BZ    LSTF07E
*
LSTF070  DS    0H
         TM    $TCEDAY1,WEEKDAY
         BNO   LSTF071
         MVC   0(7,1),=C'WEEKDAY'
         LA    1,8(,1)
         B     LSTF076A
LSTF071  DS    0H
         TM    $TCEDAY1,MONDAY
         BNO   LSTF072
         MVC   0(6,1),=C'MONDAY'
         LA    1,7(,1)
LSTF072  DS    0H
         TM    $TCEDAY1,TUEDAY
         BNO   LSTF073
         MVC   0(7,1),=C'TUESDAY'
         LA    1,8(,1)
LSTF073  DS    0H
         TM    $TCEDAY1,WEDDAY
         BNO   LSTF074
         MVC   0(9,1),=C'WEDNESDAY'
         LA    1,10(,1)
LSTF074  DS    0H
         TM    $TCEDAY1,THUDAY
         BNO   LSTF075
         MVC   0(8,1),=C'THURSDAY'
         LA    1,9(,1)
LSTF075  DS    0H
         TM    $TCEDAY1,FRIDAY
         BNO   LSTF076A
         MVC   0(6,1),=C'FRIDAY'
         LA    1,7(,1)
LSTF076A DS    0H
         TM    $TCEDAY1,WEEKEND
         BNO   LSTF076
         MVC   0(7,1),=C'WEEKEND'
         B     LSTF078
LSTF076  DS    0H
         TM    $TCEDAY1,SATDAY
         BNO   LSTF077
         MVC   0(8,1),=C'SATURDAY'
         LA    1,9(,1)
LSTF077  DS    0H
         TM    $TCEDAY1,SUNDAY
         BNO   LSTF078
         MVC   0(6,1),=C'SUNDAY'
LSTF078  DS    0H
         TM    $TCEDAY2,HOLIDAY
         BNO   LSTF079
         MVC   REQDAY2+0(7),=C'HOLIDAY'
LSTF079  DS    0H
         TM    $TCEDAY2,NHOLIDAY
         BNO   LSTF07A
         MVC   REQDAY2+9(9),=C'NOHOLIDAY'
LSTF07A  DS    0H
         LA    0,REQDAY1
         ST    0,MSGIN1
         MVI   MSGIN1,L'REQDAY1
         LA    0,REQDAY2
         ST    0,MSGIN2
         MVI   MSGIN2,L'REQDAY2
         MVC   MSGID,=C'900W'
         BAL   14,PUTMSG
LSTF07E  DS    0H
*
*
LSTF08   DS    0H
         CLC   $TCEMNTH,=X'0000'
         BE    LSTF089Z
         MVI   REQMON,C' '
         MVC   REQMON+1(L'REQMON-1),REQMON
         LH    3,$TCEMNTH
         SLL   3,16
         LA    4,LSTF08TB              A(MONTH TABLE ENTRY)
         LA    5,REQMON
         XC    DR(8),DR
LSTF08A  DS    0H
         SR    2,2
         SLDL  2,2
         CH    2,=H'2'
         SLL   2,2                     *4
         B     *+4(2)
         B     LSTF080                 B'0000'
         B     LSTF081                 B'0001'
         B     LSTF082                 B'0010'
         B     LSTF083                 B'0011'
*
LSTF08B  DS    0H
         L     1,DR                    GET FROM-RANGE
         LTR   1,1
         BZ    LSTF08B3
         MVC   0(3,5),0(1)
         LA    5,3(,5)
LSTF08B1 DS    0H
         L     1,DR+4                  GET TO-RANGE
         LTR   1,1
         BZ    LSTF08B2
         MVI   0(5),C':'
         LA    5,1(,5)
         MVC   0(3,5),0(1)
         LA    5,3(,5)
LSTF08B2 DS    0H
         MVI   0(5),C','
         LA    5,1(,5)
LSTF08B3 DS    0H
         XC    DR(8),DR
         BR    14
*
LSTF08TB DS    0H
         DC    C'JAN',C'FEB',C'MAR',C'APR',C'MAI',C'JUN'
         DC    C'JUL',C'AUG',C'SEP',C'OCT',C'NOV',C'DEC'
*
LSTF080  DS    0H                      B'0000'
         BAL   14,LSTF08B
         B     LSTF08N
*
LSTF081  DS    0H                      B'0001'
         BAL   14,LSTF08B
         LA    0,3(4)
         ST    0,DR
         B     LSTF08N
*
LSTF082  DS    0H                      B'0010'
         L     0,DR
         LTR   0,0
         BNZ   LSTF0822
         ST    4,DR
         B     LSTF0823
LSTF0822 DS    0H
         ST    4,DR+4
LSTF0823 DS    0H
         BAL   14,LSTF08B
         B     LSTF08N
*
LSTF083  DS    0H                      B'0011'
         L     0,DR
         LTR   0,0                     FROM-RANGE = 0 ?
         BNZ   LSTF0832                NO ...
         ST    4,DR
LSTF0832 DS    0H
         LA    0,3(,4)
         ST    0,DR+4
*
LSTF08N  DS    0H
         LTR   3,3                     NO MORE BITS ON
         BZ    LSTF08N1
         LA    4,6(,4)
         B     LSTF08A
LSTF08N1 DS    0H
         BAL   14,LSTF08B
*
LSTF08Z  DS    0H
         LA    0,REQMON
         ST    0,MSGIN1
         SR    5,0
         BCTR  5,0
         STC   5,MSGIN1
         MVC   MSGID,=C'900M'
         BAL   14,PUTMSG
LSTF089Z DS    0H
*
*
LSTF09   DS    0H
         CLC   $TCEDAYM,=X'00000000'
         BE    LSTF099Z
         MVI   REQDAY1,C' '
         MVC   REQDAY1+1(L'REQDAY1-1),REQDAY1
         L     3,$TCEDAYM
         LA    4,1
         LA    5,REQDAY1
         XC    DR(8),DR
LSTF09A  DS    0H
         SR    2,2
         SLDL  2,2
         SLL   2,2                     *4
         B     *+4(2)
         B     LSTF090                 B'0000'
         B     LSTF091                 B'0001'
         B     LSTF092                 B'0010'
         B     LSTF093                 B'0011'
*
LSTF09B  DS    0H
         L     1,DR                    GET FROM-RANGE
         LTR   1,1
         BZ    LSTF09B3
         CVD   1,DW
         MVC   REQDAY,=X'40202020'
         LA    1,REQDAY+L'REQDAY-1
         EDMK  REQDAY,DW+6
         LA    2,REQDAY+L'REQDAY
         SR    2,1                     GET LENGTH OF ID
         BCTR  2,0
         EX    2,MVCF09
         LA    5,1(2,5)
LSTF09B1 DS    0H
         L     1,DR+4                  GET TO-RANGE
         LTR   1,1
         BZ    LSTF09B2
         MVI   0(5),C':'
         LA    5,1(,5)
         CVD   1,DW
         MVC   REQDAY,=X'40202020'
         LA    1,REQDAY+L'REQDAY-1
         EDMK  REQDAY,DW+6
         LA    2,REQDAY+L'REQDAY
         SR    2,1                     GET LENGTH OF ID
         BCTR  2,0
         EX    2,MVCF09
         LA    5,1(2,5)
LSTF09B2 DS    0H
         MVI   0(5),C','
         LA    5,1(,5)
LSTF09B3 DS    0H
         XC    DR(8),DR
         BR    14
MVCF09   MVC   0(0,5),0(1)
*
LSTF090  DS    0H                      B'0000'
         BAL   14,LSTF09B
         B     LSTF09N
*
LSTF091  DS    0H                      B'0001'
         BAL   14,LSTF09B
         LA    0,1(4)
         ST    0,DR
         B     LSTF09N
*
LSTF092  DS    0H                      B'0010'
         L     0,DR
         LTR   0,0
         BNZ   LSTF0922
         ST    4,DR
         B     LSTF0923
LSTF0922 DS    0H
         ST    4,DR+4
LSTF0923 DS    0H
         BAL   14,LSTF09B
         B     LSTF09N
*
LSTF093  DS    0H                      B'0011'
         L     0,DR
         LTR   0,0                     FROM-RANGE = 0 ?
         BNZ   LSTF0932                NO ...
         ST    4,DR
LSTF0932 DS    0H
         LA    0,1(,4)
         ST    0,DR+4
*
LSTF09N  DS    0H
         LTR   3,3                     NO MORE BITS ON
         BZ    LSTF09N1
         LA    4,2(4)
         B     LSTF09A
LSTF09N1 DS    0H
         BAL   14,LSTF09B
*
LSTF09Z  DS    0H
         LA    0,REQDAY1
         ST    0,MSGIN1
         SR    5,0
         BCTR  5,0
         STC   5,MSGIN1
         MVC   MSGID,=C'900D'
         BAL   14,PUTMSG
LSTF099Z DS    0H
*
         B     LST199
*
LSTDUMP  DS    0H                      LIST IN DUMP FORMAT
         LR    2,6                     GET A($TCQE)
         SR    3,3
         LA    4,$TCEL                 GET LENGTH
         SRL   4,4                     LENGTH/16
         L     1,$ECTMTPL
         USING MTPLPTR,1
         OI    MTSW1,MTNOIDSW+MTHEXSW
         OI    MTSW2,MTNOXQSW
         MVC   MTMSGID,=C'DUMP'
LSTD010  DS    0H
         STH   3,0(,13)
         LR    0,13                    OFFSET
         ST    0,MTINSRT1
         MVI   MTLEN1,X'82'
         LA    0,0(3,2)                HEX 1
         ST    0,MTINSRT2
         MVI   MTLEN2,X'84'
         LA    0,4(3,2)                HEX 2
         ST    0,MTINSRT3
         MVI   MTLEN3,X'84'
         LA    0,8(3,2)                HEX 3
         ST    0,MTINSRT4
         MVI   MTLEN4,X'84'
         LA    0,12(3,2)               HEX 4
         ST    0,MTINSRT5
         MVI   MTLEN5,X'84'
*        LA    0,0(3,2)                CHAR
         LA    0,PRNTABLE              CHAR
         ST    0,MTINSRT6
         LA    15,0(3,2)
         MVC   PRNTABLE+1(16),0(15)
         TR    PRNTABLE+1(16),PRNTBL
         MVI   MTLEN6,X'12'
         L     15,$ECTEFF2
         BALR  14,15
         LA    3,16(,3)
         BCT   4,LSTD010
         NI    MTSW1,FF-MTNOIDSW-MTHEXSW
         NI    MTSW2,FF-MTNOXQSW
         DROP  1
LST199   DS    0H
         LM    0,15,BALSA
         BR    14
*
*
*
         SPACE 5
DEL$TCQE DS    0H
         LA    0,=C'DELETED'
         ST    0,MSGIN2
         MVI   MSGIN2,7
         CLC   ID,=H'1'                ID KEYWORD DEFINED ?
         BE    DEL010                  YES ...
         CLC   ID,=H'2'                CURRENT KEYWORD DEFINED ?
         BE    DEL020                  YES ...
         CLC   ID,=H'3'                ALL KEYWORD DEFINED ?
         BE    DEL030                  YES ...
*
* MSG  CMD...  COMMAND INCOMPLETE;  ENTER ID(...), CURRENT, OR ALL
*
         MVC   MSGID,=C'906I'
         BAL   14,PUTMSG
         B     RC12
*
DEL010   DS    0H
         LA    4,IDID                  A(PDE)
         USING PDE,4
         L     0,PDEADDR
         ICM   0,B'1000',PDELEN+1
         ST    0,MSGIN1
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
         L     1,PDEADDR               A(REQUEST ID)
         LH    2,PDELEN                LENGTH OF ID
         DROP  4
         BAL   14,SRCHTCE              SEARCH FOR $TCQE
         LTR   6,15                    $TCQE FOUND ?
         BZ    DEL012                  NO ...
         USING $TCQE,6
         BAL   14,DEL100
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         $POST $TCQECBQ                POST $TCQE QUEUE MANIPULATION
         B     RC00
DEL012   DS    0H
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
*
* MSG  CMD...  $TCQE ID=........ NOT FOUND
*
         MVC   MSGID,=C'902I'
         BAL   14,PUTMSG
         B     RC12
*
DEL020   DS    0H
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
         L     6,$TCQCTR
         LTR   6,6                     CURRENT $TCQE AVAILABLE ?
         BZ    DEL022                  NO ...
         BAL   14,DEL100
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         $POST $TCQECBQ                POST $TCQE QUEUE MANIPULATION
         B     RC00
DEL022   DS    0H
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
*
* MSG  CMD...  NO CURRENT $TCQE
*
         MVC   MSGID,=C'901C'
         BAL   14,PUTMSG
         B     RC12
*
DEL030   DS    0H
         $LOCK $TCQLOCK,SETLOCK        OBTAIN $TCQE LOCK
         L     6,$TCQTRQ
         LTR   6,6                     ANY $TCQE AVAILABLE ?
         BZ    DEL030E                 NO ...
DEL032   DS    0H
         L     5,$TCETRQF              GET FORWARD POINTER
         C     6,$TCQCTR               CURRENT REQUEST ?
         BNE   DEL034                  NO ...
         OI    $TCEFLG1,$TCE1DEL       SET DELETE FLAG
         LTR   5,5                     CURRENT IS LAST $TCQE ON QUEUE ?
         BZ    DEL037                  YES ...
         LR    6,5                     GET A(NEXT $TCQE)
         B     DEL032
DEL034   DS    0H
         BAL   14,DEL100               GET A(NEXT $TCQE)
         LTR   6,5                     $TCQE WAS LAST IN QUEUE ?
         BNZ   DEL032                  NO ...
DEL036   DS    0H
         L     6,$TCQCTR               GET A(CURRENT REQUEST)
         LTR   6,6                     QUEUE IS EMPTY ?
         BZ    DEL038                  YES ...
DEL037   DS    0H
         BAL   14,DEL100
DEL038   DS    0H
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
         $POST $TCQECBQ                POST $TCQE QUEUE MANIPULATION
         B     RC00
DEL030E  DS    0H
         $UNLOCK $TCQLOCK              RELEASE $TCQE LOCK
*
* MSG  CMD...  NO $TCQE ON QUEUE
*
         MVC   MSGID,=C'901N'
         BAL   14,PUTMSG
         B     RC12
*
*
*
DEL100   DS    0H
         STM   0,15,BALSA
         LA    0,$TCERQID
         ICM   0,B'1000',$TCERQIL
         ST    0,MSGIN1
         C     6,$TCQCTR               $TCQE IS CURRENT REQUEST ?
         BNE   DEL101                  NO ...
         OI    $TCEFLG1,$TCE1DEL       SET DELETE FLAG
*
* MSG  CMD...  $TCQE ID=........ DELETE IN PROGRESS
*
         MVC   MSGID,=C'907I'
         BAL   14,PUTMSG
         B     DEL102                  CMDTT WILL RELEASE SPACE
DEL101   DS    0H
         L     15,$ECTVDEQ
         CALL  (15),((6),(7)),VL       A($TCQE,$TCQH)
*
* MSG  CMD...  $TCQE ID=........ DELETED
*
         MVC   MSGID,=C'903I'
         BAL   14,PUTMSG
*
         L     0,$TCELNG               GET LENGTH OF BLOCK
         FREEMAIN R,LV=(0),A=(6)
*
DEL102   DS    0H
         LM    0,15,BALSA
         BR    14
*
         DROP  6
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
*
         DROP  7,8,9
         EJECT
*---------------------------------------------------------------------*
*        BALR  ROUTINES
*---------------------------------------------------------------------*
         SPACE 5
TIMEHS   DS    0H                      CONVERT HSECS INTO HH:MM:SS.TS
*
*        R1    TIME IN HSECS
*
*
         STM   0,14,THSSA
         SLR   0,0
         D     0,=F'100'               GET TIME IN SECONDS
         CVD   0,THSDW                 GET TH
         OI    THSDW+7,X'0F'
         UNPK  TH,THSDW+6(2)
         SLR   0,0
         D     0,=F'60'
         CVD   0,THSDW                 GET SS
         OI    THSDW+7,X'0F'
         UNPK  SS,THSDW+6(2)
         SLR   0,0
         D     0,=F'60'
         CVD   0,THSDW                 GET MM
         OI    THSDW+7,X'0F'
         UNPK  MM,THSDW+6(2)
         CVD   1,THSDW                 GET HH
         OI    THSDW+7,X'0F'
         UNPK  HH,THSDW+6(2)
         LA    15,HHMMSSTH
         LM    0,14,THSSA
         BR    14
         SPACE 3
THSSA    DS    15F
THSDW    DS    D
HHMMSSTH DS    0CL11                   HH:MM:SS.TH
HH       DS    CL2
         DC    C':'
MM       DS    CL2
         DC    C':'
SS       DS    CL2
         DC    C'.'
TH       DS    CL2
         SPACE 5
SRCHTCE  DS    0H                      SEARCH FOR CURRENT GROUP
*
*        R1    A(REQUEST ID)
*        R2    LENGTH OF REQUEST ID
*        R7    A($TCQH)
*        R9    A($ECT)
*
         USING $ECT,9
         USING $TCQH,7
*
         STM   0,14,BALSA
SRCH010  DS    0H
         LR    3,2                     REAL LENGTH
         BCTR  2,0                     EXECUTABLE LENGTH
         L     15,$TCQTRQ
         USING $TCQE,15
SRCH020  DS    0H
         LTR   15,15                   ANY $TCQE DEFINED ?
         BZ    SRCH040                 NO ...
         CLM   3,B'0001',$TCERQIL      SAME LENGTH ?
         BNE   SRCH030                 NO ...
         EX    2,SRCHCLC               SAME REQUEST ID ?
         BE    SRCH040                 YES ...
SRCH030  DS    0H
         L     15,$TCETRQF
         B     SRCH020
SRCH040  DS    0H
         LM    0,14,BALSA
         BR    14
         SPACE
SRCHCLC  CLC   $TCERQID(0),0(1)
         DROP  7,9,15
         SPACE 5
PUTMSG   DS    0H
         STM   0,15,PMLSA
         USING $ECT,9
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,MSGID
         MVC   MTINSRT1,MSGIN1
         MVC   MTINSRT2,MSGIN2
         MVC   MTINSRT3,MSGIN3
         MVC   MTINSRT4,MSGIN4
         MVC   MTINSRT5,MSGIN5
         MVC   MTINSRT6,MSGIN6
         L     15,$ECTEFF2
         BALR  14,15
         LM    0,15,PMLSA
         BR    14
         DROP  9,1
         SPACE 5
TESTREQ  DS    0H
*
*        R6=A($TCQE)
*        R7=A($TCQH)
*        R10=BASE REG
*        R14=RETURN ADDR
*
*        DESTROYS REG 0,1
*
         USING $TCQE,6
         USING $TCQH,7
*
         CLC   $TCEDAT1,$TCQDATE       START DATE > CURRENT DATE ?
         BH    TREQNO                  YES ...  SKIP THIS $TCQE
         CLC   $TCEDAT2,$TCQDATE       END DATE < CURRENT DATE ?
         BL    TREQNO                  YES ...  SKIP THIS $TCQE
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
         DROP  6,7
*
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
BALSA    DC    18A(0)
PMLSA    DC    18A(0)
*
CPNAME   DC    CL8'TCMD'
CTL      DC    C'CTL'
*
MVC      MVC   0(0,14),0(15)
*
MYFLAG   DC    X'00'
RES      EQU   X'80'
*
MSGID    DC    CL4' '
MSGIN1   DC    A(0)
MSGIN2   DC    A(0)
MSGIN3   DC    A(0)
MSGIN4   DC    A(0)
MSGIN5   DC    A(0)
MSGIN6   DC    A(0)
*
DW       DS    D
DR       DS    2F
*
REQTIM1  DS    CL11
REQTIM2  DS    CL11
REQDAT1  DS    CL6
REQDAT2  DS    CL6
REQINT   DS    CL8
REQDAY   DS    CL4
REQDAY1  DS    CL56
REQDAY2  DS    CL18
REQMON   DS    CL47
*
         DS    CL1                     LENGTH OF ID
RQID     DS    CL8                     ID
*
SETLOCK  DS    2F
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLTCMD)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(FIX$TCQE)
*
FIX$TCQE DS    0D
         ORG   *+$TCEL                 RESERVE SPACE FOR PROTOTYPE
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
PRNTABLE DC    C'*',CL16' ',C'*'
PRNTBL   DS    0C
         DC    C'................'     00 - 0F
         DC    C'................'     10 - 1F
         DC    C'................'     20 - 2F
         DC    C'................'     30 - 3F
         DC    C' ...........<(+.'     40 - 4F
         DC    C'&&.........!$*);^'    50 - 5F
         DC    C'-/.........,%_>?'     60 - 6F
         DC    C'..........:#.''="'    70 - 7F
         DC    C'.abcdefghi......'     80 - 8F
         DC    C'.jklmnopqr......'     90 - 9F
         DC    C'..stuvwxyz......'     A0 - AF
         DC    C'................'     B0 - BF
         DC    C'.ABCDEFGHI......'     C0 - CF
         DC    C'.JKLMNOPQR......'     D0 - DF
         DC    C'..STUVWXYZ......'     E0 - EF
         DC    C'0123456789......'     F0 - FF
*
         LTORG
*
         SPACE 5
         DROP  10,11,12                DROP BASE REGS FOR MAIN
         EJECT
*---------------------------------------------------------------------*
*        COMMAND SYNTAX
*---------------------------------------------------------------------*
*
*     CMD   *TCMD   SET
*                   DELETE
*                   ALTER
*                   HALT
*                   RESUME
*                   LIST
*                   TRACE
*
*                   ID(.....) / CURRENT / ALL / $TCQH
*
*                   CMD(.....)
*
*                   DESCRIPTION(.....)
*
*                   DATE(..... , .....)         DD/MM/YY   YY.DDD
*                                               DD/MM       YYDDD
*
*                   TIME(..... , .....)         HH.MM.SS       HHMMSS
*                                               HH.MM          HHMM
*                                               HH             HH
*
*                   INTERVAL(.....)             HH:MM:SS   SSSSS
*
*                   COUNT(.....)
*
*                   DAY(....)                  (1,2:6)
*                   MONTH(..)                  (1,2,3:6) (JAN:DEC)
*                   YEAR(....)
*
*                   WEEKDAY        MONDAY
*                                  TUESDAY
*                                  WEDNESDAY
*                                  THURSDAY
*                                  FRIDAY
*                   WEEKEND        SATURDAY
*                                  SUNDAY
*                   HOLIDAY
*                   NOHOLIDAY/WORKINGDAY
*
*                   FORMAT/DUMP
*
*                   LEVEL(0,1,2,3,4)
*
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLTCMD  IKJPARM
OPTION   IKJKEYWD DEFAULT='LIST'
         IKJNAME 'LIST'
         IKJNAME 'SET'
         IKJNAME 'DELETE'
         IKJNAME 'ALTER'
         IKJNAME 'HALT',ALIAS=('HOLD')
         IKJNAME 'RESUME'
         IKJNAME 'TRACE'
*
ID       IKJKEYWD
         IKJNAME 'IDENTIFIER',SUBFLD=IDSF
         IKJNAME 'CURRENT'
         IKJNAME 'ALL'
         IKJNAME '$TCQH'
*
CMD      IKJKEYWD
         IKJNAME 'COMMAND',SUBFLD=CMDSF,ALIAS=('ACTION','CMD')
*
DESC     IKJKEYWD
         IKJNAME 'DESCRIPTION',SUBFLD=DESCSF
*
DATE     IKJKEYWD
         IKJNAME 'DATE',SUBFLD=DATESF
*
TIME     IKJKEYWD
         IKJNAME 'TIME',SUBFLD=TIMESF
*
INTV     IKJKEYWD
         IKJNAME 'INTERVAL',SUBFLD=INTVSF,ALIAS=('INTV')
*
COUNT    IKJKEYWD
         IKJNAME 'COUNT',SUBFLD=COUNTSF,ALIAS=('LIMIT')
*
DAY      IKJKEYWD
         IKJNAME 'DAY',SUBFLD=DAYSF
*
MONTH    IKJKEYWD
         IKJNAME 'MONTH',SUBFLD=MONTHSF
*
YEAR     IKJKEYWD
         IKJNAME 'YEAR',SUBFLD=YEARSF
*
WMON     IKJKEYWD
         IKJNAME 'MONDAY'
WTUE     IKJKEYWD
         IKJNAME 'TUESDAY'
WWED     IKJKEYWD
         IKJNAME 'WEDNESDAY'
WTHU     IKJKEYWD
         IKJNAME 'THURSDAY'
WFRI     IKJKEYWD
         IKJNAME 'FRIDAY'
*
WSAT     IKJKEYWD
         IKJNAME 'SATURDAY'
WSUN     IKJKEYWD
         IKJNAME 'SUNDAY'
*
WDAY     IKJKEYWD
         IKJNAME 'WEEKDAY'
WEND     IKJKEYWD
         IKJNAME 'WEEKEND'
*
HOLI     IKJKEYWD
         IKJNAME 'HOLIDAY'
HOLIN    IKJKEYWD
         IKJNAME 'NOHOLIDAY',ALIAS='WORKINGDAY'
*
FTYP     IKJKEYWD
         IKJNAME 'FORMAT'
         IKJNAME 'DUMP'
*
LEVEL    IKJKEYWD
         IKJNAME 'LEVEL',SUBFLD=LEVELSF
*
IDSF     IKJSUBF
IDID     IKJIDENT 'IDENTIFIER',PROMPT='IDENTIFIER',                    X
               UPPERCASE,                                              X
               FIRST=ANY,OTHER=ANY,MAXLNTH=8
*
CMDSF    IKJSUBF
CMDID    IKJIDENT 'COMMAND',PROMPT='COMMAND TO BE EXECUTED',           X
               CHAR,ASIS,                                              X
               FIRST=ANY,OTHER=ANY,MAXLNTH=94
*
DESCSF   IKJSUBF
DESCID   IKJIDENT 'DESCRIPTION',PROMPT='DESCRIPTION',                  X
               CHAR,ASIS,                                              X
               FIRST=ANY,OTHER=ANY,MAXLNTH=255
*
DATESF   IKJSUBF
DATEID   IKJIDENT 'START DATE',PROMPT='START DATE',                    X
               ASIS,                                                   X
               FIRST=NUMERIC,OTHER=ANY,MAXLNTH=10,                     X
               VALIDCK=VCKDATE
DATEID1  IKJIDENT 'END DATE',                                          X
               ASIS,                                                   X
               FIRST=NUMERIC,OTHER=ANY,MAXLNTH=10,                     X
               VALIDCK=VCKDATE1
*
TIMESF   IKJSUBF
TIMEID   IKJIDENT 'START TIME',PROMPT='START TIME',                    X
               ASIS,                                                   X
               FIRST=NUMERIC,OTHER=ANY,MAXLNTH=8,                      X
               VALIDCK=VCKTIME
TIMEID1  IKJIDENT 'END TIME',                                          X
               ASIS,                                                   X
               FIRST=NUMERIC,OTHER=ANY,MAXLNTH=8,                      X
               VALIDCK=VCKTIME1
*
INTVSF   IKJSUBF
INTVID   IKJIDENT 'INTERVAL',DEFAULT='0',                              X
               FIRST=NUMERIC,OTHER=ANY,MAXLNTH=8,                      X
               VALIDCK=VCKINTV
*
COUNTSF  IKJSUBF
COUNTID  IKJIDENT 'COUNT',DEFAULT='0',                                 X
               FIRST=NUMERIC,OTHER=NUMERIC,MAXLNTH=8,                  X
               VALIDCK=VCKCOUNT
*
DAYSF    IKJSUBF
DAYID    IKJIDENT 'DAY',PROMPT='DAY',                                  X
               LIST,RANGE,                                             X
               FIRST=NUMERIC,OTHER=NUMERIC,MAXLNTH=2,                  X
               VALIDCK=VCKDAY
*
MONTHSF  IKJSUBF
MONTHID  IKJIDENT 'MONTH',PROMPT='MONTH',                              X
               LIST,RANGE,                                             X
               FIRST=ANY,OTHER=ANY,MAXLNTH=3,                          X
               VALIDCK=VCKMONTH
*
YEARSF   IKJSUBF
YEARID   IKJIDENT 'YEAR',PROMPT='YEAR',                                X
               RANGE,                                                  X
               FIRST=NUMERIC,OTHER=NUMERIC,MAXLNTH=4,                  X
               VALIDCK=VCKYEAR
*
LEVELSF  IKJSUBF
LEVELID  IKJIDENT 'LEVEL',                                             X
               FIRST=NUMERIC,MAXLNTH=1,                                X
               VALIDCK=VCKLEVEL
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        VALIDITY CHECKING ROUTINES
*---------------------------------------------------------------------*
         SPACE 3
VCKDATE  DS    0H
         SAVE  (14,12),,CTLTCMD-VCKDATE
         USING VCKDATE,15
         MVI   VDATFLG,X'00'           CLEAR FLAG
         B     VCKDAT
         SPACE 2
VCKDATE1 DS    0H
         SAVE  (14,12),,CTLTCMD-VCKDATE1
         USING VCKDATE1,15
         MVI   VDATFLG,VDATRNG         SET FLAG
         DROP  15
VCKDAT   DS    0H
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9
         L     11,A$TCQH                GET POINTER TO $TCQH
         USING $TCQH,11
*
         L     3,PDEADDR
         LH    4,PDELEN
*
         LR    2,3                     START OF SUBPARAMETER
         LA    15,8
         BAL   14,VDATDLM4         GET YYYYDDD/YYDDD/DDD/YYYY./YY./DD.
         LR    7,15
         BZ    VDAT010                 DATE = YYDDD / DDD
         LA    15,3
         BAL   14,VDATDLM2             GET DDD / MM
         LR    6,15
         BZ    VDAT020                 DATE = YY.DDD / DD.MM
         LA    15,4
         BAL   14,VDATNUM              GET YYYY / YY
         LR    5,15
         B     VDAT030                 DATE = DD.MM.YYYY / DD.MM.YY
*
VDAT010  DS    0H                      DATE = YYYYDDD / YYDDD / DDD
         CH    0,=H'6'
         BE    VCKRC04
         CH    0,=H'4'
         BE    VCKRC04
         CH    0,=H'7'                 YYYYDDD ?
         BE    VDAT011                 YES
         L     0,VDATDW+4              X'00YYDDDF'
         CLM   0,B'1100',=H'0'         X'00YY....'
         BNE   VDAT040
         ICM   0,B'1100',$TCQDATE      SET CURRENT YEAR
         B     VDAT040
VDAT011  DS    0H                      DATE = YYYYDDD
         L     0,VDATDW+4              X'YYYYDDDF'
         CLM   0,B'1100',=H'0'         YYYY = 0 ?
         BE    VCKRC04                 YES ...
         LR    1,0                     X'YYYYDDDF'
         ICM   1,B'0010',=X'F0'        X'YYYYF0DF'
         SRL   1,12                    X'000YYYYF'
         XC    VDATDW,VDATDW
         ST    1,VDATDW+4              X'........000YYYYF'
         CVB   7,VDATDW                GET YEAR IN BINARY'
         LR    15,7
         SR    14,14
         D     14,=F'100'
         SH    15,=H'19'               CENTURY BEYOND THE TWENTIES
         BM    VCKRC04
         MH    15,=H'100'
         AR    14,15
         CVD   15,VDATDW               X'........0000CYYC'
         L     1,VDATDW+4              X'0000CYYC'
         SRL   1,4                     X'00000CYY'
         SLL   1,16                    X'0CYY0000'
         SLL   0,16                    X'DDDF0000'
         SRL   0,16                    X'0000DDDF'
         OR    0,1                     X'0CYYDDDF'
         B     VDAT040
*
VDAT020  DS    0H                      DATE = YYYY.DDD / YY.DDD / DD.MM
         CH    0,=H'3'                 .DDD ?
         BNE   VDAT022                 NO ...
         L     0,VDATDW+4              X'0000DDDF'
         LR    15,7                    YEAR IN BINARY  E.G. 1988
         CH    15,=H'99'               YEAR = YY ?
         BH    VDAT021                 NO ...
         AH    15,=H'1900'             YYYY
*
VDAT021  DS    0H
         CH    15,=H'1900'             YEAR LOWER THAN TIMER RANGE ?
         BL    VCKRC04                 YES ...
         SR    14,14
         D     14,=F'100'              R0=88, R1=19
         SH    15,=H'19'               GET CENTURY BEYOND THE TWENTIES
         BM    VCKRC04
         MH    15,=H'100'
         AR    14,15
         CVD   14,VDATDW               X'........0000CYYC'
         L     1,VDATDW+4              X'0000CYYC'
         SRL   1,4                     X'00000CYY'
         SLL   1,16                    X'0CYY0000'
         OR    0,1                     X'0CYYDDDF'
         B     VDAT040
VDAT022  DS    0H
         SR    5,5
         IC    5,$TCQYEAR              GET CURRENT YEAR
*
VDAT030  DS    0H                      DATE = DD.MM.YYYY /DD.MM.YY
         CH    0,=H'3'                 YYYY / YY ?
         BE    VCKRC04                 NO ...
*
         CH    5,=H'99'                YEAR = YY ?
         BH    VDAT031                 NO ...
         AH    5,=H'1900'              YYYY
*
VDAT031  DS    0H
         CH    5,=H'1900'              YEAR LOWER THAN TIMER RANGE ?
         BL    VCKRC04                 YES ...
         LR    1,5
         BAL   14,VDATLEAP
*
         CH    6,=H'12'                MONTH WITHIN RANGE ?
         BH    VCKRC04                 NO ...
*
         LR    1,6                     GET MONTH
         BCTR  1,0
         SLL   1,1                     INDEX = MONTH * 2
         LA    15,VDATDAYM
         CH    7,0(1,15)               DAY OF MONTH WITHIN RANGE ?
         BH    VCKRC04                 NO ...
*
         SR    1,1                     SET INDEX INTO VDATDAYM
         BCT   6,VDAT032
         B     VDAT033                 JANUARY ?
VDAT032  DS    0H
         AH    7,0(1,15)               ACCUMULATE DAYS OF YEAR
         LA    1,2(,1)                 INCREASE INDEX
         BCT   6,VDAT032
*
VDAT033  DS    0H
         CVD   7,VDATDW                X'........0000DDDC'
         L     0,VDATDW+4              X'0000DDDC'
*
         LR    15,5                    YEAR IN BINARY  E.G. 1988
         SR    14,14
         D     14,=F'100'              R0=88, R1=19
         SH    15,=H'19'               GET CENTURY BEYOND THE TWENTIES
         MH    15,=H'100'
         AR    14,15
         CVD   14,VDATDW               X'........0000CYYC'
         L     1,VDATDW+4              X'0000CYYC'
         SRL   1,4                     X'00000CYY'
         SLL   1,16                    X'0CYY0000'
         IC    1,=X'0F'                X'0CYY000F'
         OR    0,1                     X'0CYYDDDF'
         B     VDAT050
*
VDAT040  DS    0H
         LR    5,0                     SAVE X'0CYYDDDF'
         SRL   1,8                     X'000CYYDD'
         IC    1,=X'F0'                X'000CYYF0'
         SRL   1,4                     X'0000CYYF'
         XC    VDATDW,VDATDW
         ST    1,VDATDW+4              X'........0000CYYF'
         CVB   1,VDATDW                GET YEAR(CYY) IN BINARY
         SR    0,0
         D     0,=F'100'
         AH    1,=H'19'
         BM    VCKRC04
         MH    1,=H'100'
         AR    1,0                     GET YEAR IN BINARY
         BAL   14,VDATLEAP
         LR    0,5                     RESTORE X'0CYYDDDF'
*
VDAT050  DS    0H
         CLM   0,B'0011',VDATDAYY      > MAX DAYS FOR CURRENT YEAR ?
         BH    VCKRC04                 YES ...
*
         TM    VDATFLG,VDATRNG         VERIFY FOR END DATE ?
         BO    VDAT051                 YES ...
         ST    0,$TCEDAT1              START DATE
         B     VCKRC00
VDAT051  DS    0H
         CL    0,$TCEDAT1              START DATE < END DATE ?
         BNH   VCKRC04                 NO ...
         ST    0,$TCEDAT2              END DATE
         B     VCKRC00
*
*
VDATLEAP DS    0H
         LR    2,1                     SAVE YEAR (BIN)
         LR    1,2                     GET YEAR (BIN)
         SLR   0,0
         D     0,=F'4'                 MOD(JAHR,4)=0 ?
         LTR   0,0                     LEAP YEAR ?
         BNZ   VDATNLY                 NO ...
         LR    1,2
         SLR   0,0
         D     0,=F'100'               MOD(JAHR,100)=0 ?
         LTR   0,0                     LEAP YEAR ?
         BNZ   VDATLY                  YES ...
         LR    1,2
         SLR   0,0
         D     0,=F'400'               MOD(JAHR,400)=0 ?
         LTR   0,0                     LEAP YEAR ?
         BNZ   VDATNLY                 NO ...
VDATLY   DS    0H                      LEAP YEAR
         MVC   VDATDAYM+2(2),=H'29'    DAYS OF FEBRUARY IN LEAP YEARS
         MVC   VDATDAYY,=X'366F'       DAYS IN LEAP YEAR
         BR    14
VDATNLY  DS    0H                      NO LEAP YEAR
         MVC   VDATDAYM+2(2),=H'28'    DAYS OF FEBRUARY
         MVC   VDATDAYY,=X'365F'       DAYS IN YEAR
         BR    14
*
*
VDATNUM  DS    0H                      CHECK FOR NUMERICS
         LA    0,2                     MAX LENGTH FOR VALUE WITH DLM
         LA    1,VDATNUM1
         B     VDATNUM1
VDATDLM2 DS    0H                      CHECK FOR NUMERICS & DELIMITER
         LA    0,2                     MAX LENGTH FOR VALUE WITH DLM
         LA    1,VDATDLM1
         B     VDATDLM1
VDATDLM4 DS    0H                      CHECK FOR NUMERICS & DELIMITER
         LA    0,4                     MAX LENGTH FOR VALUE WITH DLM
         LA    1,VDATDLM1
VDATDLM1 DS    0H
         CLI   0(3),C'.'               VALID DELIMITER ?
         BNE   VDATNUM1                YES ...
         BCTR  4,0
         B     VDATND10
VDATNUM1 DS    0H
         CLI   0(3),C'0'               VALID CHARACTER ?
         BL    VCKRC04                 NO ...
         CLI   0(3),C'9'               VALID CHARACTER ?
         BH    VCKRC04                 NO ...
         LA    3,1(3)                  VERIFY NEXT POSITION
         BCTR  4,1
         LR    0,15                    MAX LENGTH FOR VALUE WITHOUT DLM
*
VDATND10 DS    0H
         LR    1,2
         SR    2,3                     GET LENGTH OF VALUE
         LPR   2,2                     IS ZERO ?
         BZ    VCKRC04                 YES ...
         CR    2,0                     LENGTH EXCEEDS LIMIT ?
         BH    VCKRC04                 YES ...
         LR    0,2                     RETURN LENGTH OF VALUE
         BCTR  2,0
         EX    2,VDATPACK              UNPACK
         CVB   15,VDATDW               AND CONVERT TO BINARY
         LTR   15,15                   VALUE IS ZERO ?
         BZ    VCKRC04                 YES ...
         LA    3,1(3)
         LR    2,3
         LTR   4,4
         BR    14
*
         DROP  8,9,11
         SPACE 3
VDATDW   DS    D
VDATPACK PACK  VDATDW,0(0,1)
VDATFLG  DS    X
VDATRNG  EQU   X'01'                   VERIFYING RANGE VALUE
VDATDAYY DC    P'365'                  DAYS IN YEAR
VDATDAYM DC    H'31,0,31,30,31,30,31,31,30,31,30,31'
A$TCQH   DS    A
         SPACE 3
         LTORG
         SPACE 3
         DROP  10
*
*
         SPACE 5
VCKTIME  DS    0H
         SAVE  (14,12),,CTLTCMD-VCKTIME
         USING VCKTIME,15
         MVI   VTIMFLG,X'00'           CLEAR FLAG
         B     VCKTIM
         SPACE 2
VCKTIME1 DS    0H
         SAVE  (14,12),,CTLTCMD-VCKTIME1
         USING VCKTIME1,15
         MVI   VTIMFLG,VTIMRNG         SET FLAG
         DROP  15
VCKTIM   DS    0H
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9
         L     3,PDEADDR
         LH    4,PDELEN
*
         SR    7,7                     HH
         SR    6,6                     MM
         SR    5,5                     SS
*
         LR    2,3                     START OF SUBPARAMETER
         LA    15,6
         BAL   14,VTIMDLM
         LR    7,15                    GET HH / HHMMSS
         BZ    VTIM010
         LA    15,2
         BAL   14,VTIMDLM
         LR    6,15                    GET MM
         BZ    VTIM020
         LA    15,2
         BAL   14,VTIMNUM
         LR    5,15                    GET SS
         B     VTIM020
*
VTIM010  DS    0H
         LH    15,PDELEN
         SLL   15,2                    LENGTH*4
         B     *+4(15)
         B     VTIM020                 LENGTH=1
         B     VTIM020                 LENGTH=2
         B     VTIM0134                LENGTH=3
         B     VTIM0134                LENGTH=4
         B     VTIM0156                LENGTH=5
         B     VTIM0156                LENGTH=6
VTIM0134 DS    0H
         L     0,VTIMDW+4
         LR    1,0                     X'00 0H HM MF'
         SLL   1,12                    X'HH MM F0 00'
         SRL   1,20                    X'00 00 0H HM'
         ST    1,VTIMDW+4
         OI    VTIMDW+7,X'0F'
         CVB   7,VTIMDW
*
         LR    1,0                     X'00 0H HM MF'
         SLL   1,20                    X'MM F0 00 00'
         SRL   1,20                    X'00 00 0M MF'
         ST    1,VTIMDW+4
         CVB   6,VTIMDW
         B     VTIM020
*
VTIM0156 DS    0H
         L     0,VTIMDW+4
         LR    1,0                     X'0H HM MS SF'
         SLL   1,4                     X'HH MM SS F0'
         SRL   1,20                    X'00 00 0H HM'
         ST    1,VTIMDW+4
         OI    VTIMDW+7,X'0F'
         CVB   7,VTIMDW
*
         LR    1,0                     X'0H HM MS SF'
         SLL   1,12                    X'MM SS F0 00'
         SRL   1,20                    X'00 00 0M MS'
         ST    1,VTIMDW+4
         OI    VTIMDW+7,X'0F'
         CVB   6,VTIMDW
*
         LR    1,0                     X'0H HM MS SF'
         SLL   1,20                    X'SS F0 00 00'
         SRL   1,20                    X'00 00 0S SF'
         ST    1,VTIMDW+4
         CVB   5,VTIMDW
*
VTIM020  DS    0H
         CH    7,=H'24'                LESS THEN HOURS A DAY ?
         BH    VCKRC04                 NO ...
         CH    6,=H'60'                LESS THEN MINUTES AN HOUR ?
         BNL   VCKRC04                 NO ...
         CH    5,=H'60'                LESS THEN SECONDS A MINUTE ?
         BL    VTIM021                 YES ...
         LTR   6,6                     VALUE WITHOUT MINUTES ?
         BNZ   VCKRC04                 NO ...
*
VTIM021  DS    0H
         MH    7,=H'3600'              GET HH IN SECONDS
         MH    6,=H'60'                GET MM IN SECONDS
         AR    5,7
         AR    5,6
         C     5,=F'86400'             MORE THEN SECONDS A DAY ?
         BH    VCKRC04                 YES ...
         MH    5,=H'100'               TIME IN HUNDREDTHS OF SECS
*
         TM    VTIMFLG,VTIMRNG         VERIFY FOR END TIME ?
         BO    VTIM030                 YES ...
         ST    5,$TCETIM1        START TIME IN HSECONDS AFTER MIDNIGHT
         B     VCKRC00
VTIM030  DS    0H
         ST    5,$TCETIM2          END TIME IN HSECONDS AFTER MIDNIGHT
         B     VCKRC00
*
VTIMNUM  DS    0H                      CHECK FOR NUMERICS
         LA    0,2                     SET LENGTH FOR VALUE WITH DLM
         LA    1,VTIMNUM1
         B     VTIMNUM1
VTIMDLM  DS    0H                      CHECK FOR NUMERICS & DELIMITER
         LA    0,2                     SET LENGTH FOR VALUE WITH DLM
         LA    1,VTIMDLM1
VTIMDLM1 DS    0H
         CLI   0(3),C':'               VALID DELIMITER ?
         BE    VTIMDLM2                YES ...
         CLI   0(3),C'.'               VALID DELIMITER ?
         BE    VTIMDLM2                YES ...
         B     VTIMNUM1
VTIMDLM2 DS    0H
         BCTR  4,0
         B     VTIMND10
VTIMNUM1 DS    0H
         CLI   0(3),C'0'               VALID CHARACTER ?
         BL    VCKRC04                 NO ...
         CLI   0(3),C'9'               VALID CHARACTER ?
         BH    VCKRC04                 NO ...
         LA    3,1(3)                  VERIFY NEXT POSITION
         BCTR  4,1
         LR    0,15                    SET LENGTH FOR VALUE WITHOUT DLM
*
VTIMND10 DS    0H
         LR    1,2
         SR    2,3                     GET LENGTH OF VALUE
         LPR   2,2                     IS ZERO ?
         BZ    VCKRC04                 YES ...
         CR    2,0                     LENGTH EXCEEDS LIMIT ?
         BH    VCKRC04                 YES ...
         BCTR  2,0
         EX    2,VTIMPACK              UNPACK
         CVB   15,VTIMDW               AND CONVERT TO BINARY
         LA    3,1(3)
         LR    2,3
         LTR   4,4
         BR    14
*
         DROP  8,9
         SPACE 3
VTIMDW   DS    D
VTIMPACK PACK  VTIMDW,0(0,1)
VTIMFLG  DS    X
VTIMRNG  EQU   X'01'                   VERIFYING RANGE VALUE
         SPACE 3
         DROP  10
         SPACE 5
VCKINTV  DS    0H
         SAVE  (14,12),,CTLTCMD-VCKINTV
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9                 POINT TO $TCQE PROTOTYPE
         L     3,PDEADDR
         LH    4,PDELEN
*
         SR    7,7
         BCTR  7,0                     HH
         LR    6,7                     MM
         LR    5,7                     SS
*
         LR    2,3                     START OF SUBPARAMETER
         LA    15,5
         BAL   14,VINTDLM
         LR    7,15                    GET HH
         BZ    VINT010
         LA    15,2
         BAL   14,VINTDLM
         LR    6,15                    GET MM
         BZ    VINT010
         LA    15,2
         BAL   14,VINTNUM
         LR    5,15                    GET SS
*
VINT010  DS    0H
         LA    0,2
VINT011  DS    0H
         LTR   5,5
         BNM   VINT012
         LR    5,6
         LR    6,7
         SR    7,7
         BCT   0,VINT011
VINT012  DS    0H
         CH    7,=H'24'                MORE THEN HOURS A DAY ?
         BH    VCKRC04                 YES ...
         CH    6,=H'60'                LESS THEN MINUTES AN HOUR ?
         BNL   VCKRC04                 NO ...
         CH    5,=H'60'                LESS THEN SECONDS A MINUTE ?
         BL    VINT013                 YES ...
         LTR   6,6                     VALUE WITHOUT MINUTES ?
         BNZ   VCKRC04                 NO ...
*
VINT013  DS    0H
         MH    7,=H'3600'              GET HH IN SECONDS
         MH    6,=H'60'                GET MM IN SECONDS
         AR    5,7
         AR    5,6
         BZ    VCKRC04                 BAD IF ZERO
         C     5,=F'86400'             MORE THEN SECONDS A DAY ?
         BH    VCKRC04                 YES ...
         MH    5,=H'100'               INTERVAL IN HUNDREDTHS OF SECS
*
         ST    5,$TCEINTV
         B     VCKRC00
*
VINTNUM  DS    0H                      CHECK FOR NUMERICS
         LA    0,2                     MAX LENGTH FOR VALUE WITH DLM
         LA    1,VINTNUM1
         B     VINTNUM1
VINTDLM  DS    0H                      CHECK FOR NUMERICS & DELIMITER
         LA    0,2                     MAX LENGTH FOR VALUE WITH DLM
         LA    1,VINTDLM1
VINTDLM1 DS    0H
         CLI   0(3),C':'               VALID DELIMITER ?
         BE    VINTDLM2                YES ...
         CLI   0(3),C'.'               VALID DELIMITER ?
         BE    VINTDLM2                YES ...
         B     VINTNUM1
VINTDLM2 DS    0H
         BCTR  4,0
         B     VINTND10
VINTNUM1 DS    0H
         CLI   0(3),C'0'               VALID CHARACTER ?
         BL    VCKRC04                 NO ...
         CLI   0(3),C'9'               VALID CHARACTER ?
         BH    VCKRC04                 NO ...
         LA    3,1(3)                  VERIFY NEXT POSITION
         BCTR  4,1
         LR    0,15                    MAX LENGTH FOR VALUE WITHOUT DLM
*
VINTND10 DS    0H
         LR    1,2
         SR    2,3                     GET LENGTH OF VALUE
         LPR   2,2                     IS ZERO ?
         BZ    VCKRC04                 YES ...
         CR    2,0                     LENGTH EXCEEDS LIMIT ?
         BH    VCKRC04                 YES ...
         BCTR  2,0
         EX    2,VINTPACK              UNPACK
         CVB   15,VINTDW               AND CONVERT TO BINARY
         LA    3,1(3)
         LR    2,3
         LTR   4,4
         BR    14
*
         DROP  8,9
         SPACE 3
VINTDW   DS    D
VINTPACK PACK  VINTDW,0(0,1)
         SPACE 3
         DROP  10
         SPACE 5
VCKDAY   DS    0H
         SAVE  (14,12),,CTLTCMD-VCKDAY
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                 GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9
         L     3,PDEADDR
         LH    4,PDELEN
         BCTR  4,0
         EX    4,VDAYPACK              UNPACK
         CVB   11,VDAYDW               AND CONVERT TO BINARY
         CH    11,=H'31'               VALUE IN VALID RANGE ?
         BH    VCKRC04                 NO ...
         BCTR  11,0
         LA    1,128                   X'......80'
         SLL   1,24                    X'80000000'
         SRL   1,0(11)                 SHIFT BIT FOR SPECIFIED DAY
         TM    PDERNGF,PRESENT         RANGE VALUE SPECIFIED ?
         BNO   VDAY010                 NO ...
         SR    1,1
         BCTR  1,0                     X'FFFFFFFF'
         SRL   1,0(11)                 SET ALL BITS LEFT OF DAY BIT
         L     3,PDERNGA
         LH    4,PDERNGL
         BCTR  4,0
         EX    4,VDAYPACK              UNPACK
         CVB   12,VDAYDW               AND CONVERT TO BINARY
         CH    12,=H'31'               VALUE IN VALID RANGE ?
         BH    VCKRC04                 NO ...
         BCTR  12,0
         CR    11,12                   FIRST < SECOND ?
         BNL   VCKRC04                 NO ...
         LA    11,31
         SR    11,12
         SR    2,2
         BCTR  2,0                     X'FFFFFFFF'
         SLL   2,0(11)                 CLEAR ALL BITS LEFT OF DAY BIT
         NR    1,2
VDAY010  DS    0H
         O     1,$TCEDAYM              GET BITS ALREADY ON
         ST    1,$TCEDAYM              SET BITS FOR (RANGE OF) DAY(S)
         B     VCKRC00
         DROP  8,9
         SPACE 3
VDAYDW   DS    D
VDAYPACK PACK  VDAYDW,0(0,3)
         SPACE 3
         DROP  10
         SPACE 5
VCKMONTH DS    0H
         SAVE  (14,12),,CTLTCMD-VCKMONTH
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                 GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9
         L     3,PDEADDR
         LH    4,PDELEN
         BAL   14,VMON100
         LR    11,15
         BCTR  11,0
         LA    5,X'80'                 X'......80'
         SLL   5,8                     X'....8000'
         SRL   5,0(11)                 SHIFT BIT FOR SPECIFIED MONTH
         TM    PDERNGF,PRESENT         RANGE VALUE SPECIFIED ?
         BNO   VMON010                 NO ...
         SR    5,5
         BCTR  5,0                     X'FFFFFFFF'
         SLL   5,16                    X'FFFF0000'
         SRL   5,16                    X'0000FFFF'
         SRL   5,0(11)                 SET ALL BITS LEFT OF MONTH BIT
         L     3,PDERNGA
         LH    4,PDERNGL
         BAL   14,VMON100
         LR    12,15
         BCTR  12,0
         CR    11,12                   FIRST < SECOND ?
         BNL   VCKRC04                 NO ...
         LA    11,15
         SR    11,12
         SR    6,6
         BCTR  6,0                     X'FFFFFFFF'
         SLL   6,0(11)                 CLEAR ALL BITS LEFT OF MONTH BIT
         NR    5,6
VMON010  DS    0H
         LH    0,$TCEMNTH              GET BITS ALREADY ON
         OR    5,0                     MERGE BITS
         STH   5,$TCEMNTH              SET BITS FOR (RANGE OF) MONTH(S)
         B     VCKRC00
*
VMON100  DS    0H
         CH    4,=H'3'
         BNE   VMON120
         LA    1,12
         LA    2,VMONTH
VMON110  DS    0H
         CLC   0(3,3),0(2)             VALID MONTH ?
         BE    VMON112                 YES ...
         LA    2,3(2)
         BCT   1,VMON110
         B     VCKRC04
VMON112  DS    0H
         LA    15,13
         SR    15,1
         BR    14
VMON120  DS    0H
         LR    1,3
         LR    2,4
VMON121  DS    0H
         CLI   0(3),C'0'               VALID CHARACTER ?
         BL    VCKRC04                 NO ...
         CLI   0(3),C'9'               VALID CHARACTER ?
         BH    VCKRC04                 NO ...
         LA    3,1(3)                  VERIFY NEXT POSITION
         BCT   4,VMON121
         BCTR  2,0
         EX    2,VMONPACK
         CVB   15,VMONDW
         CH    15,=H'12'               VALUE WITHIN RANGE ?
         BH    VCKRC04                 NO ...
         BR    14
         DROP  8,9
         SPACE 3
VMONDW   DS    D
VMONPACK PACK  VMONDW,0(0,1)
VMONTH   DS    0C
         DC    C'JAN'
         DC    C'FEB'
         DC    C'MAR'
         DC    C'APR'
         DC    C'MAY'
         DC    C'JUN'
         DC    C'JUL'
         DC    C'AUG'
         DC    C'SEP'
         DC    C'OCT'
         DC    C'NOV'
         DC    C'DEC'
         SPACE 3
         DROP  10
         SPACE 5
VCKYEAR  DS    0H
         SAVE  (14,12),,CTLTCMD-VCKYEAR
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                 GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9
*
         B     VCKRC00
*
         L     3,PDEADDR
         LH    4,PDELEN
         BCTR  4,0
         EX    4,VYEAPACK
         CVB   4,VYEADW
         CLC   PDELEN,=H'2'
         BH    VYEA010
         AH    4,=H'1900'
VYEA010  DS    0H
*...     ST    4,$TCEYEAR
         B     VCKRC00
         DROP  8,9
         SPACE 3
VYEADW   DS    D
VYEAPACK PACK  VYEADW,0(0,3)
         SPACE 3
         DROP  10
         SPACE 5
VCKCOUNT DS    0H
         SAVE  (14,12),,CTLTCMD-VCKCOUNT
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         USING $TCQE,9                 POINT TO $TCQE PROTOTYPE
         L     3,PDEADDR
         LH    4,PDELEN
         BCTR  4,0
         EX    4,VCOUPACK              UNPACK
         CVB   0,VCOUDW                AND CONVERT TO BINARY
         LTR   0,0
         BNZ   VCOU010
         BCTR  0,0                     SET COUNT = -1
VCOU010  DS    0H
         ST    0,$TCEINTC
         B     VCKRC00
         DROP  8,9
         SPACE 3
VCOUDW   DS    D
VCOUPACK PACK  VCOUDW,0(0,3)
         SPACE 3
         DROP  10
         SPACE 5
VCKLEVEL DS    0H
         SAVE  (14,12),,CTLTCMD-VCKLEVEL
         BALR  10,0
         USING *,10
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)
         USING PDE,8
         L     3,PDEADDR
         CLI   0(3),C'0'
         BL    VCKRC04
         CLI   0(3),C'4'
         BH    VCKRC04
         B     VCKRC00
         DROP  8,10
         SPACE 5
VCKRC00  DS    0H
*        THE PARAMETER IS VALID. NO ADITIONAL PROCESSING IS
*        PERFORMED ON THIS PARAMETER BY THE PARSE SERVICE ROUTINE.
*
         BALR  10,0
         USING *,10
         LA    15,0
         B     VCKR
         SPACE 3
VCKRC04  DS    0H
*        THE PARAMETER IS INVALID. THE PARSE SERVICE ROUTINE WRITES
*        AN ERROR MESSAGE AND PROMPT FOR A VALID PARAMETER.
*
         BALR  10,0
         USING *,10
         LA    15,4
         B     VCKR
         SPACE 3
VCKRC08  DS    0H
*        THE PARAMETER IS INVALID. THE VALIDITY CHECKING ROUTINE
*        HAS ISSUED AN ERROR MESSAGE; PARS PROMPTS FOR A VALID
*        PARAMETER.
*
         BALR  10,0
         USING *,10
         LA    15,8
         B     VCKR
         SPACE 3
VCKRC12  DS    0H
*        THE PARAMETER IS INVALID; SYNTAX CHECKING CANNOT CONTINUE.
*        THE PARSE SERVICE ROUTINE STOPS ALL FURTHER SYNTAX CHECKING
*        AND RETURNS TO THE CALLING ROUTINE.
*
         BALR  10,0
         USING *,10
         LA    15,12
VCKR     DS    0H
         RETURN (14,12),T,RC=(15)      RETURN TO IKJPARS
         DROP  10
*
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         PRINT ON,GEN
         $ECT
         $TCQ
*
PDE      DSECT   FOR OPERANDS DESCRIBED BY IKJIDENT
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)
PDELEN   DS    H                       L'PARAMETER
PDEFLAG  DS    X                       FLAG
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT
PDERSVD  DS    X                       RESERVED
PDECHAIN DS    A                       LIST CHAIN
         ORG   PDECHAIN
PDERNGA  DS    A                       A(POSITIONAL PARAMETER)
PDERNGL  DS    H                       L'PARAMETER
PDERNGF  DS    X                       FLAG
         DS    X                       RESERVED
         ORG
*
         IKJECT
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CTLTCMD
