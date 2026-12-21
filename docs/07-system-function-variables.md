# System Function Variables

ITS/CMD exposes over 70 built-in `&Z*` variables directly to CLISTs without requiring explicit pool copies. Most variables are read-only, except seven writable control and status flags (`ZAPPL`, `ZMODID`, `Z$$AOI`, `Z$$CMD`, `Z$$LOG`, `Z$$END`, and `Z#ERROR`).

## Variable Categories

* **Session & Input Context (12 variables):** Tracks IO-PCB metadata (terminal LTERM, DL/I status, date, time, message count, MFS MOD name, and user ID), security profile names, input mode (`TERMINAL` vs. `AOI`), intercepted message IDs, and raw or quote-normalized command strings (such as `ZPCBTERM`, `ZMODE`, and `ZCMD`).
* **Wildcards & System Topology (19 variables):** Exposes active generic mask characters, MVS CPU/SMF identifiers, IMS/RACF IDs, WTO routing/descriptor codes, primary and secondary master terminals, IMS address-space names (control, DLISAS, DBRC, IRLM), online change IDs, and BMP job details (including `ZIMSID`, `ZCTL`, and `ZJOB`).
* **Automation Control Flags (7 variables):** Governs runtime behavior via on/off switches for AOI processing, terminal command handling, global message logging, termination scripts, and per-message execution state (`Z$$AOI`, `ZRUN`, `ZACTION`, plus four related flags).
* **Traffic & Error Counters (16 variables):** Records cumulative queue reads, terminal vs. AOI message volumes, ignored messages, logging outcomes, bad message IDs or actions, CLIST errors, timeouts, and created message segments (for example, `Z#TOTAL`, `Z#AOI`, and `Z#TIMEOUT`).
* **IMS Resource & DL/I Status Counters (20 variables):** Maintains live counts across all 12 IMS resource types (`AREA` through `TRAN`), seven AOI DL/I status codes (`CE` through `CL`), and the null variable `Z` (such as `Z#DBS`, `Z#TRAN`, and `Z#CE`).

# System Function Variables

Built-in `&Z*` variables are automatically exposed to all CLISTs without requiring explicit retrieval from the variable pool. Except for seven writable control and error flags (`ZAPPL`, `ZMODID`, `Z$$AOI`, `Z$$CMD`, `Z$$LOG`, `Z$$END`, and `Z#ERROR`), all system variables are read-only.

## 1. Input PCB & Terminal Context
* **`ZPCBTERM` / `ZPCBUSER`:** Originating terminal LTERM name and associated user ID from the IO-PCB.
* **`ZPCBSC` / `ZPCBMSG` / `ZPCBMOD`:** Current DL/I status code, terminal message sequence count, and active MFS MOD name.
* **`ZPCBDATE` / `ZPCBTIME`:** Timestamp recording when the message was dequeued.
* **`ZPROF` / `ZMODE` / `ZMSG`:** Active security profile name, input source (`TERMINAL` or `AOI`), and intercepted message ID.
* **`ZCMD` / `ZQCMD`:** Raw input command string and a normalized copy with single quotes converted to double quotes.

## 2. Wildcard Masks & System Environment
* **`ZALPHA` / `ZNUMERIC` / `ZALPHANUMERIC` / `ZANY`:** Active wildcard characters for alphabetic, numeric, alphanumeric, and multi-character matching.
* **`ZCPUID` / `ZSMFID` / `ZIMSID` / `ZRACFID`:** Processor CPU ID, MVS SMF ID, IMS system ID, and IMS RACF ID.
* **`ZWTOID` / `ZWTOR` / `ZWTOD`:** IMS console WTO identifier, routing codes, and descriptor codes.
* **`ZMASTER` / `ZSECONDARY`:** LTERM names of the primary and secondary IMS master terminals.
* **`ZCTL` / `ZDLISAS` / `ZDBRC` / `ZIRLM`:** Job or region names for the IMS control, DLISAS, DBRC, and IRLM address spaces.
* **`ZJOB` / `ZSTEP` / `ZPGM` / `ZTRX` / `ZAPPL` / `ZMODID`:** Runtime job name, step name, program name, transaction code, multi-instance application ID, and online change modify ID.

