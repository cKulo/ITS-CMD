//CMDJLNK  JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//LINK     PROC                                                         00030000
//LINK     EXEC PGM=IEWL,PARM='LET,LIST,XREF'                           00040000
//SYSPRINT DD  SYSOUT=*                                                 00050000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(TRK,10)                                00060000
//SYSLMOD  DD  DSN=CMD.LIB.LOAD,DISP=SHR                                00070000
//SYSLIB   DD  DSN=CMD.LIB.LOAD,DISP=SHR                                00080000
//         DD  DSN=IMSVS.LOAD,DISP=SHR                                  00090000
//         DD  DSN=IMSVS.RESLIB,DISP=SHR                                00100000
//LOAD     DD  DSN=IMSVS.LOAD,DISP=SHR                                  00110000
//OBJECT   DD  DSN=CMD.LIB.OBJ,DISP=SHR                                 00120000
// PEND                                                                 00130000
//*                                                                     00140000
//CMD      EXEC LINK                                                    00150000
//SYSLIN   DD  *                                                        00160000
 ORDER AAACOPYR,CMD                                                     00170000
 INCLUDE OBJECT(AAACOPYR)                                               00180000
 INCLUDE OBJECT(CMD)                                                    00190000
 IDENTIFY CMD('ITS/CMD --- VERSION 3.2.0   30/11/89')                   00200000
 INCLUDE OBJECT(CMDCS)                                                  00210000
 INCLUDE OBJECT(CMDBPAM)                                                00220000
 INCLUDE OBJECT(CMDVPOOL)                                               00230000
 INCLUDE OBJECT(CMDV220)       FOR IMS/VS 1.3  INCLUDE CMDV130          00240000
 INCLUDE OBJECT(CMDIMS)                                                 00250000
 INCLUDE LOAD(DFSCKWD0)      IMS/VS COMMAND KEYWORDS                    00260000
 INCLUDE OBJECT(CMDMVS)                                                 00270000
 INCLUDE OBJECT(CMDSS)                                                  00280000
 INCLUDE OBJECT(CMDTT)                                                  00290000
 INCLUDE OBJECT(CMDESTAE)                                               00300000
 INCLUDE OBJECT(CMDIX)                                                  00310000
 INCLUDE OBJECT(CMDHD)                                                  00320000
 INCLUDE OBJECT(CMDMT)                                                  00330000
 INCLUDE OBJECT(CTL)                                                    00340000
 INCLUDE OBJECT(CTLGROUP)                                               00350000
 INCLUDE OBJECT(CTLINIT)                                                00360000
 INCLUDE OBJECT(CTLMASK)                                                00370000
 INCLUDE OBJECT(CTLPROF)                                                00380000
 INCLUDE OBJECT(CTLSTAT)                                                00390000
 INCLUDE OBJECT(CTLTCMD)                                                00400000
 INCLUDE OBJECT(CTLTIME)                                                00410000
 INCLUDE OBJECT(CTLCNTL)                                                00420000
 INCLUDE OBJECT(CTLSSR)                                                 00430000
   ENTRY CMD                                                            00440000
    NAME CMD22(R)                                                       00450000
/*                                                                      00460000
//*                                                                     00470000
//CMDF     EXEC LINK                                                    00480000
//SYSLIN   DD  *                                                        00490000
 ORDER AAACOPYR,CMDF                                                    00500000
 INCLUDE OBJECT(AAACOPYR)                                               00510000
 INCLUDE OBJECT(CMDF)                                                   00520000
 IDENTIFY CMDF('ITS/CMD --- VERSION 3.2.0   30/11/89')                  00530000
   ENTRY CMDF                                                           00540000
    NAME CMDF(R)                                                        00550000
/*                                                                      00560000
//*                                                                     00570000
//CMDSSM09 EXEC LINK                                                    00580000
//SYSLIN   DD  *                                                        00590000
 SETCODE AC(1)                                                          00600000
 ORDER AAACOPYR,CMDSSM09                                                00610000
 INCLUDE OBJECT(AAACOPYR)                                               00620000
 INCLUDE OBJECT(CMDSSM09)                                               00630000
 IDENTIFY CMDSSM09('ITS/CMD --- VERSION 3.2.0   30/11/89')              00640000
   ENTRY CMDSSM09                                                       00650000
    NAME CMDSSM09(R)                                                    00660000
