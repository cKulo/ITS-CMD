         MACRO
&LABEL   PCB   &PCB
&LABEL   L     3,&PCB.PTR
         AIF   ('&PCB'(1,2) EQ 'DB').DBUSING
         USING &PCB.PCB,3
         MEXIT
.DBUSING USING DBPCB,3
         MEND
*
CTLINIT  TITLE 'CTLINIT    *INIT COMMAND PROCESSOR'
CTLINIT  CSECT
         SAVE  (14,12),,CTLINIT-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         PRINT GEN
         LR    10,15
         USING CTLINIT,10
         LA    15,LSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
*
         ST    1,GFCPPLP               SAVE A(CPPL) FOR GNRLFAIL RTN
         LM    1,4,0(1)                PICK UP CPPL
         ST    1,PPLCBUF
         ST    2,PPLUPT
         ST    4,PPLECT
         USING ECT,4
         L     9,ECTUSER
         DROP  4
         USING $ECT,9
*
         XC    DFSISDBA,DFSISDBA
         XC    DFSISDCA,DFSISDCA
*
         CALL  CMDIMSVS,((9)),VL
         LTR   15,15                   IMS DEPENDENCIES RESOLVED ?
         BNZ   PARSCMD                 NO ...
         L     15,$ECT$DA
         USING $DA,15
         MVC   DFSISDBX+7(1),$DANSUFX  MOVE NUCLEUS SUFFIX
         MVC   DFSISDCX+7(1),$DANSUFX  MOVE NUCLEUS SUFFIX
         MVI   MODBLK+7,C'A'
         TM    $DAMFLG1,$DAOCMOD       MODBLKSA IS ACTIVE DDNAME ?
         BO    MODBLKSA                YES ...
         MVI   MODBLK+7,C'B'
         DROP  15
MODBLKSA DS    0H
         MVC   MODBLKS+(DCBDDNAM-IHADCB)(8),MODBLK
         OPEN  (MODBLKS,(INPUT),RESLIB,(INPUT))
*
TISDB    DS    0H
         TM    MODBLKS+(DCBOFLGS-IHADCB),DCBOFOPN
         BNO   TISDC
         LOAD  EPLOC=DFSISDBX,ERRET=TISDC,DCB=MODBLKS
         ST    0,DFSISDBA
*
TISDC    DS    0H
         TM    RESLIB+(DCBOFLGS-IHADCB),DCBOFOPN
         BNO   CLOSE
         LOAD  EPLOC=DFSISDCX,ERRET=CLOSE,DCB=RESLIB
         ST    0,DFSISDCA
*
CLOSE    CLOSE (MODBLKS,,RESLIB)
*
PARSCMD  DS    0H
*
         LA    15,255
         SLL   15,24
         ST    15,ANS                  PRESET ANS WITH X'FF000000'
*
         L     2,GFCPPLP               A(CPPL)
         L     3,$ECTCUPT
         L     15,$ECTVCS
         CALL  (15),((2),CTL,(3),CPNAME),VL
         LTR   15,15
         BNZ   RC12
*
         L     15,$ECTPCBL             A(PCB LIST)
         L     15,0(15)                A(IO PCB)
         LA    15,0(15)                REMOVE HIGHORDER
         ST    15,PCBPTRS
*
         LA    1,PPL
         L     15,$ECTPARS
         BALR  14,15                   BRANCH TO IKJPARS
*
         LTR   15,15
         BNZ   BADPARS
         L     8,ANS
         USING IKJPARMD,8
*
         XC    $ECTCTL,$ECTCTL         RESET CTL BLOCK FLAGS
*
         L     7,$ECTZVAR
         USING ZSNDSECT,7
*
AREA000  DS    0H
         LA    1,$ECTAREA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   AREA,DELETE
         BE    AREA010
         LA    1,DAREA
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTAREA             RETURNS A(FIRST $CBE)
         ST    0,$ECTAREC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    AREA010                 YES ...
         OI    $ECTCTL2,$ECTARE        SET FLAG
AREA010  DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#AREA
         $CALL ASV
*
DBD000   DS    0H
         LA    1,$ECTDBDA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   DBD,DELETE
         BE    DBD010
         LA    1,DDBD
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTDBDA             RETURNS A(FIRST $CBE)
         ST    0,$ECTDBDC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    DBD010                  YES ...
         OI    $ECTCTL2,$ECTDBD        SET FLAG
DBD010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#DBD
         $CALL ASV
