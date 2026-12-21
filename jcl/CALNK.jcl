//$SP0202L JOB (89N,B217),'K U L O V I T S'                             00010000
//LINK     EXEC PGM=IEWL,PARM='LET,LIST,XREF,RENT'                      00020000
//SYSPRINT DD  SYSOUT=*                                                 00030000
//SYSUT1   DD  UNIT=SYSDA,SPACE=(TRK,100)                               00040000
//SYSLMOD  DD  DSN=SYS1.LINKLIB,DISP=SHR,UNIT=SYSDA,VOL=SER=RESANB      00050002
//LIB      DD  DSN=$SP02.ITS.LOAD,DISP=SHR                              00060001
//SYSLIN   DD  *                                                        00070000
 SETCODE AC(1)                                                          00080000
   INCLUDE LIB(CMDSSM09)                                                00090001
   ENTRY       CMDSSM09                                                 00100000
   NAME        CMDSSM09(R)                                              00110000
