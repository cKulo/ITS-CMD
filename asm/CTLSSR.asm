         MACRO
&LABEL   PCB   &PCB
&LABEL   L     3,&PCB.PTR
         AIF   ('&PCB'(1,2) EQ 'DB').DBUSING
         USING &PCB.PCB,3
         MEXIT
.DBUSING USING DBPCB,3
         MEND
CTLSSR   TITLE 'CTLSSR      DATABASE 2 SUBSYSTEM ROUTER'
CTLSSR   AMODE 24
CTLSSR   RMODE 24
CTLSSR   CSECT
         SAVE  (14,12),,CTLSSR-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15                   LOAD FIRST BASE REGISTER
         USING CTLSSR,10
         LA    15,LSA
         ST    15,8(13)                SAVE IN HSA
         ST    13,4(15)                SAVE IN LSA
         LR    13,15
*
         LR    8,1                     SAVE A(CPPL)
         USING CPPL,8
         SR    6,6
*
         XC    LIALI,LIALI
         XC    LIWLI,LIWLI
*
         L     9,CPPLECT               A(ECT)
         L     9,ECTUSER-ECT(9)        A(USER EXTENSION)
         USING $ECT,9
         LTR   9,9                     ECT EXTENSION SUPPLIED ?
         BZ    RC12                    YES ...
*
         L     15,$ECTPCBL             A(IMS PCBLIST)
         L     15,0(15)                A(IO PCB)
         LA    15,0(15)                REMOVE HIGHORDER
         ST    15,PCBPTRS
         LTR   15,15                   A(PCBLIST) SPECIFIED ?
         BZ    RC12                    YES ...
*
         L     7,CPPLCBUF
         USING $CBUF,7
         LA    1,CRSPL
         USING CSPL,1
         MVC   CSPLUPT,CPPLUPT
         MVC   CSPLECT,CPPLECT
         LA    0,TSECB
         ST    0,CSPLECB
         LA    0,NOSYNTAX
         ST    0,CSPLFLG
         LA    0,CRSOA
         ST    0,CSPLOA
         MVC   CSPLCBUF,CPPLCBUF
         DROP  1
*
         XC    TSECB,TSECB             CLEAR ECB
         XC    $CBUFO,$CBUFO
         L     15,$ECTSCAN
         LA    1,CRSPL
         BALR  14,15
*
         LTR   15,15
         BNZ   RC12
*
         LA    1,CRSPL
         USING CSPL,1
         L     1,CSPLOA
         USING CSOA,1
         TM    CSOAFLG,CSOAVWP         VALID WITH PARMS ?
         BNO   RC12                    NO ...
         LA    15,=CL8' '
         L     14,CSOACNM              A(COMMAND NAME)
         LH    1,CSOALNM               L'COMMAND NAME
         DROP  1
         BCTR  1,0
         EX    1,MVC
         LA    1,$CBUFDAT
         AH    1,$CBUFO
         MVC   CRC,0(1)                SAVE CRC OF DATABASE SUBSYSTEM
         XC    $CBUFO,$CBUFO
*
         MVC   CMDLL,=H'136'
         MVC   CMDZZ,=H'0'
         MVC   CMDDATA(16),=C'/DIS SUBSYS ALL.'
*
         PCB   TP
         L     15,$ECTVDLI
         CALL  (15),(CMD,(3),CMDAREA),VL,MF=(E,MFL),ID=1
         SPACE 3
         CLC   TPSC,=C'  '
         BE    CMDBB
CMDCC    CLC   TPSC,=C'CC'             COMMAND EXECUTED, SOME RESPONSE?
         BNE   CMDCD                   NO ...
         LA    2,CMDAREA
         USING V70,2
         CLC   V70FID,=C'V70'          CORRECT FID ?
         BE    CMDCC01                 YES ... SUBSYS HEADER
CMDBB    DS    0H
         XC    TSECB,TSECB             CLEAR ECB
         XC    2(2,2),2(2)             RESET OFFSET
         L     4,CPPLUPT
         L     5,CPPLECT
         L     15,$ECTPUTL
         PUTLINE PARM=PTPB,UPT=(4),ECT=(5),ECB=TSECB,MF=(E,IOPL),      X
               OUTPUT=((2),TERM,SINGLE,DATA),ENTRY=(15)
         B     RC12
         DROP  2
CMDCC01  DS    0H
         L     15,$ECTVDLI
         CALL  (15),(GCMD,(3),CMDAREA),VL,MF=(E,MFL),ID=2
         CLC   TPSC,=C'QD'             NO MORE RESPONSE SEGMENTS ?
         BE    CMDQD
         CLC   TPSC,=C'  '             GOOD STATUS CODE ?
         BNE   DCERROR                 NO ...
         LA    2,CMDAREA
         USING V00,2
         CLC   V00FID,=C'V00'          CORRECT FID ?
         BNE   CMDCC01                 NO ...
         CLC   V00CRC,CRC              SPECIFIED CRC ?
         BNE   CMDCC01                 NO ...
         MVC   SSID,V00SBSYS           MOVE SUBSYSTEM ID
         CLC   V00STAT(6),V00CONN      SUBSYSTEM IS CONNECTED ?
         BE    LOADDSN                 YES ...
         DROP  2
*
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'SSNC'        SUBSYSTEM NOT CONNECTED
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
*
CMDCD    CLC   TPSC,=C'CD'             COMMAND VIOLATES SECURITY ?
         BNE   DCERROR
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'CSEC'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
*
CMDQD    DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'SSNF'        SUBSYS NOT FOUND
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
*
LOADDSN  DS    0H                      LOAD THE CAF SERVICE MODULES
         LOAD  EP=DSNALI,ERRET=NODSN
         ST    0,LIALI
         LOAD  EP=DSNWLI2,ERRET=NODSN
         ST    0,LIWLI