*
DBS000   DS    0H
         LA    1,$ECTDATA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   DBS,DELETE
         BE    DBS010
         LA    1,DDBS
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTDATA             RETURNS A(FIRST $CBE)
         ST    0,$ECTDATC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    DBS010                  YES ...
         OI    $ECTCTL1,$ECTDAT        SET FLAG
DBS010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#DBS
         $CALL ASV
*
LINE000  DS    0H
         LA    1,$ECTLINA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   LINE,DELETE
         BE    LINE010
         LA    1,DLINE
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTLINA             RETURNS A(FIRST $CBE)
         ST    0,$ECTLINC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    LINE010                 YES ...
         OI    $ECTCTL3,$ECTLIN        SET FLAG
LINE010  DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#LINE
         $CALL ASV
*
LINK000  DS    0H
         LA    1,$ECTLNKA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   LINK,DELETE
         BE    LINK010
         LA    1,DLINK
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTLNKA             RETURNS A(FIRST $CBE)
         ST    0,$ECTLNKC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    LINK010                 YES ...
         OI    $ECTCTL3,$ECTLNK        SET FLAG
LINK010  DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#LINK
         $CALL ASV
*
LTERM000 DS    0H
         LA    1,$ECTLTEA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   LTERM,DELETE
         BE    LTERM010
         LA    1,DLTERM
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTLTEA             RETURNS A(FIRST $CBE)
         ST    0,$ECTLTEC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    LTERM010                YES ...
         OI    $ECTCTL3,$ECTLTE        SET FLAG
LTERM010 DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#LTERM
         $CALL ASV
*
MSN000   DS    0H
         LA    1,$ECTMSNA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   MSNAME,DELETE
         BE    MSN010
         LA    1,DMSNAME
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTMSNA             RETURNS A(FIRST $CBE)
         ST    0,$ECTMSNC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    MSN010                  YES ...
         OI    $ECTCTL3,$ECTMSN        SET FLAG
MSN010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#MSNAME
         $CALL ASV
*
NODE000  DS    0H
         LA    1,$ECTNODA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   NODE,DELETE
         BE    NODE010
         LA    1,DNODE
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTNODA             RETURNS A(FIRST $CBE)
         ST    0,$ECTNODC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    NODE010                 YES ...
         OI    $ECTCTL3,$ECTNOD        SET FLAG
NODE010  DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#NODE
         $CALL ASV
*
PGM000   DS    0H
         LA    1,$ECTPROA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   PGM,DELETE
         BE    PGM010
         LA    1,DPGM
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTPROA             RETURNS A(FIRST $CBE)
         ST    0,$ECTPROC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    PGM010                  YES ...
         OI    $ECTCTL1,$ECTPRO        SET FLAG
PGM010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#PGM
         $CALL ASV
*
PSB000   DS    0H
         LA    1,$ECTPSBA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   PSB,DELETE
         BE    PSB010
         LA    1,DPSB
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTPSBA             RETURNS A(FIRST $CBE)
         ST    0,$ECTPSBC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    PSB010                  YES ...
         OI    $ECTCTL2,$ECTPSB        SET FLAG
PSB010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#PSB
         $CALL ASV
*
RTC000   DS    0H
         LA    1,$ECTRTCA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   RTCODE,DELETE
         BE    RTC010
         LA    1,DRTCODE
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTRTCA             RETURNS A(FIRST $CBE)
         ST    0,$ECTRTCC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    RTC010                  YES ...
         OI    $ECTCTL2,$ECTRTC        SET FLAG
RTC010   DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#RTC
         $CALL ASV
*
TRAN000  DS    0H
         LA    1,$ECTTRAA              A($CBE ANCHOR)
         BAL   14,RELEASE              RELEASE OLD $CBE CHAIN
         SR    0,0
         CLC   TRAN,DELETE
         BE    TRAN010
         LA    1,DTRAN
         BAL   14,INITCBE              INIT CONTROL BLOCK ELEMENT
         ST    15,$ECTTRAA             RETURNS A(FIRST $CBE)
         ST    0,$ECTTRAC              TOTAL NUMBER OF ENTRIES
         LTR   0,0                     INITIALIZATION FAILED ?
         BZ    TRAN010                 YES ...
         OI    $ECTCTL1,$ECTTRA        SET FLAG
TRAN010  DS    0H
         BAL   14,CVC
         LA    1,0
         LA    2,Z#TRAN
         $CALL ASV
