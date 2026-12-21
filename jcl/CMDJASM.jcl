//CMDJASM  JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//ASMH     PROC IN=,OUT=                                                00030000
//ASM      EXEC PGM=IEV90,                                              00040000
//             PARM='OBJECT,NODECK,LIST,NOXREF'                         00050000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00060000
//SYSUT2   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00070000
//SYSUT3   DD  UNIT=SYSDA,SPACE=(CYL,(1,1))                             00080000
//SYSPRINT DD  SYSOUT=*                                                 00090000
//SYSLIN   DD  DSN=CMD.LIB.OBJ(&OUT),DISP=SHR                           00100000
//SYSIN    DD  DSN=CMD.LIB.ASM(&IN),DISP=SHR                            00110000
//SYSLIB   DD  DSN=CMD.LIB.ASM,DISP=SHR,DCB=BLKSIZE=23440               00120000
//         DD  DSN=SYS1.MACLIB,DISP=SHR                                 00130000
//         DD  DSN=SYS1.AMODGEN,DISP=SHR                                00140000
//         DD  DSN=IMSVS.GENLIBA,DISP=SHR     <<<<=====                 00150000
//         DD  DSN=IMSVS.GENLIBB,DISP=SHR     <<<<=====                 00160000
//*        DD  DSN=DSN220.DSNMACS,DISP=SHR    <<<<=====                 00170000
// PEND                                                                 00180000
//*                                                                     00190000
//CMD      EXEC ASMH,IN=CMD,OUT=CMD                                     00200000
//CMDBPAM  EXEC ASMH,IN=CMDBPAM,OUT=CMDBPAM                             00210000
//CMDCS    EXEC ASMH,IN=CMDCS,OUT=CMDCS                                 00220000
//CMDIX    EXEC ASMH,IN=CMDIX,OUT=CMDIX                                 00230000
//CMDMT    EXEC ASMH,IN=CMDMT,OUT=CMDMT                                 00240000
//CMDHD    EXEC ASMH,IN=CMDHD,OUT=CMDHD                                 00250000
//CMDTT    EXEC ASMH,IN=CMDTT,OUT=CMDTT                                 00260000
//CMDSS    EXEC ASMH,IN=CMDSS,OUT=CMDSS                                 00270000
//CMDSSM09 EXEC ASMH,IN=CMDSSM09,OUT=CMDSSM09                           00280000
//CMDMVS   EXEC ASMH,IN=CMDMVS,OUT=CMDMVS                               00290000
//CMDIMS   EXEC ASMH,IN=CMDIMS,OUT=CMDIMS                               00300000
//CMDV130  EXEC ASMH,IN=CMDIMSVS,OUT=CMDV130                            00310000
//CMDV220  EXEC ASMH,IN=CMDIMSVS,OUT=CMDV220                            00320000
//CMDVPOOL EXEC ASMH,IN=CMDVPOOL,OUT=CMDVPOOL                           00330000
//CMDESTAE EXEC ASMH,IN=CMDESTAE,OUT=CMDESTAE                           00340000
//CTL      EXEC ASMH,IN=CTL,OUT=CTL                                     00350000
//CTLGROUP EXEC ASMH,IN=CTLGROUP,OUT=CTLGROUP                           00360000
//CTLINIT  EXEC ASMH,IN=CTLINIT,OUT=CTLINIT                             00370000
//CTLMASK  EXEC ASMH,IN=CTLMASK,OUT=CTLMASK                             00380000
//CTLPROF  EXEC ASMH,IN=CTLPROF,OUT=CTLPROF                             00390000
//CTLSTAT  EXEC ASMH,IN=CTLSTAT,OUT=CTLSTAT                             00400000
//CTLTIME  EXEC ASMH,IN=CTLTIME,OUT=CTLTIME                             00410000
//CTLTCMD  EXEC ASMH,IN=CTLTCMD,OUT=CTLTCMD                             00420000
//CTLCNTL  EXEC ASMH,IN=CTLCNTL,OUT=CTLCNTL                             00430000
//CTLSSR   EXEC ASMH,IN=CTLSSR,OUT=CTLSSR                               00440000
//CMDFA    EXEC ASMH,IN=CMDF,OUT=CMDF                                   00450000
//                                                                      00460000
