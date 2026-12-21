//CMDJFMT  JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//MFSUTL   EXEC MFSUTL                                                  00030000
//S1.SYSIN  DD *                                                        00040000
          COPY ITFCMD                                                   00050000
          END                                                           00060000
/*                                                                      00070000
//S1.SYSLIB DD DSN=CMD.LIB.ASM,DISP=SHR                                 00080000
