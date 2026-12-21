//$SP0202B JOB (89N,B217),'K U L O V I T S',CLASS=Y                     00010003
//*            RESTART=BLD.G                                            00020003
//*                                                                     00030000
//ASMH     PROC IN=,OUT=,SYSTEM=IMSTEST,TEST=                           00040000
//A        EXEC PGM=IEV90,                                              00050000
//             PARM='OBJECT,NODECK,LIST,&TEST,NOXREF,SYSPARM(90)'       00060002
//SYSUT1   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00070000
//SYSUT2   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00080000
//SYSUT3   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00090000
//SYSPRINT DD  SYSOUT=*                                                 00100000
//SYSLIN   DD  DSN=$SP02.CMD.OBJ(&OUT),DISP=SHR                         00110000
//SYSIN    DD  DSN=$SP02.CMD.ASM(&IN),DISP=SHR                          00120000
//SYSLIB   DD  DSN=$SP02.CMD.ASM,DISP=SHR,DCB=BLKSIZE=23440             00130000
//         DD  DSN=SYS1.MACLIB,DISP=SHR                                 00140000
//         DD  DSN=SYS1.AMODGEN,DISP=SHR                                00150000
//         DD  DSN=&SYSTEM..GENLIBA,DISP=SHR                            00160000
//         DD  DSN=&SYSTEM..GENLIBB,DISP=SHR                            00170000
//         DD  DSN=DSNA.DSN220.DSNMACS,DISP=SHR                         00180000
// PEND                                                                 00190000
//*                                                                     00200000
//LINK     PROC SYSTEM=IMSTEST,TEST=                                    00210000
//L        EXEC PGM=IEWL,PARM='LET,LIST,XREF,&TEST'                     00220000
//SYSPRINT DD  SYSOUT=*                                                 00230000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(TRK,10)                                00240000
//SYSLMOD  DD  DSN=$SP02.ITS.LOAD,DISP=SHR                              00250000
//SYSLIB   DD  DSN=$SP02.CMD.LOAD,DISP=SHR                              00260000
//         DD  DSN=&SYSTEM..LOAD,DISP=SHR                               00270000
//         DD  DSN=&SYSTEM..RESLIB,DISP=SHR                             00280000
//LOAD     DD  DSN=&SYSTEM..LOAD,DISP=SHR                               00290000
//OBJECT   DD  DSN=$SP02.CMD.OBJ,DISP=SHR                               00300000
// PEND                                                                 00310000
//*                                                                     00320000
//CMDLOAD  PROC T=CMDAOF,U=TAPE                                         00330000
//*                                                                     00340000
//G        EXEC PGM=IEBGENER                                            00350000
//SYSIN    DD   DUMMY                                                   00360000
//SYSPRINT DD   SYSOUT=*                                                00370000
//SYSUT2   DD   DSN=CMD.UNLJCL,DISP=(,KEEP),                            00380000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00390000
//             LABEL=(1,SL,EXPDT=98001),                                00400000
//             DCB=(LRECL=80,BLKSIZE=3120,RECFM=FB)                     00410000
//*                                                                     00420000
//C        EXEC PGM=IEBCOPY                                             00430000
//SYSPRINT DD   SYSOUT=*                                                00440000
//*                                                                     00450000
//TAPCNTL  DD   DSN=CMD.LIB.CNTL.UNLOAD,DISP=(,KEEP),                   00460000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00470000
//             LABEL=(2,SL,EXPDT=98001)                                 00480000
//*                                                                     00490000
//TAPDATA  DD   DSN=CMD.LIB.DATA.UNLOAD,DISP=(,KEEP),                   00500000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00510000
//             LABEL=(3,SL,EXPDT=98001)                                 00520000
//*                                                                     00530000
//TAPASM   DD   DSN=CMD.LIB.ASM.UNLOAD,DISP=(,KEEP),                    00540000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00550000
//             LABEL=(4,SL,EXPDT=98001)                                 00560000
//*                                                                     00570000
//TAPOBJ   DD   DSN=CMD.LIB.OBJ.UNLOAD,DISP=(,KEEP),                    00580000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00590000
//             LABEL=(5,SL,EXPDT=98001)                                 00600000
//*                                                                     00610000
//TAPLOAD  DD   DSN=CMD.LIB.LOAD.UNLOAD,DISP=(,KEEP),                   00620000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00630000
//             LABEL=(6,SL,EXPDT=98001)                                 00640000
//*                                                                     00650000
//TAPHELP  DD   DSN=CMD.LIB.HELP.UNLOAD,DISP=(,KEEP),                   00660000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00670000
//             LABEL=(7,SL,EXPDT=98001)                                 00680000
//*                                                                     00690000
//TAPAOF   DD   DSN=CMD.AOF.CLIST.UNLOAD,DISP=(,KEEP),                  00700000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00710000
//             LABEL=(8,SL,EXPDT=98001)                                 00720000
//*                                                                     00730000
//TAPIMS   DD   DSN=CMD.IMS.CLIST.UNLOAD,DISP=(,KEEP),                  00740000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00750000
//             LABEL=(9,SL,EXPDT=98001)                                 00760000
//*                                                                     00770000
//TAPDFS   DD   DSN=CMD.DFS.CLIST.UNLOAD,DISP=(,KEEP),                  00780000
//             VOL=(,RETAIN,REF=*.G.SYSUT2),UNIT=&U,                    00790000
//             LABEL=(10,SL,EXPDT=98001)                                00800000
//*                                                                     00810000
//       PEND                                                           00820000
//*                                                                     00830000
//AAACOPYR EXEC ASMH,IN=AAACOPYR,OUT=AAACOPYR                           00840000
//CMD      EXEC ASMH,IN=CMD,OUT=CMD                                     00850000
//CMDBPAM  EXEC ASMH,IN=CMDBPAM,OUT=CMDBPAM                             00860000
//CMDCS    EXEC ASMH,IN=CMDCS,OUT=CMDCS                                 00870000
//CMDIX    EXEC ASMH,IN=CMDIX,OUT=CMDIX                                 00880000
//CMDMT    EXEC ASMH,IN=CMDMT,OUT=CMDMT                                 00890000
//CMDHD    EXEC ASMH,IN=CMDHD,OUT=CMDHD                                 00900000
//CMDTT    EXEC ASMH,IN=CMDTT,OUT=CMDTT                                 00910000
//CMDSS    EXEC ASMH,IN=CMDSS,OUT=CMDSS                                 00920000
//CMDSSM09 EXEC ASMH,IN=CMDSSM09,OUT=CMDSSM09                           00930000
//CMDMVS   EXEC ASMH,IN=CMDMVS,OUT=CMDMVS                               00940000
//CMDIMS   EXEC ASMH,IN=CMDIMS,OUT=CMDIMS                               00950000
//CMDV220  EXEC ASMH,IN=CMDIMSVS,OUT=CMDV220                            00960000
//CMDVPOOL EXEC ASMH,IN=CMDVPOOL,OUT=CMDVPOOL                           00970000
//CMDESTAE EXEC ASMH,IN=CMDESTAE,OUT=CMDESTAE                           00980000
//CTL      EXEC ASMH,IN=CTL,OUT=CTL                                     00990000
//CTLGROUP EXEC ASMH,IN=CTLGROUP,OUT=CTLGROUP                           01000000
//CTLINIT  EXEC ASMH,IN=CTLINIT,OUT=CTLINIT                             01010000
//CTLMASK  EXEC ASMH,IN=CTLMASK,OUT=CTLMASK                             01020000
//CTLPROF  EXEC ASMH,IN=CTLPROF,OUT=CTLPROF                             01030000
//CTLSTAT  EXEC ASMH,IN=CTLSTAT,OUT=CTLSTAT                             01040000
//CTLTIME  EXEC ASMH,IN=CTLTIME,OUT=CTLTIME                             01050000
//CTLTCMD  EXEC ASMH,IN=CTLTCMD,OUT=CTLTCMD                             01060000
//CTLCNTL  EXEC ASMH,IN=CTLCNTL,OUT=CTLCNTL                             01070000
//CTLSSR   EXEC ASMH,IN=CTLSSR,OUT=CTLSSR                               01080000
//CMDF     EXEC ASMH,IN=CMDF,OUT=CMDF                                   01090000
//DFSAOUE0 EXEC ASMH,IN=DFSAOUE0,OUT=DFSAOUE0                           01100000
//IGC0021D EXEC ASMH,IN=IGC0021D,OUT=IGC0021D                           01110000
//*                                                                     01120000
//LINK     EXEC LINK,COND=(0,NE)                                        01130000
//L.SYSLIN   DD  *                                                      01140000
 ORDER AAACOPYR,CMD                                                     01150000
 INCLUDE OBJECT(AAACOPYR)                                               01160000
 INCLUDE OBJECT(CMD)                                                    01170000
 IDENTIFY CMD('ITS/CMD --- VERSION 3.2.0   30/11/89')                   01180000
 INCLUDE OBJECT(CMDCS)                                                  01190000
 INCLUDE OBJECT(CMDBPAM)                                                01200000
 INCLUDE OBJECT(CMDVPOOL)                                               01210000
 INCLUDE OBJECT(CMDV220)       FOR IMS/VS 1.3  INCLUDE CMDV130          01220000
 INCLUDE OBJECT(CMDIMS)                                                 01230000
 INCLUDE LOAD(DFSCKWD0)      IMS/VS COMMAND KEYWORDS                    01240000
 INCLUDE OBJECT(CMDMVS)                                                 01250000
 INCLUDE OBJECT(CMDSS)                                                  01260000
 INCLUDE OBJECT(CMDTT)                                                  01270000
 INCLUDE OBJECT(CMDESTAE)                                               01280000
 INCLUDE OBJECT(CMDIX)                                                  01290000
 INCLUDE OBJECT(CMDHD)                                                  01300000
 INCLUDE OBJECT(CMDMT)                                                  01310000
 INCLUDE OBJECT(CTL)                                                    01320000
 INCLUDE OBJECT(CTLGROUP)                                               01330000
 INCLUDE OBJECT(CTLINIT)                                                01340000
 INCLUDE OBJECT(CTLMASK)                                                01350000
 INCLUDE OBJECT(CTLPROF)                                                01360000
 INCLUDE OBJECT(CTLSTAT)                                                01370000
 INCLUDE OBJECT(CTLTCMD)                                                01380000
 INCLUDE OBJECT(CTLTIME)                                                01390000
 INCLUDE OBJECT(CTLCNTL)                                                01400000
 INCLUDE OBJECT(CTLSSR)                                                 01410000
   ENTRY CMD                                                            01420000
    NAME CCC22(R)                                                       01430000
 ORDER AAACOPYR,CMDF                                                    01440000
 INCLUDE OBJECT(AAACOPYR)                                               01450000
 INCLUDE OBJECT(CMDF)                                                   01460000
 IDENTIFY CMDF('ITS/CMD --- VERSION 3.2.0   30/11/89')                  01470000
   ENTRY CMDF                                                           01480000
    NAME CMDF(R)                                                        01490000
 INCLUDE OBJECT(DFSAOUE0)                                               01500000
   ENTRY DFSAOUE0                                                       01510000
    NAME DFSAOUE0(R)                                                    01520000
 INCLUDE OBJECT(IGC0021D)                                               01530000
   ENTRY IGC0021D                                                       01540000
    NAME IGC0021D(R)                                                    01550000
