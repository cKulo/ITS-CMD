//$SP0202A JOB (89N,B217),'K U L O V I T S',CLASS=Y,REGION=4M,          00010039
//         RD=R                                                         00020043
//*                                                                     00030039
//ASMH     PROC IN=,OUT=,SYSTEM=IMSPROD,TEST=                           00040039
//ASM      EXEC PGM=IEV90,                                              00050039
//             PARM='OBJECT,NODECK,LIST,&TEST,NOXREF,SYSPARM(00)'       00060039
//SYSUT1   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00070039
//SYSUT2   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00080039
//SYSUT3   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00090039
//SYSPRINT DD  DSN=CMD.ESA.LIST(&OUT),DISP=SHR                          00100039
//SYSLIN   DD  DSN=CMD.ESA.OBJ(&OUT),DISP=SHR                           00110039
//SYSIN    DD  DSN=CMD.LIB.ASM(&IN),DISP=SHR                            00120039
//SYSLIB   DD  DSN=CMD.LIB.ASM,DISP=SHR,DCB=BLKSIZE=23440               00130039
//         DD  DSN=SYS1.MACLIB,DISP=SHR                                 00140039
//         DD  DSN=SYS1.AMODGEN,DISP=SHR                                00150039
//         DD  DSN=&SYSTEM..GENLIBA,DISP=SHR                            00160039
//         DD  DSN=&SYSTEM..GENLIBB,DISP=SHR                            00170039
//         DD  DSN=DSNA.DSN220.DSNMACS,DISP=SHR                         00180039
// PEND                                                                 00190039
//*                                                                     00200039
//LINK     PROC SYSTEM=IMSPROD,TEST=                                    00210039
//LINK     EXEC PGM=IEWL,PARM='LET,LIST,XREF,&TEST'                     00220039
//SYSPRINT DD  SYSOUT=*                                                 00230039
//SYSUT1   DD  UNIT=SYSDA,SPACE=(TRK,10)                                00240039
//SYSLMOD  DD  DSN=CMD.ESA.LOAD,DISP=SHR                                00250039
//SYSLIB   DD  DSN=CMD.ESA.LOAD,DISP=SHR                                00260039
//         DD  DSN=$SP02.ITS.LOAD,DISP=SHR                              00270039
//         DD  DSN=&SYSTEM..LOAD,DISP=SHR                               00280039
//         DD  DSN=&SYSTEM..RESLIB,DISP=SHR                             00290039
//OBJDSET  DD  DSN=&SYSTEM..OBJDSET,DISP=SHR                            00300039
//OBJECT   DD  DSN=CMD.ESA.OBJ,DISP=SHR                                 00310039
// PEND                                                                 00320039
//*                                                                     00330039
//*AAACOPYR EXEC ASMH,IN=AAACOPYR,OUT=AAACOPYR                          00340044
//*CMD      EXEC ASMH,IN=CMD,OUT=CMD                                    00350044
//*CMDBPAM  EXEC ASMH,IN=CMDBPAM,OUT=CMDBPAM                            00360044
//*CMDCS    EXEC ASMH,IN=CMDCS,OUT=CMDCS                                00370044
//*CMDIX    EXEC ASMH,IN=CMDIX,OUT=CMDIX                                00380044
//**CMDIX04  EXEC ASMH,IN=CMDIX04,OUT=CMDIX04                           00390040
//**CMDMT    EXEC ASMH,IN=CMDMT,OUT=CMDMT                               00400040
//*CMDMT    EXEC ASMH,IN=CMDMTPTV,OUT=CMDMTPTV                          00410044
//*CMDHD    EXEC ASMH,IN=CMDHD,OUT=CMDHD                                00420044
//*CMDTT    EXEC ASMH,IN=CMDTT,OUT=CMDTT                                00430044
//*CMDSS    EXEC ASMH,IN=CMDSS,OUT=CMDSS                                00440044
//CMDMVS   EXEC ASMH,IN=CMDMVS,OUT=CMDMVS                               00450039
//*CMDIMS   EXEC ASMH,IN=CMDIMS,OUT=CMDIMS                              00460044
//*CMDV310  EXEC ASMH,IN=CMDV310,OUT=CMDV310                            00470044
//*CMDVPOOL EXEC ASMH,IN=CMDVPOOL,OUT=CMDVPOOL                          00480044
//*CMDESTAE EXEC ASMH,IN=CMDESTAE,OUT=CMDESTAE                          00490044
//*CTL      EXEC ASMH,IN=CTL,OUT=CTL                                    00500044
//*CTLGROUP EXEC ASMH,IN=CTLGROUP,OUT=CTLGROUP                          00510044
//*CTLINIT  EXEC ASMH,IN=CTLINIT,OUT=CTLINIT                            00520044
//*CTLMASK  EXEC ASMH,IN=CTLMASK,OUT=CTLMASK                            00530044
//*CTLPROF  EXEC ASMH,IN=CTLPROF,OUT=CTLPROF                            00540044
//*CTLSTAT  EXEC ASMH,IN=CTLSTAT,OUT=CTLSTAT                            00550044
//*CTLTIME  EXEC ASMH,IN=CTLTIME,OUT=CTLTIME                            00560044
//*CTLTCMD  EXEC ASMH,IN=CTLTCMD,OUT=CTLTCMD                            00570044
//*CTLCNTL  EXEC ASMH,IN=CTLCNTL,OUT=CTLCNTL                            00580044
//*CTLSSR   EXEC ASMH,IN=CTLSSR,OUT=CTLSSR                              00590044
//*CMDSSM09 EXEC ASMH,IN=CMDSSM09,OUT=CMDSSM09                          00600044
//*CMDFA    EXEC ASMH,IN=CMDF,OUT=CMDF                                  00610044
//*                                                                     00620039
//L01      EXEC LINK,COND=(0,NE),SYSTEM=IMSTEST                         00630039
//SYSPRINT DD DSN=CMD.ESA.LINKLIST(CMD31),DISP=SHR                      00640039
//SYSLIN   DD  *                                                        00650039
 ORDER AAACOPYR,CMD                                                     00660039
 INCLUDE OBJECT(AAACOPYR)                                               00670039
 INCLUDE OBJECT(CMD)                                                    00680039
 IDENTIFY CMD('ITS/CMD --- VERSION 3.3.1   08/05/91')                   00690041
 INCLUDE OBJECT(CMDCS)                                                  00700039
 INCLUDE OBJECT(CMDBPAM)                                                00710039
 INCLUDE OBJECT(CMDVPOOL)                                               00720039
 INCLUDE OBJECT(CMDV310)       FOR IMS/VS 1.3  INCLUDE CMDV130          00730039
 INCLUDE OBJECT(CMDIMS)                                                 00740039
 INCLUDE OBJDSET(DFSCKWD0)                                              00750039
 INCLUDE OBJECT(CMDMVS)                                                 00760039
 INCLUDE OBJECT(CMDSS)                                                  00770039
 INCLUDE OBJECT(CMDTT)                                                  00780039
 INCLUDE OBJECT(CMDESTAE)                                               00790039
 INCLUDE OBJECT(CMDIX)         <==== CMDIX / CMDIX04                    00800039
 INCLUDE OBJECT(CMDHD)                                                  00810039
 INCLUDE OBJECT(CMDMTPTV)                                               00820039
 INCLUDE OBJECT(CTL)                                                    00830039
 INCLUDE OBJECT(CTLGROUP)                                               00840039
 INCLUDE OBJECT(CTLINIT)                                                00850039
 INCLUDE OBJECT(CTLMASK)                                                00860039
 INCLUDE OBJECT(CTLPROF)                                                00870039
 INCLUDE OBJECT(CTLSTAT)                                                00880039
 INCLUDE OBJECT(CTLTCMD)                                                00890039
 INCLUDE OBJECT(CTLTIME)                                                00900039
 INCLUDE OBJECT(CTLCNTL)                                                00910039
 INCLUDE OBJECT(CTLSSR)                                                 00920039
   ENTRY CMD                                                            00930039
    NAME CMD31(R)                                                       00940041
