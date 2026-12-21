# Program Materials

## Distribution Media

ITS/CMD ships on a standard labeled multifile tape containing 10 unloaded datasets:

* File 1 stores the copyright notice.
* Files 2 through 7 hold IEBCOPY unloads for installation JCL, PSBs/MFS decks, assembler sources, object code, load modules, and TSO help files.
* Files 8 through 10 contain IEBCOPY unloads for driver, fast-key, and automated operator CLIST libraries.

## System Libraries

The software unpacks into nine partitioned datasets (PDS):

* **`CMD.LIB.CNTL`** – Installation jobs and control JCL.
* **`CMD.LIB.DATA`** – PSBs, MFS definitions, and manual sources.
* **`CMD.LIB.ASM` / `OBJ` / `LOAD`** – Assembler source code, compiled object decks, and executable load modules.
* **`CMD.LIB.HELP`** – Online TSO help members.
* **`CMD.AOF.CLIST` / `IMS.CLIST` / `DFS.CLIST`** – Core driver scripts, fast-key macros, and automated operator sample procedures.
