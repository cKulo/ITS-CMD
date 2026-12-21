# Product Overview

ITS/CMD bridges IMS/VS terminals and the TSO/E monitor (`IKJEFT01`) without requiring modifications to IBM code. Any TSO/E command processor using `PUTLINE` can run through this interface, though interactive subcommands from the IMS terminal are unsupported.

## Core Capabilities

* **Wildcard & Group Expansion:** Resolves generic resource patterns and predefined application groups directly into full IMS/VS command lists.
* **Event & Time Automation:** Reacts automatically to master terminal messages and schedules recurring tasks via asynchronous timer interrupts—handled either through OS `REPLY` to WTOR `DFS996I` or via OS `MODIFY` commands routed through the companion BMP.
* **MVS Console & Fast-Key Execution:** Submits MVS system commands with full terminal output and triggers stored TSO/E `EXEC` command lists via customizable 3270 PF keys.
* **Variables, Timeouts & Security:** Shares variables through `IKJCT441`, terminates runaway scripts using configurable real-time limits, enforces user-level authorization profiles independently of IMS security, and provides standard TSO `HELP` and 3270-2 logical paging.

## System Architecture & Components

### Load Modules & CSECTs

* **CMD Online Program (WFI BMP):** Runs in a Wait-for-Input region and comprises **25 CSECTs** across three layers:
  * *Core & Services (14 modules):* Includes `CMD` (main control block and terminal setup), `CMDGCPPL` (unauthorized CPPL builder), `CMDTT` (asynchronous timer ticks), plus modules for BPAM I/O, security, ESTAE cleanup, holiday calendars, IMS/MVS execution, release independence, exits, `IKJEFF02` messages, subsystem management, and variable pools.
  * *Subcommand Processors (10 modules):* Driven by the `CTL` routing table to handle `*CONTROL`, `*GROUP`, `*INIT`, `*MASK`, `*PROFILE`, `*SSR`, `*STATUS`, `*TCMD`, and `*TIMEOUT`.
  * *Error Handling:* `ITS1AER` formats DL/I parameter lists upon unexpected status codes.
* **CMD Modify Program (`CMDF`):** A batch-oriented BMP that forwards OS `MODIFY` traffic to the online region when `DFS996I` WTOR replies are not used.
* **Subsystem Support (`CMDSSM09`):** Intercepts MVS console command responses via standard MVS subsystem interfaces.

### MFS Format Blocks & CLIST Libraries

* **3270 MFS Descriptors:** Three format blocks—`ITSCMD` (DIF/DOF), `CMD` (MOD), and `CMDIN` (MID).
* **Driver & Configuration CLISTs (11 scripts):** Core lifecycle handlers (`$$AOI`, `$$CMD`, `$$INIT`, `$$END` and their `$INIT`/`$END` hooks) alongside setup definitions for groups, message rules, profiles, timers, and variables.
* **Fast-Key Sample CLISTs (23 scripts):** Operational utilities covering region/node displays, queue purges, `RECON` verification, PF-key layouts, restart exclusion lists, and variable pool management (`VGET`, `VPUT`, `VSAVE`, etc.).
* **Automated Operator Sample CLISTs (5 scripts):** Event handlers triggered by system messages, including `DFS554A` (auto-restarting abended programs/transactions), `DFS3257I` (OLDS switch `SNAPQ`), and `DFS994I` (startup routines).
