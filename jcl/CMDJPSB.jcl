//CMDJPSB  JOB (ACCOUNT),'NAME'                                         00010000
//*                                                                     00020000
//PSBGEN EXEC PSBGEN,MBR=CMDAOF                                         00030000
//C.SYSIN DD  DSN=CMD.LIB.DATA(PSBCMD),DISP=SHR                         00040000
//*                                                                     00050000
//PSBGEN EXEC PSBGEN,MBR=CMDF                                           00060000
//C.SYSIN DD  DSN=CMD.LIB.DATA(PSBCMDF),DISP=SHR                        00070000
