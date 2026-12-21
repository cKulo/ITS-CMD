# Installation Instructions

## 1. Tape Unload and Assembly

1. **Unload Distribution Media:** Run an `IEBGENER` job to extract the installation JCL (`CMD.UNLJCL`) from file 1 of the labeled distribution tape (`CMDAOF`), then customize and submit it to unpack files 2 through 8.
2. **Release-Dependent Module (`CMDIMSVS`):** This module isolates all IMS/VS control block references (shipped for IMS/VS V2R2). If running a different IMS release, reassemble `CMDIMSVS` against your local IMS macro libraries via `CMDJASM` and relink the online program using `CMDJLNK`.

## 2. MVS & Security Setup

* **APF Authorization:** Because IMS revokes standard jobstep APF authority, a site-specific mechanism (such as the sample User SVC `IGC0021D`) is required. Without dynamic APF switching, MVS console commands, time-initiated requests, and cross-memory variable lookups are disabled.
* **MVS Subsystem & LPA/LINKLIB:** Register the subsystem name (default `CMD`) in `SYS1.PARMLIB(IEFSSNxx)`—or let it initialize dynamically—and link `CMDSSM09` with `AC(1)` into `SYS1.LINKLIB` or `SYS1.LPALIB` using `CMDJSSIN` so MVS command responses can be captured.
* **RACF & DB2 Authorities:**
  * Assign a dedicated RACF userid (e.g., `CMDAOF`) to the started task via `ICHRIN03` and permit `READ` access to the `APPL` resource protecting the APF SVC.
  * For `*SSR` command routing via DB2 Call Attach Facility (CAF), grant `READ` on `DSN.BATCH` (`CLASS(DSNR)`) plus `DISPLAY` or `SYSOPR` privileges in DB2.

## 3. IMS/VS Definition

1. **Stage 1 & AOI Exit:** Add the `APPLCTN` and `TRANSACT` macros from `CMDSTGIN` (defining WFI transaction `CMD` for `CMDAOF` and batch program `CMDF`) to your IMS Stage 1 deck. To enable event automation, specify `AOEXIT=YES` on the `COMM` macro and link `DFSAOUE0` into the IMS nucleus.
2. **PSBs, ACBs & MFS:** Generate the TP PCBs (`CMDAOF` and `CMDF`) via `CMDJPSB`, run `ACBGEN` via `CMDJACB`, and compile the 3270-2 MFS blocks via `CMDJFMT`.
3. **IMS Security (SMU):** Authorize transaction `CMD` and all permitted IMS commands in the IMS Security Maintenance Utility (`IMSSEC`).

## 4. Runtime Configuration & Exits

* **PROCLIB & Driver CLISTs:** Place the started task JCLs (`CMDAOF` and optional `CMDF`) into `SYS1.PROCLIB` and review the four core driver CLISTs (`$$INIT`, `$$CMD`, `$$AOI`, `$$END`).
* **Initialization Exit (`CMDIX`):** Runs in `AMODE(24)/RMODE(24)` problem state (Key 8) and receives the `$IXPL` parameter list in Register 1. Use it to customize the subsystem name, select the timer trigger mode (`X'80'` for WTOR reply vs. `X'40'` for OS `MODIFY`), and supply entry points for the APF-on (`$IXPAPF1`) and APF-off (`$IXPAPF0`) routines (`RC=0` if APF exits are active, `4` if unavailable, `8` on error).
* **Holiday Calendar (`CMDHD`):** Define site holidays using 2-byte packed decimal entries where the sign nibble encodes the calculation rule: `C` for day-of-year, `F` for days after Easter Sunday, and `D` for days before Easter Sunday.