*
         GETMAIN R,LV=RETLNG,LOC=ANY                                    00010000
         LR    6,1                                                      00030000
         LR    0,1                                                      00050000
         L     1,=A(RETLNG)                                             00060000
         LR    2,1                                                      00060000
         SR    14,14                                                    00070000
         SR    15,15                                                    00080000
         MVCL  0,14                                                     00090000
         ST    2,0(6)
*                                                                       00100000
         L     15,LIALI
         CALL  (15),(CONNECT,SSID,TECB,SECB,RIBPTR),VL
         LTR   15,15
         BNZ   CAFERROR
*
         XC    IFCA(IFCEND-IFCA),IFCA
         MVC   IFCALEN,=AL2(IFCEND-IFCA)
         MVC   IFCAID,=C'IFCA'
         MVC   IFCAOWNR,=C'CMD '
*
         L     15,LIWLI
         CALL  (15),(COMMAND,IFCA,(6),(7)),VL
         LTR   15,15
         BNZ   CAFERROR
*
         L     2,IFCABM                NUMBER OF BYTES MOVED
         LTR   2,2
         BZ    RC04
         LA    3,4(,6)                 FIRST RECORD
         SR    2,2
*
ECHO     DS    0H
         LH    0,0(,3)                 GET LL
         BCTR  0,0
         STH   0,0(,3)
         XC    TSECB,TSECB             CLEAR ECB
         L     4,CPPLUPT
         L     5,CPPLECT
         PUTLINE PARM=PTPB,UPT=(4),ECT=(5),ECB=TSECB,MF=(E,IOPL),      X
               OUTPUT=((3),TERM,SINGLE,DATA) ENTRY=(15)
         LH    1,0(,3)                 GET LENGTH OF RECORD
         LA    2,1(1,2)                ADD LENGTH OF RECORD
         LA    3,1(1,3)                POINT TO NEXT RECORD
         C     2,IFCABM                ALL RECORDS PROCESSED ?
         BL    ECHO                    NO ...
*
RC00     DS    0H
         LA    3,0
         B     RETURN
RC04     DS    0H
         LA    3,4
         B     RETURN
DCERROR  DS    0H
         LA    4,2(14)
         LA    5,$ECT1OPT
         L     15,$ECTVAER
         CALL  (15),(,(4),(5),MFL),VL
         B     RC12
NODSN    DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'NCAF'        CAF INTERFACE NOT FOUND
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
         B     RC12
CAFERROR DS    0H
         L     1,$ECTMTPL
         USING MTPLPTR,1
         MVC   MTMSGID,=C'BCAF'        CAF ERROR
         ST    15,CAFRET
         ST    0,CAFREAS
         LA    0,CAFRET
         ST    0,MTINSRT1
         MVI   MTLEN1,X'84'
         LA    0,CAFREAS
         ST    0,MTINSRT2
         MVI   MTLEN2,X'84'
         DROP  1
         L     15,$ECTEFF2
         BALR  14,15
RC12     DS    0H
         LA    3,12
*        B     RETURN
RETURN   DS    0H
         LTR   6,6
         BZ    NOCORE
         L     0,0(,6)                 LOAD LENGTH OF BUFFER            00010000
         FREEMAIN R,LV=(0),A=(6)                                        00020000
NOCORE   DS    0H
         L     15,LIALI
         LTR   15,15
         BZ    DELALI
         CALL  (15),(DISCON),VL
         LTR   15,15
         BZ    DELALI
         LR    3,15
DELALI   DS    0H
         L     0,LIALI
         LTR   0,0
         BZ    DELWLI
         DELETE EP=DSNALI
         XC    LIALI,LIALI
DELWLI   DS    0H
         L     0,LIWLI
         LTR   0,0
         BZ    SETRC
         DELETE EP=DSNWLI2
         XC    LIWLI,LIWLI
SETRC    DS    0H
         LR    15,3
*
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
*---------------------------------------------------------------------*
*              DECLARATIONS
*---------------------------------------------------------------------*
*
LSA      DS    18A
*
MVC      MVC   0(1,14),0(15)
*
PCBPTRS  DS    0A
TPPTR    DS    A
*
CAFRET   DS    F
CAFREAS  DS    F
*
MFL      CALL  ,(,,,,,,,,,,,,,,,),MF=L
V00CONN  DC    C'CONN ',X'15'
CMD      DC    C'CMD '
GCMD     DC    C'GCMD'
*
CMDAREA  DS    0H
CMDLL    DS    H
CMDZZ    DS    H
CMDDATA  DS    CL132
*
SECB     DS    A
TECB     DS    A
CRC      DC    C'-'
SSID     DC    C'DSNA'
RIBPTR   DS    A
LIALI    DS    A
LIWLI    DS    A
RETLNG   EQU   1024*64
OUTPUT   DC    H'44',H'0',CL40'-DISPLAY THREAD(*)'
CONNECT  DC    CL12'CONNECT'
COMMAND  DC    CL12'COMMAND'
DISCON   DC    CL12'DISCONNECT'
TSECB    DS    A
*                                                                       00200000
PTPB     PUTLINE MF=L
IOPL     DS    4F
CRSPL    DS    6F
CRSOA    DS    2F
NOSYNTAX DC    X'80000000'
*                                                                       00200000
         DSNDIFCA DSECT=NO
*                                                                       00200000
         LTORG
*
         DISPLAY TYPE=V
*                                                                       00200000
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
         $ECT
         $CBUF
*
         IKJECT
         IKJCPPL
         IKJCSPL
         IKJCSOA
         IKJEFFMT MTDSECT=YES
         $MTEQU
*
         END   CTLSSR
