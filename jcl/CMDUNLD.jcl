//CMDALLOC JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//*  ****************************************************************** 00030000
//*  **                                                              ** 00040000
//*  **      THE FOLLOWING JCL MAY BE USED TO ALLOCATE THE CMD       ** 00050000
//*  **      LIBRARIES THAT WILL BE REQUIRED BY THE CMDLOAD JOB.     ** 00060000
//*  **      ON THE EXEC CARD FOR THE PROCEDURE THE USER SHOULD      ** 00070000
//*  **      SET THE V VARIABLE TO THE VOLUME SERIAL NUMBER THAT     ** 00080000
//*  **      WILL HOLD THE CMD LIBRARIES.                            ** 00090000
//*  **                                                              ** 00100000
//*  ****************************************************************** 00110000
//*                                                                     00120000
//CMDALLOC PROC IDX=CMD,             DSNAME QUALIFIER CMD LIBRARIES     00130000
//            V=CMDVOL,              VOLUME FOR CMD DATA SETS           00140000
//            HELP='SYS1.HELP',      DSNAME FOR SYS1.HELP               00150000
//            RESLIB='IMSVS.RESLIB'  DSNAME FOR IMSVS.RESLIB            00160000
//CMDALLOC EXEC PGM=IEFBR14                                             00170000
//*                                                                     00180000
//CMDCNTL  DD   DSN=&IDX..LIB.CNTL,UNIT=SYSDA,                          00190000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),         00200000
//             SPACE=(TRK,(1,1,5)),                                     00210000
//             DISP=(NEW,CATLG,DELETE)                                  00220000
//*                                                                     00230000
//CMDDATA  DD   DSN=&IDX..LIB.DATA,UNIT=SYSDA,                          00240000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),         00250000
//             SPACE=(TRK,(30,15,15)),                                  00260000
//             DISP=(NEW,CATLG,DELETE)                                  00270000
//*                                                                     00280000
//CMDASM   DD   DSN=&IDX..LIB.ASM,UNIT=SYSDA,                           00290000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=7440),         00300000
//             SPACE=(TRK,(60,15,15)),                                  00310000
//             DISP=(NEW,CATLG,DELETE)                                  00320000
//*                                                                     00330000
//CMDOBJ   DD   DSN=&IDX..LIB.OBJ,UNIT=SYSDA,                           00340000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),         00350000
//             SPACE=(TRK,(5,2,5)),                                     00360000
//             DISP=(NEW,CATLG,DELETE)                                  00370000
//*                                                                     00380000
//CMDLOAD  DD   DSN=&IDX..LIB.LOAD,UNIT=SYSDA,                          00390000
//             VOL=SER=&V,   DCB=(RECFM=U,LRECL=15476,BLKSIZE=15476),   00400000
//             DCB=&RESLIB,                                             00410000
//             SPACE=(TRK,(5,2,5)),                                     00420000
//             DISP=(NEW,CATLG,DELETE)                                  00430000
//*                                                                     00440000
//CMDHELP  DD   DSN=&IDX..LIB.HELP,UNIT=SYSDA,                          00450000
//             VOL=SER=&V,   DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),      00460000
//             DCB=&HELP,                                               00470000
//             SPACE=(TRK,(15,5,10)),                                   00480000
//             DISP=(NEW,CATLG,DELETE)                                  00490000
//*                                                                     00500000
//CMDAOF   DD   DSN=&IDX..AOF.CLIST,UNIT=SYSDA,                         00510000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=6320),         00520000
//             SPACE=(TRK,(15,15,10)),                                  00530000
//             DISP=(NEW,CATLG,DELETE)                                  00540000
//*                                                                     00550000
//CMDIMS   DD   DSN=&IDX..IMS.CLIST,UNIT=SYSDA,                         00560000
//             VOL=SER=&V,DCB=*.CMDAOF,                                 00570000
//             SPACE=(TRK,(30,15,40)),                                  00580000
//             DISP=(NEW,CATLG,DELETE)                                  00590000
//*                                                                     00600000
//CMDDFS   DD   DSN=&IDX..DFS.CLIST,UNIT=SYSDA,                         00610000
//             VOL=SER=&V,DCB=*.CMDAOF,                                 00620000
//             SPACE=(TRK,(30,15,40)),                                  00630000
//             DISP=(NEW,CATLG,DELETE)                                  00640000
//*                                                                     00650000
//       PEND                                                           00660000
//*                                                                     00670000
//*   ***************************************************************** 00680000
//*   **                                                             ** 00690000
//*   **     THE FOLLOWING JCL MAY BE USED TO LOAD THE CMD           ** 00700000
//*   **     LIBRARIES. THIS JOB SHOULD BE RUN AFTER                 ** 00710000
//*   **     SUCCESSFULL COMPLETION OF CMDALLOC, WHICH PRE-          ** 00720000
//*   **     ALLOCATES THE CMD LIBRARIES.                            ** 00730000
//*   **                                                             ** 00740000
//*   ***************************************************************** 00750000
//*                                                                     00760000
//*                                                                     00770000
//CMDLOAD  PROC IDX=CMD,             DSNAME QUALIFIER CMD LIBRARIES     00780000
//             T=CMD,                TAPE VOLUME FOR CMD DATA SETS      00790000
//             U=TAPE                TAPE UNIT FOR CMD TAPE             00800000
//CMDLOAD  EXEC PGM=IEBCOPY                                             00810000
//SYSPRINT DD   SYSOUT=*                                                00820000
//CMDCNTL  DD   DSN=&IDX..LIB.CNTL,DISP=SHR                             00830000
//CMDDATA  DD   DSN=&IDX..LIB.DATA,DISP=SHR                             00840000
//CMDASM   DD   DSN=&IDX..LIB.ASM,DISP=SHR                              00850000
//CMDOBJ   DD   DSN=&IDX..LIB.OBJ,DISP=SHR                              00860000
//CMDLOAD  DD   DSN=&IDX..LIB.LOAD,DISP=SHR                             00870000
//CMDHELP  DD   DSN=&IDX..LIB.HELP,DISP=SHR                             00880000
//CMDAOF   DD   DSN=&IDX..AOF.CLIST,DISP=SHR                            00890000
//CMDIMS   DD   DSN=&IDX..IMS.CLIST,DISP=SHR                            00900000
//CMDDFS   DD   DSN=&IDX..DFS.CLIST,DISP=SHR                            00910000
//*                                                                     00920000
//TAPCNTL  DD   DSN=CMD.LIB.CNTL.UNLOAD,DISP=SHR,                       00930000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00940000
//             LABEL=(2,SL,EXPDT=98001)                                 00950000
//*                                                                     00960000
//TAPDATA  DD   DSN=CMD.LIB.DATA.UNLOAD,DISP=SHR,                       00970000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            00980000
//             LABEL=(3,SL,EXPDT=98001)                                 00990000
//*                                                                     01000000
//TAPASM   DD   DSN=CMD.LIB.ASM.UNLOAD,DISP=SHR,                        01010000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01020000
//             LABEL=(4,SL,EXPDT=98001)                                 01030000
//*                                                                     01040000
//TAPOBJ   DD   DSN=CMD.LIB.OBJ.UNLOAD,DISP=SHR,                        01050000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01060000
//             LABEL=(5,SL,EXPDT=98001)                                 01070000
//*                                                                     01080000
//TAPLOAD  DD   DSN=CMD.LIB.LOAD.UNLOAD,DISP=SHR,                       01090000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01100000
//             LABEL=(6,SL,EXPDT=98001)                                 01110000
//*                                                                     01120000
//TAPHELP  DD   DSN=CMD.LIB.HELP.UNLOAD,DISP=SHR,                       01130000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01140000
//             LABEL=(7,SL,EXPDT=98001)                                 01150000
//*                                                                     01160000
//TAPAOF   DD   DSN=CMD.AOF.CLIST.UNLOAD,DISP=SHR,                      01170000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01180000
//             LABEL=(8,SL,EXPDT=98001)                                 01190000
//*                                                                     01200000
//TAPIMS   DD   DSN=CMD.IMS.CLIST.UNLOAD,DISP=SHR,                      01210000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01220000
//             LABEL=(9,SL,EXPDT=98001)                                 01230000
//*                                                                     01240000
//TAPDFS   DD   DSN=CMD.DFS.CLIST.UNLOAD,DISP=SHR,                      01250000
//             VOL=(,RETAIN,SER=&T),UNIT=&U,                            01260000
//             LABEL=(10,SL,EXPDT=98001)                                01270000
//*                                                                     01280000
//       PEND                                                           01290000
//*                                                                     01300000
//CMDA   EXEC  CMDALLOC,                                                01310000
//             IDX=CMD,                                                 01320000
//             HELP='SYS1.HELP',                                        01330000
//             RESLIB='IMSVS.RESLIB',                                   01340000
//             V=VOLSER                                                 01350000
//*                                                                     01360000
//CMDL   EXEC  CMDLOAD,                                                 01370000
//             IDX=CMD,                                                 01380000
//             U=TAPE,                                                  01390000
//             T=CMDAOF                                                 01400000
//*                                                                     01410000
//SYSIN  DD    *                                                        01420000
  C I=TAPCNTL,O=CMDCNTL                                                 01430000
  C I=TAPDATA,O=CMDDATA                                                 01440000
  C I=TAPASM,O=CMDASM                                                   01450000
  C I=TAPOBJ,O=CMDOBJ                                                   01460000
  C I=TAPLOAD,O=CMDLOAD                                                 01470000
  C I=TAPHELP,O=CMDHELP                                                 01480000
  C I=TAPAOF,O=CMDAOF                                                   01490000
  C I=TAPIMS,O=CMDIMS                                                   01500000
  C I=TAPDFS,O=CMDDFS                                                   01510000
//                                                                      01520000
