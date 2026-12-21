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
//            V=CMDVOL               VOLUME FOR CMD DATA SETS           00140000
//CMDALLOC EXEC PGM=IEFBR14                                             00150000
//*                                                                     00160000
//*CMDCNTL  DD   DSN=&IDX..LIB.CNTL,UNIT=SYSDA,                         00170000
//*             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),        00180000
//*             SPACE=(TRK,(1,1,5)),                                    00190000
//*             DISP=(NEW,CATLG,DELETE)                                 00200000
//*                                                                     00210000
//CMDASM   DD   DSN=&IDX..LIB.ASM,UNIT=SYSDA,                           00220000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=7440),         00230000
//             SPACE=(TRK,(60,15,15)),                                  00240000
//             DISP=(NEW,CATLG,DELETE)                                  00250000
//*                                                                     00260000
//CMDOBJ   DD   DSN=&IDX..LIB.OBJ,UNIT=SYSDA,                           00270000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),         00280000
//             SPACE=(TRK,(5,2,5)),                                     00290000
//             DISP=(NEW,CATLG,DELETE)                                  00300000
//*                                                                     00310000
//CMDLOAD  DD   DSN=&IDX..LIB.LOAD,UNIT=SYSDA,                          00320000
//             VOL=SER=&V,   DCB=(RECFM=U,LRECL=15476,BLKSIZE=15476),   00330000
//             DCB=IMSVS.RESLIB,                                        00340000
//             SPACE=(TRK,(5,2,5)),                                     00350000
//             DISP=(NEW,CATLG,DELETE)                                  00360000
//*                                                                     00370000
//CMDHELP  DD   DSN=&IDX..LIB.HELP,UNIT=SYSDA,                          00380000
//             VOL=SER=&V,   DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120),      00390000
//             DCB=SYS1.HELP,                                           00400000
//             SPACE=(TRK,(15,5,10)),                                   00410000
//             DISP=(NEW,CATLG,DELETE)                                  00420000
//*                                                                     00430000
//CMDAOF   DD   DSN=&IDX..AOF.CLIST,UNIT=SYSDA,                         00440000
//             VOL=SER=&V,DCB=(RECFM=FB,LRECL=80,BLKSIZE=6320),         00450000
//             SPACE=(TRK,(15,15,10)),                                  00460000
//             DISP=(NEW,CATLG,DELETE)                                  00470000
//*                                                                     00480000
//CMDIMS   DD   DSN=&IDX..IMS.CLIST,UNIT=SYSDA,                         00490000
//             VOL=SER=&V,DCB=*.CMDAOF,                                 00500000
//             SPACE=(TRK,(30,15,40)),                                  00510000
//             DISP=(NEW,CATLG,DELETE)                                  00520000
//*                                                                     00530000
//CMDDFS   DD   DSN=&IDX..DFS.CLIST,UNIT=SYSDA,                         00540000
//             VOL=SER=&V,DCB=*.CMDAOF,                                 00550000
//             SPACE=(TRK,(30,15,40)),                                  00560000
//             DISP=(NEW,CATLG,DELETE)                                  00570000
//*                                                                     00580000
//       PEND                                                           00590000
//*                                                                     00600000
//CMDA   EXEC  CMDALLOC,IDX=CMD,                                        00610000
//             V=VOLSER                                                 00620000
//*                                                                     00630000
