//$SP0202A JOB (89N,B217),'K U L O V I T S',CLASS=Y,REGION=4M           00010000
//*                                                                     00020000
//ZAP      EXEC PGM=AMASPZAP                                            00030000
//SYSLIB   DD DSN=$SP02.ITS.LOAD,DISP=SHR                               00040000
//SYSPRINT DD SYSOUT=*                                                  00050000
//SYSIN    DD *                                                         00060000
  NAME  CMDIMS CMDIMS                                                   00070000
  VER   0B08 D50C,2000,B0A4                                             00080000
  VER   0B0E 4780,AB30                                                  00090000
  VER   0B12 D502,2000,B500                                             00100000
  VER   0B18 4780,AB84                                                  00110000
  REP   0B08 D502,2000,B500                                             00120000
  REP   0B0E 4780,AB84                                                  00130000
  REP   0B12 D50C,2000,B0A4                                             00140000
  REP   0B18 4780,AB30                                                  00150000
