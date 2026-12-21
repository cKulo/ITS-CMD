//CMDINST  JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//*   ***************************************************************** 00030000
//*   **                                                             ** 00040000
//*   **     THE FOLLOWING JCL MAY BE USED TO LOAD FROM TAPE         ** 00050000
//*   **     THE CMD LIBRARIES. THIS JOB SHOULD BE RUN AFTER         ** 00060000
//*   **     SUCCESSFULL COMPLETION OF CMDALLOC, WHICH PRE-          ** 00070000
//*   **     ALLOCATES THE CMD LIBRARIES.                            ** 00080000
//*   **                                                             ** 00090000
//*   ***************************************************************** 00100000
//*                                                                     00110000
//*                                                                     00120000
//CMDLOAD  PROC IDX=CMD,             DSNAME QUALIFIER CMD LIBRARIES     00130000
//             T=CMD,                TAPE VOLUME FOR CMD DATA SETS      00140000
//             U=TAPE                TAPE UNIT FOR CMD TAPE             00150000
//CMDLOAD  EXEC PGM=IEBCOPY                                             00160000
//SYSPRINT DD   SYSOUT=*                                                00170000
//*                                                                     00180000
//CMDCNTL  DD   DSN=&IDX..LIB.CNTL,DISP=SHR                             00190000
//*                                                                     00200000
//CMDASM   DD   DSN=&IDX..LIB.ASM,DISP=SHR                              00210000
//*                                                                     00220000
//CMDOBJ   DD   DSN=&IDX..LIB.OBJ,DISP=SHR                              00230000
//*                                                                     00240000
//CMDLOAD  DD   DSN=&IDX..LIB.LOAD,DISP=SHR                             00250000
//*                                                                     00260000
//CMDHELP  DD   DSN=&IDX..LIB.HELP,DISP=SHR                             00270000
//*                                                                     00280000
//CMDAOF   DD   DSN=&IDX..AOF.CLIST,DISP=SHR                            00290000
//*                                                                     00300000
//CMDIMS   DD   DSN=&IDX..IMS.CLIST,DISP=SHR                            00310000
//*                                                                     00320000
//CMDDFS   DD   DSN=&IDX..DFS.CLIST,DISP=SHR                            00330000
//*                                                                     00340000
//TAPCNTL  DD   DSN=CMD.LIB.CNTL.UNLOAD,DISP=SHR,                       00350000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00360000
//             LABEL=(2,SL,EXPDT=98000)                                 00370000
//*                                                                     00380000
//TAPASM   DD   DSN=CMD.LIB.ASM.UNLOAD,DISP=SHR,                        00390000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00400000
//             LABEL=(3,SL,EXPDT=98000)                                 00410000
//*                                                                     00420000
//TAPOBJ   DD   DSN=CMD.LIB.OBJ.UNLOAD,DISP=SHR,                        00430000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00440000
//             LABEL=(4,SL,EXPDT=98000)                                 00450000
//*                                                                     00460000
//TAPLOAD  DD   DSN=CMD.LIB.LOAD.UNLOAD,DISP=SHR,                       00470000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00480000
//             LABEL=(5,SL,EXPDT=98000)                                 00490000
//*                                                                     00500000
//TAPHELP  DD   DSN=CMD.LIB.HELP.UNLOAD,DISP=SHR,                       00510000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00520000
//             LABEL=(6,SL,EXPDT=98000)                                 00530000
//*                                                                     00540000
//TAPAOF   DD   DSN=CMD.AOF.CLIST.UNLOAD,DISP=SHR,                      00550000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00560000
//             LABEL=(7,SL,EXPDT=98000)                                 00570000
//*                                                                     00580000
//TAPIMS   DD   DSN=CMD.IMS.CLIST.UNLOAD,DISP=SHR,                      00590000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00600000
//             LABEL=(8,SL,EXPDT=98000)                                 00610000
//*                                                                     00620000
//TAPDFS   DD   DSN=CMD.DFS.CLIST.UNLOAD,DISP=SHR,                      00630000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00640000
//             LABEL=(9,SL,EXPDT=98000)                                 00650000
//*                                                                     00660000
//       PEND                                                           00670000
//*                                                                     00680000
//CMDL   EXEC  CMDLOAD,IDX=CMD,                                         00690000
//             T=CMD                                                    00700000
//*                                                                     00710000
//SYSIN  DD    *                                                        00720000
  C I=TAPCNTL,O=CMDCNTL                                                 00730000
  C I=TAPASM,O=CMDASM                                                   00740000
  C I=TAPOBJ,O=CMDOBJ                                                   00750000
  C I=TAPLOAD,O=CMDLOAD                                                 00760000
  C I=TAPHELP,O=CMDHELP                                                 00770000
  C I=TAPAOF,O=CMDAOF                                                   00780000
  C I=TAPIMS,O=CMDIMS                                                   00790000
  C I=TAPDFS,O=CMDDFS                                                   00800000
//                                                                      00810000
