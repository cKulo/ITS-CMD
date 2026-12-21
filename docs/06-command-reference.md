# Operation and Reference

## Syntax Conventions

Commands require exact uppercase keywords separated from operands by blanks or commas, while lowercase terms denote user-supplied values.

* **Required vs. Optional:** Items on the main horizontal line are mandatory; items branching below the line can be omitted, and stacked options indicate a single choice.
* **Repeatable Items:** Arrows looping back above an operand allow multiple values separated by commas (if shown on the loop) or blanks.

## Driver CLISTs & Reserved Names

Five reserved command names control internal routing and cannot be overridden by standard TSO command processors: `CMD`, `EXEC`, `EX`, `%`, and `MVS`.

Four site-customizable TSO/E CLISTs connect `IKJEFT01` to the online region:

* **`$$AOI` / `$$CMD`:** Mandatory scripts handling messages routed from `DFSAOUE0` and terminal input (using `SYSOUTTRAP`), respectively.
* **`$$INIT` / `$$END`:** Startup script (mandatory) for loading groups, profiles, and timers, plus an optional shutdown script for cleanup and statistics.

## Command Routing Overview

The primary `CMD` interface dispatches five distinct command formats:

1. **`CMD /ims-command`:** Runs any AOI-eligible IMS command (among roughly 40 supported verbs from `/ASSIGN` to `/UNLOCK`), automatically expanding wildcard patterns and `*group` prefixes across 12 resource types (`AREA`, `DBD`, `DBS`, `LINE`, `LINK`, `LTERM`, `MSNAME`, `NODE`, `PGM`, `PSB`, `RTCODE`, `TRAN`).
2. **`CMD tso-command` / `CMD %clist`:** Executes `PUTLINE`-based TSO processors or invokes CLISTs implicitly via `%` (from `SYSPROC`) or explicitly via `EXEC`.
3. **`CMD MVS [seconds] command`:** Routes MVS console commands through the subsystem interface with an optional 1-digit response timeout (defaulting to 3 seconds for non-multiline WTO responses).
4. **`CMD *ctl-command`:** Invokes built-in control subcommands prefixed with an asterisk.

## Control Subcommands (Part 1)

* **`*CONTROL [FID|NOFID]`:** Toggles display of IMS format identifiers for the active CLIST scope (`RC=0, 20`).
* **`*DISPLAY text`:** Sends the remainder of the line directly to the terminal via a single IMS DC insert (`RC=0, 20`).
* **`*END`:** Initiates normal shutdown of the CMD Online Program (`RC=0, 12, 20`).
* **`*GROUP {name|*} {LIST|DELETE|DEFINE|ALTER} [resource-lists]`:** Manages reusable resource groups (names up to 31 bytes) across all 12 IMS resource types, supporting `ADD` as an alias for `DEFINE` and `NO...` keywords to clear specific lists (`RC=0, 12, 20`).
* **`*INIT [resource-types | NOresource-types]`:** Builds or drops internal control block tables to enable or disable wildcard expansion per resource type, defaulting to all 12 types active (`RC=0, 12, 20`).
