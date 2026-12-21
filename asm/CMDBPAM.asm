CMDBPAM  CSECT
         USING CMDBPAM,10
         USING IHADCB,3
         SAVE  (14,12),,CMDBPAM-&SYSDATE-&SYSTIME-KULOVITS-CHRISTIAN
         LR    10,15
         LA    15,LSA
         ST    15,8(13)
         ST    13,4(15)
         LR    13,15
         LA    3,DCB
         L     9,4(1)                  SAVE SECOND PARAMETER
         L     1,0(1)                  R1 --> REQUESTED FUNKTION
         CLC   0(4,1),=C'OPEN'         IF OPEN REQUEST
         BE    OPEN                    THEN OPEN DATASET
         TM    DCB+48,DCBOFOPN         ELSE DCB MUST BE OPEN
         BNO   RC16                    IF NOT RETURN WITH RC=16
         TM    DCBDIR+48,DCBOFOPN      ELSE DCB MUST BE OPEN
         BNO   RC16                    IF NOT RETURN WITH RC=16
         CLC   0(4,1),=C'FIND'
         BE    FIND
         CLC   0(6,1),=C'READIR'
         BE    READIR
         CLC   0(4,1),=C'READ'
         BE    READ
         CLC   0(4,1),=C'NOTE'
         BE    NOTE
         CLC   0(5,1),=C'POINT'
         BE    POINT
         CLC   0(5,1),=C'CLOSE'
         BE    CLOSE
         B     RC20
*
OPEN     EQU   *
         TM    OPENFLG,X'80'           OPEN ALREADY REQUESTED ?
         BO    RC12                    YES ....
         OI    OPENFLG,X'80'           SET FLAG
         MVC   DCB+40(8),0(9)          MOVE DDNAME INTO DCBS
         MVC   DCBDIR+40(8),0(9)
         OPEN  (DCB,(INPUT),DCBDIR,(INPUT))
         TM    DCB+48,DCBOFOPN
         BNO   RC16
         TM    DCBDIR+48,DCBOFOPN
         BNO   RC16
         LH    0,DCBBLKSI              GET BLOCKSIZE FOR GETMAIN
         GETMAIN R,LV=(0)
         ST    1,BLOCK                 SAVE ADDRESS OF BLOCK
         GETMAIN R,LV=256              GET DIRECTORY BUFFER
         ST    1,DIRSAVE
         B     RC0
FIND     EQU   *
         LA    15,1                    PREPARE FOR BCT
         ST    15,#READREQ
         FIND  (3),(9),D               POINT TO SPECIFIED MEMBER
         AR    15,0                    ADD REASON TO RETURN CODE
         LTR   15,15
         BNZ   RETURN
         OI    FINDFLG,X'80'           INDICATE SUCCESSFULL FIND
         B     RETURN                  FINISHED
READ     EQU   *                       GET CURRENT NUMBER OF REQUESTED
         TM    FINDFLG,X'80'           SUCCESSFULL FIND ?
         BNO   RC8                     NO ....
         L     7,#READREQ                  RECORD OF THE CURRENT BLOCK
         BCT   7,DONTREAD              IF IT WAS THE LAST RECORD
DOREAD   L     11,BLOCK
         READ  DECB,SF,(3),(11)        THEN READ THE NEXT BLOCK
         ST    11,NEXTREC              ADDRESS OF FIRST BLOCK
         CHECK DECB                    I/O COMPLETED ?!
         LH    7,DCBBLKSI              BLOCKSIZE
         L     6,DECB+16               ADDR OF RESIDUAL COUNT IN CSW
         SH    7,14(6)                 SUBTRACT RES.COUNT FROM BLKSIZE
         XR    6,6                     DIVIDEND
         LH    1,DCBLRECL              DIVISOR
         DR    6,1                     DIVIDE:  R7=LRECL/BLKSIZE
DONTREAD ST    7,#READREQ              STORE NUMBER OF READ-REQUESTS
         L     15,NEXTREC              GET ADDR OF PREV REQESTED RECORD
         ST    15,0(9)                 RETURN ADDR OF REQESTED RECORD
         LH    14,DCBLRECL             GET LRECL
         LA    15,0(14,15)             POINT TO THE NEXT RECORD
         ST    15,NEXTREC
         B     RC0