//*                                                                     01560000
//*                                                                     01570000
//BLD    EXEC  CMDLOAD,T=CMDAOF,U=3480   U=3480  U=TAPE                 01580002
//*                                                                     01590000
//G.SYSUT1  DD  DSN=$SP02.CMD.CNTL(CMDUNLD),DISP=SHR                    01600000
//*                                                                     01610000
//C.CMDCNTL DD  DSN=$SP02.CMD.CNTL,DISP=SHR                             01620000
//C.CMDDATA DD  DSN=$SP02.CMD.DATA,DISP=SHR                             01630000
//C.CMDASM  DD  DSN=$SP02.CMD.ASM,DISP=SHR                              01640000
//C.CMDOBJ  DD  DSN=$SP02.CMD.OBJ,DISP=SHR                              01650000
//C.CMDLOAD DD  DSN=$SP02.CMD.LOAD,DISP=SHR                             01660000
//C.CMDHELP DD  DSN=$SP02.CMD.HELP,DISP=SHR                             01670000
//C.CMDAOF  DD  DSN=$SP02.CMD.CLIST,DISP=SHR                            01680000
//C.CMDIMS  DD  DSN=$SP02.CMD.CLIST,DISP=SHR                            01690000
//C.CMDDFS  DD  DSN=$SP02.CMD.CLIST,DISP=SHR                            01700000
//C.SYSIN   DD  *                                                       01710000
  COPY OUTDD=TAPCNTL,INDD=CMDCNTL                                       01720000
    SELECT M=(CMDJASM,CMDJLNK,CMDJSSIN)                                 01730000
    SELECT M=(CMDJPSB,CMDJACB,CMDJFMT)                                  01740000
    SELECT M=(CMDAOF,CMDF)                                              01750000
  COPY OUTDD=TAPDATA,INDD=CMDDATA                                       01760000
    SELECT M=(CMDSTGIN,IMSSEC)                                          01770000
    SELECT M=(PSBCMD,PSBCMDF)                                           01780000
  COPY OUTDD=TAPASM,INDD=CMDASM                                         01790000
    SELECT M=($IXPL,CMDIX,CMDHD,CMDIMSVS)                               01800000
    SELECT M=(ITFCMD)                                                   01810000
    SELECT M=(DFSAOUE0,IGC0021D)                                        01820000
  COPY OUTDD=TAPOBJ,INDD=CMDOBJ                                         01830000
    SELECT M=(CMD,CMDBPAM,CMDCS,CMDESTAE)                               01840000
    SELECT M=(CMDHD,CMDIMS,CMDV220,CMDIX,CMDMT,CMDMVS)                  01850000
    SELECT M=(CMDSS,CMDTT,CMDVPOOL)                                     01860000
    SELECT M=(CTL,CTLCNTL,CTLGROUP,CTLINIT,CTLMASK,CTLPROF)             01870000
    SELECT M=(CTLSSR,CTLSTAT,CTLTCMD,CTLTIME)                           01880000
    SELECT M=(CMDF)                                                     01890000
    SELECT M=(CMDSSM09)                                                 01900000
    SELECT M=(DFSAOUE0)                                                 01910000
    SELECT M=(IGC0021D)                                                 01920000
  COPY OUTDD=TAPLOAD,INDD=CMDLOAD                                       01930000
    SELECT M=(CMD)                                                      01940000
    SELECT M=(CMDF)                                                     01950000
    SELECT M=(ITS1AER)                                                  01960000
  COPY OUTDD=TAPHELP,INDD=CMDHELP                                       01970000
  COPY OUTDD=TAPAOF,INDD=CMDAOF                                         01980000
    SELECT M=($$AOI,$$CMD,$$END,$$INIT,$END,$INIT)                      01990000
    SELECT M=(GRPIMS,MSGIMS,PROFIMS,TCMDIMS,VARIMS)                     02000000
    SELECT M=(SETMSG)                                                   02010000
  COPY OUTDD=TAPIMS,INDD=CMDIMS                                         02020000
    SELECT M=(AG,DD,DEQ,DIS,EXCLUDE,HDCOPY,INCLUDE)                     02030000
    SELECT M=(INFO,RECON)                                               02040000
    SELECT M=(PFK01,PFK02,PFK03,PFK04,PFK05,PFK06)                      02050000
    SELECT M=(PFK07,PFK08,PFK09,PFK10,PFK11,PFK12)                      02060000
    SELECT M=(PFK13,PFK14,PFK15,PFK16,PFK17,PFK18)                      02070000
    SELECT M=(PFK19,PFK20,PFK21,PFK22,PFK23,PFK24)                      02080000
    SELECT M=(SET,SETEXCL,STARTBMP,STATUS)                              02090000
    SELECT M=(SYSVAR,TC,TRACE,TYPE)                                     02100000
    SELECT M=(VDELETE,VGET,VLIST,VPUT,VSAVE)                            02110000
  COPY OUTDD=TAPDFS,INDD=CMDDFS                                         02120000
    SELECT M=DFS3257I                                                   02130000
    SELECT M=DFS3499I                                                   02140000
    SELECT M=DFS3804I                                                   02150000
    SELECT M=DFS554A                                                    02160000
    SELECT M=DFS994I                                                    02170000
/*                                                                      02180002
//                                                                      02190002