*
         B     RC00
*
BADPARS  DS    0H
         ST    15,GFRCODE
         XC    ECB,ECB
         LA    15,ECB
         ST    15,GFECBP
         LINK  EP=IKJEFF19,PARAM=GNRLFAIL
*
RC12     DS    0H
         LA    3,12
         B     RETURN
RC00     DS    0H
         LA    3,0
RETURN   DS    0H
         DELETE EPLOC=DFSISDBX
         DELETE EPLOC=DFSISDCX
         LA    1,ANS
         BAL   14,RELEASE
         LR    15,3
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
         EJECT
*---------------------------------------------------------------------*
*        BALR ROUTINES
*---------------------------------------------------------------------*
INITCBE  DS    0H                      INIT CONTROL BLOCK ELEMENT
         STM   1,14,SAVE114
*
         L     15,$ECTMTPL
         USING MTPLPTR,15
         ST    1,MTINSRT1              PREPARE PUTLINE MESSAGE
         MVI   MTLEN1,X'08'
         DROP  15
*
INIT0010 DS    0H
         L     2,DFSISDBA
         LTR   2,2
         BZ    INIT0020
         USING SDB,2
         L     3,SDBDMBN
         CLC   0(8,1),DDBS
         BE    INIT0100
         L     3,SDBPSBN
         CLC   0(8,1),DPGM
         BE    INIT0100
         L     3,SDBSMBN
         CLC   0(8,1),DTRAN
         BE    INIT0100
         SPACE 3
INIT0020 DS    0H
         L     2,DFSISDCA
         LTR   2,2
         BZ    INIT0200
         USING SDC,2
         L     3,SDCCNTN
         CLC   0(8,1),DLTERM
         BE    INIT0100
         L     3,SDCVTAM
         CLC   0(8,1),DNODE
         BNE   INIT0200
         SPACE 3
INIT0100 DS    0H
         LA    3,0(2,3)                ADD ADDRESS TO OFFSET
         LM    4,5,0(3)                GET ENTRIES AND L'ENTRY
         LA    6,8(3)                  START OF TABLE
*
         LR    0,4                     GET NUMBER OF TABLE ENTRIES
         MH    0,=AL2($CBEENTL)        MULTIPLY WITH LENGTH OF ENTRY
         AH    0,=AL2($CBE1ST-$CBE+8)  ADD LENGTH OF HEADER AND
         SRL   0,3                     ALIGN TO DOUBLEWORD
         SLL   0,3
         ICM   0,B'1000',=AL1($CBESUBP) SUBPOOL NUMBER
         GETMAIN R,LV=(0)              GET STORAGE FOR $CBE
         LR    8,1                     POINT TO NEW $CBE
         USING $CBE,8
         MVC   $CBENEXT,=X'FF000000'   SET $CBE HEADER
         MVI   $CBESBP,$CBESUBP
         STCM  0,B'0111',$CBELEN
         STH   4,$CBEECNT              SET $CBE ENTRY COUNT
         LA    7,$CBE1ST
         USING $CBENTRY,7
*
INIT0120 DS    0H
         LA    1,8                     MAX LENGTH
         LR    3,6
         LA    2,0(3)                  START OF NAME
INIT0123 DS    0H
         CLI   0(2),X'40'              IS BLANK ?
         BE    INIT0125                YES ...
INIT0124 DS    0H
         LA    2,1(2)                  NEXT BYTE
         BCT   1,INIT0123
INIT0125 DS    0H
         SR    2,3                     GET LENGTH OF NAME
         XC    $CBEFLG,$CBEFLG         SET FLAG
         STC   2,$CBENAML              SET LENGTH OF NAME
         MVC   $CBENAME,0(3)           MOVE NAME TO $CBE
         LA    7,$CBEENTL(7)           A(NEXT ENTRY)
         LA    6,0(5,6)                  A(NEXT ENTRY)
         BCT   4,INIT0120
         DROP  7
*
INIT0130 DS    0H
         SH    7,=AL2($CBEENTL)
         ST    7,$CBELAST              SET A(LAST ENTRY)
*
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'301I'
         LA    15,$CBEECNT
         ST    15,MTINSRT2
         MVI   MTLEN2,X'82'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
*
         LR    15,8
         LH    0,$CBEECNT              SET ENTRY COUNT
         B     INIT9999
*
INIT0200 DS    0H
         MVC   CMDDATA(4),=C'/DIS'
         MVC   CMDDATA+4(8),0(1)
         MVC   CMDDATA+12(4),=C'ALL.'