## 3. Automation Control Flags
* **`Z$$AOI` / `Z$$CMD` / `Z$$LOG` / `Z$$END`:** Global `ON`/`OFF` toggles for AOI exit message handling, terminal command execution, full input logging, and shutdown CLIST execution.
* **`ZRUN` / `ZLOG` / `ZACTION`:** Per-message execution switch (`ON`, `OFF`, or `BAD` on syntax errors), logging switch, and target CLIST action string.

## 4. Traffic, Error & Resource Counters
* **Throughput & Logging (`16` counters):** Tracks total queue reads (`Z#TOTAL`), terminal vs. AOI volume (`Z#CMD`, `Z#AOI`), ignored messages (`Z#AOIIGNORE`, `Z#CMDIGNORE`), logging outcomes (`Z#ON`, `Z#OFF`, `Z#LOG`, `Z#NOLOG`, `Z#FLOG`), invalid entries (`Z#BAD`, `Z#BADACT`, `Z#OTHER`), `$$AOI` CLIST errors (`Z#ERROR`), command timeouts (`Z#TIMEOUT`), and output segments (`Z#SEGM`).
* **Live IMS Resource Totals (`12` counters):** Holds current counts for `Z#AREA`, `Z#DBD`, `Z#DBS`, `Z#LINE`, `Z#LINK`, `Z#LTERM`, `Z#MSNAME`, `Z#NODE`, `Z#PGM`, `Z#PSB`, `Z#RTC`, and `Z#TRAN`.
* **AOI Status Codes & Null (`8` variables):** Counts AOI queue reads by DL/I status code (`Z#CE`, `Z#CF`, `Z#CG`, `Z#CI`, `Z#CJ`, `Z#CK`, `Z#CL`) plus the empty variable `Z`.

# System Function Variables