EOM      NI    FINDFLG,X'7F'           RESET FINDFLG
         XC    0(4,9),0(9)             CLEAR PTR TO IOAREA
         B     RC4                     END OF MEMBER
READIR   EQU   *
         LA    3,DCBDIR
         TM    DIRFLG,X'80'            FIRST TIME HERE ?
         BO    CONTINUE                NO ....
         OI    DIRFLG,X'80'            SET FLAG
         L     4,DIRSAVE
READNEXT READ  DECBDIR,SF,DCBDIR,(4)   READ DIRECTORY BLOCK
         CHECK DECBDIR                 WAIT FOR COMPLETION
         LA    5,2(4)                  FIRST BYTE IN BLOCK
         LH    7,0(4)                  NUMBER OF USED BYTES IN BLOCK
         LA    7,0(4,7)                LAST BYTE IN BLOCK
         SH    7,=H'3'
NOTEMPTY MVC   0(8,9),0(5)             RETURN MEMBER NAME
         CLC   0(8,5),HEXFF            END OF DIRECTORY
         BE    LAST                    YES ....
         XR    6,6
         NI    11(5),X'1F'             RESET POINTER FLAGS
         IC    6,11(5)                 GET L'USERDATA IN HALFWORDS
         SLL   6,1                     GET L'USERDATA IN BYTES
         LA    6,12(6)                 ADJUST NEXT MEMBER
         STM   4,7,DIRSAVE             SAVE DATA
         B     RC0                     AND RETURN TO CALLER
CONTINUE LM    4,7,DIRSAVE
         BXLE  5,6,NOTEMPTY            IF BLOCK NOT EMPTY ....
         B     READNEXT                ELSE READ NEXT
LAST     POINT DCBDIR,TTR              POINT TO FIRST BLOCK
         NI    DIRFLG,X'7F'
         B     RC4                     END OF DIRECTORY LIST
NOTE     EQU   *
         NOTE  (3)                     GET CURRENT TTR
         ST    1,0(9)
         L     1,NEXTREC
         S     1,BLOCK                 OFFSET IN BLOCK
         STH   1,4(9)
         L     1,#READREQ
         STH   1,6(9)
         B     RC0
POINT    EQU   *
         POINT (3),0(9)                POINT TO REQUESTED TTR
         L     11,BLOCK
         READ  POINTECB,SF,(3),(11)
         CHECK POINTECB
         LH    1,4(9)
         LA    11,0(1,11)
         ST    11,NEXTREC
         LH    1,6(9)
         ST    1,#READREQ
         OI    FINDFLG,X'80'
         B     RC0
CLOSE    EQU   *
         NI    OPENFLG,X'7F'           RESET FLAG
         LH    0,DCBBLKSI
         L     2,BLOCK
         FREEMAIN R,A=(2),LV=(0)
         L     2,DIRSAVE
         FREEMAIN R,A=(2),LV=256
         CLOSE (DCB,,DCBDIR)
         B     RC0
*
RC0      LA    15,0
         B     RETURN
RC4      LA    15,4
         B     RETURN
RC8      LA    15,8
         B     RETURN
RC12     LA    15,12
         B     RETURN
RC16     LA    15,16
         B     RETURN
RC20     LA    15,20
*
RETURN   L     13,4(13)
         RETURN (14,12),T,RC=(15)
         DS    0F
LSA      DC    18F'0'                  SAVEAREA
BLOCK    DC    A(0)                    ADDRESS OF I/O-AREA
#READREQ DC    F'0'                    NUMBER OF PREVIOUS READ REQUESTS
NEXTREC  DC    A(0)                    ADDR OF THE NEXT RECORD IN BLOCK
DIRSAVE  DC    4F'0'
TTR      DC    X'00000100'
DIRFLG   DC    X'00'
FINDFLG  DC    X'00'
OPENFLG  DC    X'00'
HEXFF    DC    X'FFFFFFFFFFFFFFFF'
DCB      DCB   DDNAME=KULOVITS,MACRF=(R),EODAD=EOM,BUFNO=10,           X
               DSORG=PO
DCBDIR   DCB   DDNAME=KULOVITS,MACRF=(RP),BUFNO=5,                     X
               RECFM=F,LRECL=256,BLKSIZE=256,DSORG=PS
         DCBD  DEVD=DA,DSORG=PO
         END   CMDBPAM