*
         MVC   FCBENEXT,=X'FF000000'
         XC    FCBEGETL,FCBEGETL
         XC    FCBEECNT,FCBEECNT
         LA    8,FCBE                  A(FIRST $CBE)
         USING $CBE,8
         SR    6,6                     FORCE GETMAIN FOR FIRST $CBE
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(CMD,(3),CMDAREA),VL,MF=(E,MFL),ID=1
         CLC   TPSC,=C'CC'
         BNE   DCERROR
*
INIT0205 PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(GCMD,(3),CMDAREA),VL,MF=(E,MFL),ID=2
         CLC   TPSC,=C'  '
         BE    INIT0210
         CLC   TPSC,=C'QD'
         BE    INIT0230
         B     DCERROR
*
INIT0210 DS    0H
         LA    15,FIDTAB               ADDR OF TABLE WITH GOOD FIDS
         LA    14,FIDS                 NUMBER OF ENTRIES
INIT0211 DS    0H
         CLC   CMDDATA(3),0(15)        GOOD FID ?
         BE    INIT0212                YES ...
         LA    15,4(15)                NEXT ENTRY IN TABLE
         BCT   14,INIT0211             IF NOT ...
         B     INIT0205                IGNORE THIS GCMD LINE
INIT0212 DS    0H
         SR    1,1
         IC    1,3(15)                 OFFSET OF NAME IN GCMD AREA
         LA    3,CMDDATA
         LA    3,0(1,3)                A(NAME)
         LTR   6,6
         BZ    INIT0215
         CH    6,=AL2($CBEEMAX)        CURRENT $CBE IS FULL ?
         BL    INIT0220                NO ...
         STH   6,$CBEECNT              SET $CBE ENTRY COUNT
         ST    7,$CBELAST              SET A(LAST ENTRY)
         L     15,FCBEECNT
         AR    15,6
         ST    15,FCBEECNT
INIT0215 DS    0H
         L     0,=A($CBELNTH)          LENGTH OF $CBE
         ICM   0,B'1000',=AL1($CBESUBP) SUBPOOL NUMBER
         LR    2,0
         GETMAIN R,LV=(0)              GET STORAGE FOR $CBE
         ST    1,0(8)                  CHAIN TO PREV $CBE
         LR    8,1                     POINT TO NEW $CBE
         MVC   $CBENEXT,=X'FF000000'   SET $CBE HEADER
         MVI   $CBESBP,$CBESUBP
         STCM  0,B'0111',$CBELEN
         LA    7,$CBE1ST
         USING $CBENTRY,7
         LA    6,1                     RESET ENTRY COUNT
         B     INIT0221
*
INIT0220 DS    0H
         LA    6,1(6)                  INCREMENT ENTRY COUNT
         LA    7,$CBEENTL(7)           A(NEXT ENTRY)
INIT0221 DS    0H
         LA    1,8                     MAX LENGTH
         LA    2,0(3)                  START OF NAME
INIT0222 DS    0H
         CLI   0(2),X'40'              LEADING BLANK ?
         BNE   INIT0224                NO ...
         LA    2,1(2)                  NEXT BYTE
         LR    3,2                     START OF FIELD
         BCT   1,INIT0222
         B     INIT0205                FIELD IS BLANK
INIT0223 DS    0H
         CLI   0(2),X'40'              IS BLANK ?
         BE    INIT0225                YES ...
INIT0224 DS    0H
         LA    2,1(2)                  NEXT BYTE
         BCT   1,INIT0223
INIT0225 DS    0H
         SR    2,3                     GET LENGTH OF NAME
         XC    $CBEFLG,$CBEFLG         SET FLAG
         STC   2,$CBENAML              SET LENGTH OF NAME
         MVC   $CBENAME,0(3)           MOVE NAME TO $CBE
         B     INIT0205
         DROP  7
*
INIT0230 DS    0H
         STH   6,$CBEECNT              SET $CBE ENTRY COUNT
         ST    7,$CBELAST              SET A(LAST ENTRY)
         L     15,FCBEECNT
         AR    15,6
         ST    15,FCBEECNT
*
         LTR   15,15
         BZ    INITFAIL
*
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'301I'
         LA    15,FCBEECNT
         ST    15,MTINSRT2
         MVI   MTLEN2,X'84'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
*
         L     15,FCBE
         L     0,FCBEECNT