| Variable | Description |
| :--- | :--- |
| `ZPCBTERM` | LTERM name of inputting terminal, passed through the IO-PCB. |
| `ZPCBSC` | DL/I Status code passed in the IO-PCB when the current message is read from the queue. |
| `ZPCBDATE` | Date when the current message is read from the queue. |
| `ZPCBTIME` | Time when the current message is read from the queue. |
| `ZPCBMSG` | Message count of the inputting terminal. |
| `ZPCBMOD` | MFS MOD name used to format the current output of the inputting terminal. |
| `ZPCBUSER` | User ID of the person at the terminal that sent the message. |
| `ZPROF` | Name of the profile used for command security verification. |
| `ZMODE` | specifies whether (TERMINAL) the input message is entered from a terminal or (AOI) is issued from the IMS/VS automated operator user exit DFSAOUE0. |
| `ZMSG` | specifies the message id of the message if routed from DFSAOUE0. |
| `ZCMD` | contains the command line entered from an IMS/VS terminal |
| `ZQCMD` | contains the command line entered from an IMS/VS terminal, all apostrophes (') are converted to quotation marks ("). |
| `ZALPHA` | special character which refers to one alphabetic character, used for the generic resource name facility. |
| `ZNUMERIC` | special character which refers to one numeric character, used for the generic resource name facility. |
| `ZALPHANUMERIC` | special character which refers to one alphanumeric character, used for the generic resource name facility. |
| `ZANY` | special character which refers to any number of characters of any type, used for the generic resource name facility. |
| `ZCPUID` | CPU identifier of the processor. |
| `ZSMFID` | SMF identifier of the operating system. |
| `ZIMSID` | System identifer of the IMS/VS online system. |
| `ZRACFID` | RACF identifier of the IMS/VS online system. |
| `ZWTOID` | WTO identifier of the IMS/VS online system. |
| `ZWTOR` | WTO routing codes used by the IMS/VS online system. |
| `ZWTOD` | WTO descriptor codes used by the IMS/VS online system. |
| `ZMASTER` | LTERM name of the primary IMS/VS master terminal. |
| `ZSECONDARY` | LTERM name of the secondary IMS/VS master terminal. |
| `ZCTL` | Name of the IMS/VS control region. |
| `ZDLISAS` | Name of the IMS/VS DLISAS region. |
| `ZDBRC` | Name of the IMS/VS DBRC region. |
| `ZIRLM` | Modify identifier for the IMS resource lock manager. |
| `ZJOB` | Jobname of the ITS/CMD region. |
| `ZSTEP` | Stepname of the ITS/CMD region. |
| `ZPGM` | Program name of the ITS/CMD. |
| `ZTRX` | Transaction code processed by ITS/CMD. |
| `ZAPPL` | Application id, used if more than one ITS/CMD application is active. |
| `ZMODID` | Modify identifier of the IMS/VS online change status. |
| `Z$$AOI` | specifies whether (ON) or not (OFF) the automated operator facility is active to process messages routed from the DFSAOUE0 user exit. |
| `Z$$CMD` | specifies whether (ON) or not (OFF) messages entered from IMS/VS terminals are to be processed by ITS/CMD. |
| `Z$$LOG` | specifies whether (ON) or not (OFF) all input messages are to be logged. |
| `Z$$END` | specifies whether (ON) or not (OFF) the termination clist is to execute at normal termination of ITS/CMD. |
| `ZRUN` | specifies whether (ON) or not (OFF) the request defined in ZACTION is to be processed. If an error occurred during command evaluation the variable ZRUN is set to BAD. |
| `ZLOG` | specifies whether (ON) or not (OFF) the message is to be logged. |
| `ZACTION` | specifies the requested action in response to a message routed from the DFSAOUE0 user exit. |
| `Z#TOTAL` | Total count of messages read from the queue. |
| `Z#CMD` | Count of message entered from IMS/VS terminals. |
| `Z#AOI` | Count of messages routed from the DFSAOUE0 user exit. |
| `Z#AOIIGNORE` | Number of ignored input messages routed from the DFSAOUE0 user exit. |
| `Z#CMDIGNORE` | Number of ignored input messages entered from IMS/VS terminals. |
| `Z#ON` | Number of input messages processed and logged. |
| `Z#OFF` | Number of input messages not processed and not logged. |
| `Z#LOG` | Number of input messages not processed but logged. |
| `Z#NOLOG` | Number of input messages processed but not logged. |
| `Z#FLOG` | Number of input messages with forced logging. |
| `Z#BAD` | Number of messages routed from DFSAOUE0 user exit with bad message identifier. |
| `Z#BADACT` | Number of messages routed from DFSAOUE0 user exit with bad command string. |
| `Z#OTHER` | Number of messages routed to other command for processing. |
| `Z#ERROR` | Number of CLIST errors in $$AOI. |
| `Z#TIMEOUT` | Number of command timeouts. |
| `Z#SEGM` | Number of message segments created for the current input message. |
| `Z#AREA` | Number of IMS/VS Fast Path DEDB areas. |
| `Z#DBD` | Number of IMS/VS dbd's. |
| `Z#DBS` | Number of IMS/VS Full Function data bases. |
| `Z#LINE` | Number of IMS/VS lines. |
| `Z#LINK` | Number of IMS/VS links. |
| `Z#LTERM` | Number of IMS/VS logical terminals. |
| `Z#MSNAME` | Number of IMS/VS msnames. |
| `Z#NODE` | Number of IMS/VS nodes. |
| `Z#PGM` | Number of IMS/VS programs. |
| `Z#PSB` | Number of IMS/VS psb's. |
| `Z#RTC` | Number of IMS/VS Fast Path routing codes. |
| `Z#TRAN` | Number of IMS/VS transaction codes. |
| `Z#CE` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CE. |
| `Z#CF` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CF. |
| `Z#CG` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CG. |
| `Z#CI` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CI. |
| `Z#CJ` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CJ. |
| `Z#CK` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CK. |
| `Z#CL` | Number of input messages routed from DFSAOUE0 user exit with DL/I status code CL. |
| `Z` | Null variable. |
