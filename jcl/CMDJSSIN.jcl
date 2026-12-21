//CMDJSSIN JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//*  ****************************************************************** 00030000
//*  **                                                              ** 00040000
//*  **      THE FOLLOWING JCL MAY BE USED TO LINK THE CMD           ** 00050000
//*  **      SUBSYSTEM MODULE CMDSSM09 INTO SYS1.LINKLIB.            ** 00060000
//*  **                                                              ** 00070000
//*  ****************************************************************** 00080000
//*                                                                     00090000
//LINK     EXEC PGM=IEWL,PARM='LET,LIST,XREF,RENT'                      00100000
//SYSPRINT DD  SYSOUT=*                                                 00110000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(TRK,100)                               00120000
//SYSLMOD  DD  DSN=SYS1.LINKLIB,DISP=SHR                                00130000
//OBJ      DD  DSN=CMD.LIB.OBJ,DISP=SHR                                 00140000
//SYSLIN   DD  *                                                        00150000
 SETCODE AC(1)                                                          00160000
   ORDER AAACOPYR,CMDSSM09                                              00170000
   INCLUDE OBJ(AAACOPYR)                                                00180000
   INCLUDE OBJ(CMDSSM09)                                                00190000
     ENTRY CMDSSM09                                                     00200000
      NAME CMDSSM09(R)                                                  00210000
/*                                                                      00220000
//                                                                      00230000