*
INIT9999 DS    0H
         LM    1,14,SAVE114
         BR    14
*
DCERROR  DS    0H
         LA    4,2(14)
         LA    5,$ECT1OPT
         L     15,$ECTVAER
         CALL  ITS1AER,(TRXNAME,(4),(5),MFL),VL
         SPACE
INITFAIL DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'302E'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
*
         LA    1,FCBE
         BAL   14,RELEASE
*
         L     15,=X'FF000000'
         SR    0,0
*
         LM    1,14,SAVE114
         BR    14
         SPACE 3
RELEASE  DS    0H
         PUSH  PRINT
         PRINT ON,GEN
         ST    14,RELR14
         LR    2,1
         IKJRLSA (1)
         XC    0(8,2),0(2)
         MVI   0(2),X'FF'              SET TO X'FF000000'
         L     14,RELR14
         BR    14
         POP   PRINT
         SPACE 3
CVC      DS    0H                      CONVERT TO CHARACTER
         MVC   V,VM
         CVD   0,D
         OI    D+7,X'0F'
         LA    1,V+L'V-1
         EDMK  V,D
         LR    3,1                     A(VALUE)
         LA    4,V+L'V
         SR    4,1                     L'VALUE
         BR    14
         EJECT
*---------------------------------------------------------------------*
*        DECLARATIONS
*---------------------------------------------------------------------*
LSA      DC    18A(0)
SAVE114  DC    14A(0)
RELR14   DS    A
MFL      CALL  ,(,,,,,,,,,,,,,,,),MF=L
*
D        DS    D
V        DS    CL16
VM       DC    X'40202020202020202020202020202120'
*
INIT     DC    H'1'                    ....       /DBS
DELETE   DC    H'2'                    NO....     /NODBS
*
DFSISDBX DC    C'DFSISDB.'
DFSISDCX DC    C'DFSISDC.'
MODBLK   DC    C'MODBLKSX'
*
DFSISDBA DC    A(0)
DFSISDCA DC    A(0)
*
MODBLKS  DCB   DDNAME=MODBLKS,MACRF=(R),DSORG=PO
RESLIB   DCB   DDNAME=RESLIB,MACRF=(R),DSORG=PO
*
ECB      DC    F'0'
ANS      DC    F'0'
*
PCBPTRS  DS    0A
TPPTR    DC    A(0)
*
FCBE     DS    0A                      FIRST CONTROL BLOCK ELEMENT
FCBENEXT DS    A                       A(NEXT $CBE IN CHAIN)
FCBEGETL DS    A
FCBEECNT DS    F                       TOTAL ELEMENT COUNT
FCBELAST DS    A                       A(LAST NAME IN $CBE)
*
CMDAREA  DS    0A
CMDLL    DC    H'136'
CMDZZ    DC    H'0'
CMDDATA  DS    CL132
*
CMD      DC    C'CMD '
GCMD     DC    C'GCMD'
TRXNAME  DC    C'CTLINIT '
*
CPNAME   DC    CL8'INIT'
CTL      DC    C'CTL'
*
DAREA    DC    C' AREA   '
DDBD     DC    C' DBD    '
DDBS     DC    C' DBS    '
DLINE    DC    C' LINE   '
DLINK    DC    C' LINK   '
DLTERM   DC    C' LTERM  '
DMSNAME  DC    C' MSNAME '
DNODE    DC    C' NODE   '
DPGM     DC    C' PGM    '
DPSB     DC    C' PSB    '
DRTCODE  DC    C' RTCODE '
DTRAN    DC    C' TRAN   '
*
FIDTAB   DS    0C
         DC    C'D09',X'04'            AREA
         DC    C'D10',X'05'            AREA  ADS FORMAT
         DC    C'J01',X'04'            DBD
         DC    C'D01',X'04'            DBS DETAIL (FP SYSTEM)
         DC    C'D03',X'04'            DBS DETAIL (FP SYSTEM  MSDB)
         DC    C'D04',X'04'            DBS DETAIL (FP SYSTEM  DEDB)
         DC    C'D05',X'04'            DBS DETAIL (NON-FP SYSTEM)
         DC    C'L02',X'04'            LINE
         DC    C'K01',X'04'            LINK
         DC    C'F01',X'04'            LTERM
         DC    C'F02',X'04'            LTERM
         DC    C'E01',X'04'            MSNAME
         DC    C'N00',X'04'            NODE
         DC    C'P01',X'05'            PGM
         DC    C'B01',X'04'            PSB
         DC    C'R01',X'04'            RTCODE
         DC    C'T02',X'04'            TRAN
         DC    C'T03',X'04'            TRAN
