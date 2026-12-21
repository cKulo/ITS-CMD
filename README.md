# ITS/CMD — Automated Operator & Command Facility for IBM IMS/VS

**ITS/CMD** (*IMS/VS Teleprocessing Service / CMD*) is a 100% System/370 & MVS/ESA Assembler (**HLASM**) automation and operations framework developed between **1989 and 1991** by **Christian Kulovits** in Vienna, Austria, to run mission-critical **24/7 IMS online operations** (supporting environments with 1,400+ databases while selectively shutting down non-24/7 applications overnight).

It bridges IMS/VS terminals and the `DFSAOUE0` Automated Operator Exit directly with a synthetic **TSO/E environment (`IKJEFT01` / `IKJEFTSR`)** inside a Wait-for-Input (WFI) IMS BMP region — years before IBM introduced native wildcard commands, TSO SPOC, or the Common Service Layer (CSL).

---

## Key Features & Architecture

* **Event-Driven Message Automation (`DFSAOUE0`):** Intercepts MTO messages in the IMS control region, routes them via Alternate Destination to the WFI BMP (`$$AOI`), and triggers automated TSO CLIST actions at machine speed (e.g., restarting abended programs/transactions on `DFS554A` or taking `SNAPQ` checkpoints on `DFS3257I`).
* **Generic Wildcard & Application Group Expansion:** Uses Cross-Memory services to inspect live IMS control blocks (`DDIR`, `SMB`, `CNT`, etc.) and expand wildcards (`*`, `%`, `#`, `§`) or predefined `*group` lists across 12 IMS resource types.
* **Synthetic TSO/E Environment inside an IMS BMP:** Dynamically constructs TSO control blocks (`CPPL`, `IOPL`, `CSPL`, `PPL`, `GFCP`, `ECT`) on the BMP TCB to execute nested TSO CLISTs (`EXEC` / `%`), capture output via `SYSOUTTRAP`, and issue formatted messages via `IKJEFF02`.
* **Built-in Cron-like Timer Scheduler (`*TCMD`):** Parses complex schedules (`IKJPARS`) with date/time windows, intervals, repetition limits, weekday/weekend rules, and packed-decimal Easter-relative holiday tables (`CMDHD`), dispatching timed requests via WTOR `DFS996I` reply or an OS `MODIFY` companion BMP (`CMDF`).
* **MVS Console & DB2 Subsystem Routing:** Executes MVS console commands (`MGCRE`) with response trapping via a custom MVS subsystem module (`CMDSSM09`), and routes external DB2 commands (`*SSR`) via Call Attach Facility (CAF).
* **Role-Based Security & RACF-Checked APF SVC:** Enforces granular command profiles (`*PROFILE`) per user/LTERM and dynamically toggles APF authorization (`JSCBAUTH`) inside the BMP via a RACF-protected User SVC (`IGC0021D`).

---

## Documentation (`docs/`)

Converted from the original IBM SCRIPT/VS (*Program Description / Operations Manual*):

* [Table of Contents](docs/00-index.md)
1. [Introduction](docs/01-introduction.md)
2. [Program Materials](docs/02-program-materials.md)
3. [Installation Requirements and Considerations](docs/03-installation-requirements.md)
4. [Product Overview & Components](docs/04-product-overview.md)
5. [Installation & Customization](docs/05-installation.md)
6. [Operation & Command Reference](docs/06-command-reference.md)
7. [System Function Variables (`&Z*`)](docs/07-system-function-variables.md)
8. [System Messages and Codes (`CMD000E–CMD9xx`)](docs/08-messages-and-codes.md)
* [Appendix A: Automated Operator User Exit (`DFSAOUE0`)](docs/appendix-a-dfsaoue0.md)
* [Appendix B: RACF-Controlled Authorization SVC (`IGC0021D`)](docs/appendix-b-igc0021d.md)

*(The original IBM DCF / BookMaster source files are preserved in [`docs-scriptvs/`](docs-scriptvs/).)*

---

## Repository Structure

```text
ITS-CMD/
├── README.md          # Project overview & architecture
├── docs/              # Modernized Markdown documentation
├── docs-scriptvs/     # Original IBM SCRIPT/VS (GML/DCF) manual sources
├── asm/               # HLASM source modules (CMD, DFSAOUE0, CMDF, CMDSSM09, IGC0021D, etc.)
├── maclib/            # Custom macros & DSECTs (IXPL, TCQE, CHANGEID, etc.)
├── clist/             # Driver CLISTs (\[AOI,\]CMD, \[INIT,\]END) & sample automation scripts
├── mfs/               # IMS 3270-2 MFS format definitions
├── jcl/               # Installation JCLs, PSBGEN, ACBGEN & Started Task procedures
└── help/              # Native TSO HELP members
```

---

## Author

**Christian Kulovits** — Retired IBM Mainframe Systems Programmer (1979–2014), Vienna, Austria.
