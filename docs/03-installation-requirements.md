# Installation Requirements and Considerations

## Software Prerequisites

The following products, or subsequent releases, are required for the execution environment with the appropriate prerequisites for each product:

* TSO/E Version 1 Release 4
* IMS/VS Version 1 Release 3

## DASD Storage Requirements

The table below shows the DASD storage requirements for **3380** device types for the ITS/CMD distribution libraries:

| DSNAME | TRK (Primary, Secondary) | LRECL | BLKSIZE | DIR |
| :--- | :---: | :---: | :---: | :---: |
| `CMD.LIB.CNTL` | 1,1 | 80 | 3120 | 5 |
| `CMD.LIB.DATA` | 30,15 | 80 | 3120 | 15 |
| `CMD.LIB.ASM` | 60,15 | 80 | 7440 | 15 |
| `CMD.LIB.OBJ` | 5,2 | 80 | 3120 | 5 |
| `CMD.LIB.LOAD` | 5,2 | 15476 | 15476 | 5 |
| `CMD.LIB.HELP` | 15,5 | 80 | 3120 | 10 |
| `CMD.AOF.CLIST` | 15,15 | 80 | 6320 | 10 |
| `CMD.IMS.CLIST` | 30,15 | 80 | 6320 | 40 |
| `CMD.DFS.CLIST` | 30,15 | 80 | 6320 | 40 |
