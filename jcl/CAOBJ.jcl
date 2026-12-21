//$SP0202A JOB (89N,B217),'K U L O V I T S',CLASS=Y,REGION=4M           00010000
//*                                                                     00020000
//ASMH     PROC IN=,SYSTEM=IMSTEST,TEST=                                00030001
//ASM      EXEC PGM=IEV90,                                              00040000
//             PARM='OBJECT,NODECK,LIST,&TEST,NOXREF,SYSPARM(00)'       00050000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00060000
//SYSUT2   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00070000
//SYSUT3   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00080000
//SYSPRINT DD  SYSOUT=*                                                 00090000
//SYSLIN   DD  SPACE=(CYL,(5,1,15)),UNIT=SYSDA                          00100000
//SYSIN    DD  DSN=$SP02.CMD.ASM(&IN),DISP=SHR                          00110000
//SYSLIB   DD  DSN=$SP02.CMD.ASM,DISP=SHR,DCB=BLKSIZE=23440             00120000
//         DD  DSN=SYS1.MACLIB,DISP=SHR                                 00130000
//         DD  DSN=SYS1.AMODGEN,DISP=SHR                                00140000
//         DD  DSN=&SYSTEM..GENLIBA,DISP=SHR                            00150000
//         DD  DSN=&SYSTEM..GENLIBB,DISP=SHR                            00160000
//         DD  DSN=DSNA.DSN220.DSNMACS,DISP=SHR                         00170000
// PEND                                                                 00180000
//*                                                                     00190000
//*                                                                     00200000
//*AAACOPYR EXEC ASMH,IN=AAACOPYR                                       00210001
//*CMD      EXEC ASMH,IN=CMD                                            00220001
//*CMDBPAM  EXEC ASMH,IN=CMDBPAM                                        00230001
//*CMDCS    EXEC ASMH,IN=CMDCS                                          00240001
//*CMDIX    EXEC ASMH,IN=CMDIX                                          00250001
//*CMDIX04  EXEC ASMH,IN=CMDIX04                                        00260001
//*CMDMT    EXEC ASMH,IN=CMDMT                                          00270000
//*CMDMT    EXEC ASMH,IN=CMDMTPTV                                       00280001
//*CMDHD    EXEC ASMH,IN=CMDHD                                          00290001
//*CMDTT    EXEC ASMH,IN=CMDTT                                          00300001
//*CMDSS    EXEC ASMH,IN=CMDSS                                          00310001
//*CMDMVS   EXEC ASMH,IN=CMDMVS                                         00320001
//*CMDIMS   EXEC ASMH,IN=CMDIMS                                         00330002
//*CMDV220  EXEC ASMH,IN=CMDV220                                        00340000
//*CMDV310  EXEC ASMH,IN=CMDV310                                        00350001
//*CMDVPOOL EXEC ASMH,IN=CMDVPOOL                                       00360001
//*CMDESTAE EXEC ASMH,IN=CMDESTAE                                       00370001
//*CTL      EXEC ASMH,IN=CTL                                            00380001
//*CTLGROUP EXEC ASMH,IN=CTLGROUP                                       00390001
//*CTLINIT  EXEC ASMH,IN=CTLINIT                                        00400002
//*CTLMASK  EXEC ASMH,IN=CTLMASK                                        00410001
//CTLPROF  EXEC ASMH,IN=CTLPROF                                         00420002
//*CTLSTAT  EXEC ASMH,IN=CTLSTAT                                        00430001
//*CTLTIME  EXEC ASMH,IN=CTLTIME                                        00440001
//*CTLTCMD  EXEC ASMH,IN=CTLTCMD                                        00450001
//*CTLCNTL  EXEC ASMH,IN=CTLCNTL                                        00460001
//*CTLSSR   EXEC ASMH,IN=CTLSSR                                         00470001
//*CMDSSM09 EXEC ASMH,IN=CMDSSM09                                       00480001
//*CMDFA    EXEC ASMH,IN=CMDF                                           00490001
//*                                                                     00500000