FIDS     EQU   (*-FIDTAB)/4
*
IOPL     DS    0F                      I/O PARAMETER BLOCK
IOPLUPT  DS    A
IOPLECT  DS    A
IOPLECB  DS    A
IOPLIOPB DS    A
*
PPL      DS    0A
PPLUPT   DC    A(0)
PPLECT   DC    A(0)
PPLECB   DC    A(ECB)
PPLPCL   DC    A(PPLINIT)
PPLANS   DC    A(ANS)
PPLCBUF  DC    A(0)
PPLUWA   DC    A(0)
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
*     CMD   *INIT      AREA
*                      NOAREA
*
*                      DBD
*                      NODBD
*
*                      DBS
*                      NODBS
*
*                      LINE
*                      NOLINE
*
*                      LINK
*                      NOLINK
*
*                      LTERM
*                      NOLTERM
*
*                      MSNAME
*                      NOMSNAME
*
*                      NODE
*                      NONODE
*
*                      PGM
*                      NOPGM
*
*                      PSB
*                      NOPSB
*
*                      RTCODE
*                      NORTCODE
*
*                      TRAN
*                      NOTRAN
         EJECT
*---------------------------------------------------------------------*
*        IKJPARS PARAMETER LIST
*---------------------------------------------------------------------*
PPLINIT  IKJPARM
AREA     IKJKEYWD DEFAULT='AREA'
         IKJNAME 'AREA'
         IKJNAME 'NOAREA'
DBD      IKJKEYWD DEFAULT='DBD'
         IKJNAME 'DBD'
         IKJNAME 'NODBD'
DBS      IKJKEYWD DEFAULT='DBS'
         IKJNAME 'DBS',ALIAS='DATABASE'
         IKJNAME 'NODBS',ALIAS='NODATABASE'
LINE     IKJKEYWD DEFAULT='LINE'
         IKJNAME 'LINE'
         IKJNAME 'NOLINE'
LINK     IKJKEYWD DEFAULT='LINK'
         IKJNAME 'LINK'
         IKJNAME 'NOLINK'
LTERM    IKJKEYWD DEFAULT='LTERM'
         IKJNAME 'LTERM'
         IKJNAME 'NOLTERM'
MSNAME   IKJKEYWD DEFAULT='MSNAME'
         IKJNAME 'MSNAME'
         IKJNAME 'NOMSNAME'
NODE     IKJKEYWD DEFAULT='NODE'
         IKJNAME 'NODE'
         IKJNAME 'NONODE'
PGM      IKJKEYWD DEFAULT='PGM'
         IKJNAME 'PGM',ALIAS='PROGRAM'
         IKJNAME 'NOPGM',ALIAS='NOPROGRAM'
PSB      IKJKEYWD DEFAULT='PSB'
         IKJNAME 'PSB'
         IKJNAME 'NOPSB'
RTCODE   IKJKEYWD DEFAULT='RTCODE'
         IKJNAME 'RTCODE'
         IKJNAME 'NORTCODE'
TRAN     IKJKEYWD DEFAULT='TRAN'
         IKJNAME 'TRANSACTION'
         IKJNAME 'NOTRANSACTION'
*
         IKJENDP
         EJECT
*---------------------------------------------------------------------*
*        DSECTS
*---------------------------------------------------------------------*
         $ECT  DSECT=YES
*
         $CBE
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
SDC      DSECT
SDCCNTN  DS    A                       OFFSET OF CNT TABLE
SDCCVBN  DS    A                       OFFSET OF CVB TABLE
SDCCTBN  DS    A                       OFFSET OF CVB TABLE
SDCMASTC DS    A                       OFFSET OF CVB TABLE
SDCMASTT DS    A                       OFFSET OF CVB TABLE
SDCVTAM  DS    A                       OFFSET OF CVB TABLE
*
SDB      DSECT
SDBSMBN  DS    A                       OFFSET OF SMB TABLE
SDBDMBN  DS    A                       OFFSET OF SMB TABLE
SDBPSBN  DS    A                       OFFSET OF SMB TABLE
*
         IKJECT
*
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         $ZVARS DSECT=YES
         $SNTAB
         $DA
*
         DCBD  DSORG=PO,DEVD=DA
*
         END   CTLINIT