/*                                                                      00950039
//*                                                                     00960039
//SETCPUID EXEC PGM=AMASPZAP                                            00970039
//SYSLIB   DD DSN=*.L01.LINK.SYSLMOD,DISP=SHR                           00980039
//SYSPRINT DD SYSOUT=*                                                  00990039
//SYSIN    DD *                                                         01000039
  NAME  CMD31 CMDVPOOL                                                  01010042
  VER   1264 00000000                                                   01020039
  VER   1268 00000000                                                   01030039
  VER   126C 00000000                                                   01040039
  VER   1260 00000000                                                   01050039
  VER   1274 00000000                                                   01060039
  VER   1278 00000000                                                   01070039
  VER   127C 00000000                                                   01080039
  VER   1270 00000000                                                   01090039
  VER   1284 00000000                                                   01100039
  VER   1288 00000000                                                   01110039
  VER   128C FFFFFFFF                                                   01120039
  REP   1264 0BEE4B24                                                   01130039
  REP   1268 3026C124                                                   01140039
  REP   126C 31B94804                                                   01150039
/*                                                                      01160039
//                                                                      01170044
//*                                                                     01180039
//L02      EXEC LINK,COND=(0,NE),SYSTEM=IMSTEST                         01190039
//SYSPRINT DD DSN=CMD.ESA.LINKLIST(CMDF),DISP=SHR                       01200039
//SYSLIN   DD  *                                                        01210039
 ORDER AAACOPYR,CMDF                                                    01220039
 INCLUDE OBJECT(AAACOPYR)                                               01230039
 INCLUDE OBJECT(CMDF)                                                   01240039
 IDENTIFY CMDF('ITS/CMD --- VERSION 3.3.1   08/05/91')                  01250041
   ENTRY CMDF                                                           01260039
    NAME CMDF(R)                                                        01270039
/*                                                                      01280039
//*                                                                     01290039
//L03      EXEC LINK,COND=(0,NE),SYSTEM=IMSTEST,                        01300039
//             PARM='LET,LIST,XREF,RENT,REUSE'                          01310039
//SYSPRINT DD DSN=CMD.ESA.LINKLIST(CMDSSM09),DISP=SHR                   01320039
//SYSLIN   DD  *                                                        01330039
 SETCODE AC(1)                                                          01340039
 ORDER AAACOPYR,CMDSSM09                                                01350039
 INCLUDE OBJECT(AAACOPYR)                                               01360039
 INCLUDE OBJECT(CMDSSM09)                                               01370039
 IDENTIFY CMDSSM09('ITS/CMD --- VERSION 3.3.1   08/05/91')              01380041
   ENTRY CMDSSM09                                                       01390039
    NAME CMDSSM09(R)                                                    01400039
