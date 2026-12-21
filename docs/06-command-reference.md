# Operation and Reference

## Reading the Syntax Diagrams

Each command begins with the command name, coded exactly as shown and separated from parameters by one or more blanks. Parameters are separated by commas or blanks, and syntax diagrams are read from left to right.

```text
──▶  indicates the beginning of a command.
───▶ indicates that the command syntax is continued on the next line.
─▶   indicates that the command syntax resumes after a continuation.
──◀  indicates the end of a command.
```

* **UPPERCASE WORDS:** Must be entered exactly as shown.
* **lowercase words:** Represent variables where you supply your own value or name.
* **Parentheses `()`:** Must be entered as part of the command whenever shown.

### Required Parameters
A required parameter appears directly on the main horizontal path:

```text
──▶──command───parameter───◀
```

### Choice of Required Parameters
When you must choose one parameter from a list, the choices are stacked vertically with the first option on the main path:

```text
──▶──parameter─(─┬──element1──┬─)───◀
                 ├──element2──┤
                 └──element3──┘
```

### Optional Parameters
An optional parameter branches below the main path. Because the main path bypasses `parameter2`, you can omit it (`command parameter1`) or follow the lower branch (`command parameter1 parameter2(element1)`):

```text
──▶──command──parameter1──┬────────────────────────────┬──◀
                          └─parameter2(─┬─element1─┬─)─┘
                                        ├─element2─┤
                                        └─element3─┘
```

Multiple optional parameters appear sequentially along the main path and may be coded in any order (individually, combined, or omitted):

```text
──▶──command─┬───────────────────────┬──┬──────────────────┬──◀
             └─parm1(─┬─element1─┬─)─┘  └─parm2(─element─)─┘
                      └─element2─┘
```

### Default Parameters
When a default value exists, it is shown above or on the main bypass path (here `YES` is the default if `PARM` is omitted):

```text
──▶──command──┬─────────────────┬───◀
              └─parm(─┬─YES─┬─)─┘
                      └─NO──┘
```

### More Than One Parameter (Repeat Symbol)
A repeat arrow above a parameter or list indicates that multiple values may be coded—separated by commas if a comma appears on the arrow, or by blanks otherwise:

```text
   ┌────,─────┐        ┌──────────┐
   ▼          │        ▼          │
──▶──TRAN(───transaction-id───)───◀
```

*Example:* `TRAN(CMD,CCC)` or `TRAN(CMD)`

---

## CMD Driver CLISTs

The CMD driver CLISTs are standard TSO/E CLISTs that maintain the interface between the TSO/E Terminal Monitor Program (`IKJEFT01`) and the CMD Online Program. They can be customized to meet installation standards.

### Reserved Command Names
The CMD Online Program intercepts five reserved command names for internal routing; standard TSO command processors with these names cannot be executed under ITS/CMD:

| Reserved Name | Function |
| :--- | :--- |
| `CMD` | Immediate invocation of the CMD Online Program within a TSO/E CLIST (implicitly assumed before subcommands if omitted). |
| `EXEC` | Explicit invocation of the TSO/E CLIST command processor. |
| `EX` | Alias for `EXEC`. |
| `%` | Implicit invocation of the `EXEC` command processor (searches `SYSPROC`). |
| `MVS` | Routes an MVS console command through the MVS Command Facility. |

### Required & Optional Driver CLISTs

* **`$$AOI` *(Required)*:** Processes input messages routed from the IMS/VS Automated Operator User Exit (`DFSAOUE0`). Invoked only for messages configured for automated operations. *(Embeds member `$$aoi`)*
* **`$$CMD` *(Required)*:** Processes input messages entered from an IMS/VS terminal. Uses TSO/E `SYSOUTTRAP` to capture command processor output lines and send them back to the terminal. Can also inspect or rewrite command strings before execution. *(Embeds member `$$cmd`)*
* **`$$INIT` *(Required)*:** Executed during startup of the CMD Online Program to invoke site-specific initialization CLISTs (defining security profiles, application groups, automated message rules, and time-initiated commands). *(Embeds member `$$init`)*
* **`$$END` *(Optional)*:** Executed during normal termination of the CMD Online Program for cleanup tasks or printing execution statistics. *(Embeds member `$$end`)*

---

## Command Reference

The `CMD` command enables the IMS/VS terminal operator to issue IMS/VS commands, MVS commands, TSO commands, CLISTs, and internal control subcommands.

```text
──▶──CMD──────────┬───────────────────┬─────────────────────────────◀
                  ├──/ims-command─────┤
                  ├──tso-command──────┤
                  ├──%clist───────────┤
                  ├──MVS command──────┤
                  └──*ctl-command─────┘
```

### IMS Command Reference

Any IMS/VS command valid for Automated Operator Programs (including `/ASSIGN`, `/BROADCAST`, `/CHANGE`, `/CHECKPOINT`, `/CLSDST`, `/COMPT`, `/DBDUMP`, `/DBRECOVERY`, `/DELETE`, `/DEQUEUE`, `/DISPLAY`, `/END`, `/EXCLUSIVE`, `/EXIT`, `/FORMAT`, `/IDLE`, `/LOCK`, `/LOG`, `/LOOPTEST`, `/MONITOR`, `/MSASSIGN`, `/OPNDST`, `/PSTOP`, `/PURGE`, `/QUIESCE`, `/RDISPLAY`, `/RM*`, `/RSTART`, `/SMCOPY`, `/SSR`, `/START`, `/STOP`, `/SWITCH`, `/TEST`, `/TRACE`, `/UNLOCK`) can be issued.

Wildcard masks and application groups (`*group`) are supported across 12 resource types: `AREA`, `DBD`, `DBS`, `LINE`, `LINK`, `LTERM`, `MSNAME`, `NODE`, `PGM`, `PSB`, `RTCODE`, and `TRAN`.

#### Generic Resource Name Examples
Default mask characters: `ALPHA( )`, `NUMERIC(#)`, `ALPHANUM(%)`, `ANY(*)`.

* **Wildcard Prefix & Length (`*` and `%`):**
  ```text
  /DBR DBS IT%* NOFEOV
  ──▶ Expands to: /DBR DBS ITB00100, ITB00200, ITI00200, ITX00201, ITBS NOFEOV

  /DBR DBS IT%% NOFEOV
  ──▶ Expands to: /DBR DBS ITBS NOFEOV
  ```
* **Range Expansion (`-`):**
  ```text
  /DIS ASMT LTERM X520*-X520*
  ──▶ Expands to: /DIS ASMT LTERM X520TB00-X520TB05
  ```

#### Application Group Example
After defining group `ITS` via `CMD *GROUP ITS DEFINE DBS(ITB00100, IT 0020%, ITBS)`:
```text
/DBR DBS *ITS NOFEOV
──▶ Expands to: /DBR DBS ITB00100, ITB00200, ITI00200, ITX00201, ITBS NOFEOV
```

---

### TSO Command Reference

Any TSO command processor using the standard `PUTLINE` service for output can be invoked (e.g., `CMD LISTA STATUS HISTORY`, `CMD LISTC EN('IMSVS.RECON1') ALL`, or `CMD %STARTBMP LIST`). Interactive TSO subcommands are not supported from an IMS/VS terminal. Commands run under the authority of the userid assigned to the CMD Online Program.

---

### MVS Command Reference

Routes MVS console commands through the ITS/CMD subsystem interface and returns the response to the IMS/VS terminal. If the default **3-second** response timeout (for non-multiline WTO commands such as JES2 commands) is insufficient, specify a 1-digit timeout in seconds before the MVS command:

```text
──▶──MVS───┬───────────┬──mvs-command-and-operands─────────────────◀
           └──seconds──┘
```

*Examples:* `CMD MVS D C,SS`, `CMD MVS $DA`, `CMD MVS -START DB2`

---

## Control Subcommands (`*`)

Control subcommands are prefixed with an asterisk (`*`) and can be invoked directly or via `CMD *subcommand`.

### `*CONTROL`
Overrides the user profile's IMS format identifier display setting for the scope of the current CLIST (reset upon nested CLIST call or CLIST exit).

```text
──▶──*CONTROL─────┬───────┬─────────────────────────────────────────◀
                  ├─FID───┤
                  └─NOFID─┘
```

* **`FID` / `NOFID`:** Enables or suppresses IMS format identifiers in `/DISPLAY` responses.
* **Return Codes:** `0` (Normal completion), `20` (System error)

### `*DISPLAY`
Sends the remainder of the command line to the IMS/VS terminal using a single IMS DC insert call, regardless of message length or screen size.

```text
──▶──*DISPLAY─────text──────────────────────────────────────────────◀
```

* **Return Codes:** `0` (Normal completion), `20` (System error)

### `*END`
Initiates shutdown processing and normal termination of the CMD Online Program.

```text
──▶──*END───────────────────────────────────────────────────────────◀
```

* **Return Codes:** `0` (Normal completion), `12` (Command authorization failed), `20` (System error)
### `*GROUP`
Lists, defines, alters, or deletes reusable application groups containing predefined resource lists across all 12 IMS/VS resource types.

```text
──▶──*GROUP────┬─group-name─┬───────┬──LIST────┬────────────────────◀
               └─*──────────┘       ├──DELETE──┘
                                    ├──DEFINE──┬────────────────────▶
                                    └──ALTER───┘

   ─▶──┬────────────────────┬──────┬────────────────────┬───────────▶
       │          ┌─────┐   │      │          ┌─────┐   │
       │          ▼     │   │      │          ▼     │   │
       ├───AREA(──name──)───┤      ├────DBD(──name──)───┤
       └───NOAREA───────────┘      └────NODBD───────────┘
       (Repeats similarly for DBS, LINE, LINK, LTERM, MSNAME, NODE, PGM, PSB, RTCODE, TRAN)
```

* **Required:** `group-name` (up to 31 bytes) or `*`
* **Defaults:** For `DEFINE`: `NOAREA`, `NODBD`, `NODBS`, `NOLINE`, `NOLINK`, `NOLTERM`, `NOMSNAME`, `NONODE`, `NOPGM`, `NOPSB`, `NORTCODE`, `NOTRAN`
* **Aliases:** `ADD` (`DEFINE`), `DATABASE` (`DBS`), `NODATABASE` (`NODBS`), `PROGRAM` (`PGM`), `NOPROGRAM` (`NOPGM`)
* **Operands:**
  * `LIST`, `DEFINE`, `ALTER`, `DELETE`: Action to perform on the group.
  * `AREA(name...)` / `NOAREA`, `DBD(name...)` / `NODBD`, `DBS(name...)` / `NODBS`, `LINE(name...)` / `NOLINE`, `LINK(name...)` / `NOLINK`, `LTERM(name...)` / `NOLTERM`, `MSNAME(name...)` / `NOMSNAME`, `NODE(name...)` / `NONODE`, `PGM(name...)` / `NOPGM`, `PSB(name...)` / `NOPSB`, `RTCODE(name...)` / `NORTCODE`, `TRAN(name...)` / `NOTRAN`: Sets or clears the resource name list for each respective IMS resource type.
* **Return Codes:** `0` (Normal completion), `12` (Authorization failed or invalid request), `20` (System error)

---

### `*INIT`
Activates or deactivates the generic resource name facility by building or deleting internal control block tables per resource type.

```text
──▶──*INIT────┬────────┬───┬───────┬───┬───────┬───┬────────┬───────▶
              ├─AREA───┤   ├─DBD───┤   ├─DBS───┤   ├─LINE───┤
              └─NOAREA─┘   └─NODBD─┘   └─NODBS─┘   └─NOLINE─┘

   ─▶───┬────────┬───┬─────────┬───┬──────────┬───┬────────┬────────▶
        ├─LINK───┤   ├─LTERM───┤   ├─MSNAME───┤   ├─NODE───┤
        └─NOLINK─┘   └─NOLTERM─┘   └─NOMSNAME─┘   └─NONODE─┘

   ─▶───┬───────┬───┬───────┬───┬──────────┬───┬────────┬───────────◀
        ├─PGM───┤   ├─PSB───┤   ├─RTCODE───┤   ├─TRAN───┤
        └─NOPGM─┘   └─NOPSB─┘   └─NORTCODE─┘   └─NOTRAN─┘
```

* **Defaults:** Activates all 12 resource types (`AREA`, `DBD`, `DBS`, `LINE`, `LINK`, `LTERM`, `MSNAME`, `NODE`, `PGM`, `PSB`, `RTCODE`, `TRAN`). Prefixing with `NO` (e.g., `NOAREA`) removes the control block table and disables generic matching for that resource type.
* **Aliases:** `DATABASE` (`DBS`), `NODATABASE` (`NODBS`), `PROGRAM` (`PGM`), `NOPROGRAM` (`NOPGM`)
* **Return Codes:** `0` (Normal completion), `12` (Command authorization failed), `20` (System error)

---

### `*MASK`
Lists or sets the wildcard special characters used by the generic resource name facility. Entering `*MASK` without operands displays the current mask settings.

```text
──▶──*MASK──┬──────────────────────┬──┬────────────────────────┬────▶
            └─ALPHA─┬──────────────┤  └─NUMERIC─┬──────────────┤
                    └─(─┬─§────┬─)─┘            └─(─┬─#────┬─)─┘
                        └─mask─┘                    └─mask─┘

   ─▶───────┬─────────────────────────┬───┬────────────────────┬────◀
            └─ALPHANUM─┬──────────────┤   └─ANY─┬──────────────┤
                       └─(─┬─%────┬─)─┘         └─(─┬─*────┬─)─┘
                           └─mask─┘                 └─mask─┘
```

* **Operands & Defaults:**
  * `ALPHA(mask)`: Matches **one** alphabetic character (Default: `§` / blank).
  * `NUMERIC(mask)`: Matches **one** numeric character (Default: `#`).
  * `ALPHANUM(mask)`: Matches **one** alphanumeric character (Default: `%`).
  * `ANY(mask)`: Matches **any number** of characters of any type and terminates mask evaluation (Default: `*`).
* **Return Codes:** `0` (Normal completion), `12` (Command authorization failed), `20` (System error)

---

### `*PROFILE`
Lists, defines, alters, or deletes one or more security and processing option profiles. Profiles are matched by the IMS/VS userid (falling back to the LTERM name if enhanced IMS security is inactive), with specific `USER` profiles taking precedence over prefix-matched `GROUP` profiles.

```text
──▶──*PROFILE────┬─profile-name─┬───┬─────────┬─────┬──LIST────┬────▶
                 └─*────────────┘   ├─USER────┤     ├──DELETE──┘
                                    ├─GROUP───┤     │
                                    ├─DEFAULT─┤     ├──ALTER───┬────▶
                                    └─CURRENT─┘     └──DEFINE──┘

   ─▶──┬─────────────────────────────────────────────────────┬──────▶
       └─MVSCMD─(─┬──NONE──────────────────────────────┬─)───┘
                  ├──ALL───────────────────────────────┤
                  └─┬────────┬─┬───────┬─┬──────┬─┬──────┬─┘
                    └─INFO───┘ └─SYS───┘ └─IO───┘ └─CONS─┘

   ─▶──┬─────────────────────────┬─────┬─────────────────────────┬──▶
       │           ┌────┐        │     │           ┌────┐        │
       │           ▼    │        │     │           ▼    │        │
       ├──CTLCMD(─┬─cmd─┴─)──────┤     ├──IMSCMD(─┬─cmd─┴─)──────┤
       │          └─*─────┘      │     │          └─*─────┘      │
       └──NOCTLCMD───────────────┘     └──NOIMSCMD───────────────┘

   ─▶──┬─────────────────────────┬─────┬───────────────────────────┬▶
       │           ┌────┐        │     └───PCB─(─┬──IO─────────┬─)─┘
       │           ▼    │        │               ├──ALTERNATE──┤
       ├──TSOCMD(─┬─cmd─┴─)──────┤               └──EXPRESS────┘
       │          └─*─────┘      │
       └──NOTSOCMD───────────────┘

   ─▶──┬─────────────────────┬───┬───────────────────────────────┬──▶
       └─MFSMOD(─modname─)───┘   ├─COPY(─copy-destination─)──────┤
                                 └─NOCOPY────────────────────────┘

   ─▶──┬─────────────────┬───┬─────────┬───┬─────────────┬──────────◀
       └─OWNER(─owner─)──┘   ├─NOFID───┤   ├─NOCOUNTER───┤
                             └─FID─────┘   └─COUNTER─────┘
```

* **Required:** `profile-name` (max. 8 bytes) or `*`
* **Defaults:** `LIST`; for `DEFINE` requests: `MVSCMD(NONE)`, `NOCTLCMD`, `NOIMSCMD`, `NOTSOCMD`, `PCB(IO)`, `MFSMOD(DFSMO2)`, `OWNER(&zpcbuser)`, `NOCOPY`, `NOFID`, `NOCOUNTER`
* **Aliases:** `ADD` (`DEFINE`), `FORMATID` (`FID`), `NOFORMATID` (`NOFID`), `CTR`/`GENCTR`/`GENCOUNTER` (`COUNTER`), `NOCTR`/`NOGENCTR`/`NOGENCOUNTER` (`NOCOUNTER`), `MODNAME` (`MFSMOD`)
* **Operands:**
  * `LIST`, `ALTER`, `DEFINE`, `DELETE`: Action to perform on the requested profile(s).
  * `CURRENT`, `DEFAULT`, `USER`, `GROUP`: Limits the operation to the active, default, user-specific, or group-prefix profile.
  * `COPY(lterm)` / `NOCOPY`: Copies terminal output to an additional destination LTERM or disables copying.
  * `COUNT` / `NOCOUNT`: Displays or suppresses the matched resource count of generic wildcard name lists.
  * `CTLCMD(cmd...)` / `NOCTLCMD`: Authorizes one or more `*` control subcommands (or `*` for all) or denies all control subcommands.
  * `FID` / `NOFID`: Displays or suppresses IMS format identifiers in `/DISPLAY` responses.
  * `IMSCMD(cmd...)` / `NOIMSCMD`: Authorizes one or more IMS/VS commands (or `*` for all) or denies all IMS commands.
  * `MFSMOD(modname)`: Sets the MFS Message Output Descriptor used when input originates from an unformatted terminal.

### `*TCMD`
Lists, defines, deletes, holds, or resumes commands scheduled to execute at predefined times and intervals.

#### `*TCMD SET`
```text
──▶──*TCMD──SET──┬─────────────┬─────┬─────────┬────────────────────▶
                 └─ID(─name─)──┘     ├─FORMAT──┤
                                     └─DUMP────┘

   ─▶──┬─────────────────────────┬───┬─────────────────────┬────────▶
       └──DESCRIPTION(─string─)──┘   └──COMMAND(─string─)──┘

   ─▶──┬───────────────────────┬───┬───────────────────────┬────────▶
       ├──DATE(─start─)────────┤   ├──TIME(─start─)────────┤
       └──DATE(─start,─stop─)──┘   └──TIME(─start,─stop─)──┘

   ─▶──┬────────────────────────┬───┬───────────────────┬───────────▶
       └──INTERVAL(─interval─)──┘   └──LIMIT(─number─)──┘

   ─▶──┬───────────────┬───┬─────────────────┬──────────────────────▶
       │      ┌──,──┐  │   │        ┌──,──┐  │
       │      ├──:──┤  │   │        ├──:──┤  │
       │      ▼     │  │   │        ▼     │  │
       └──DAY(───day─)─┘   └──MONTH(───month─)─┘

   ─▶──┬────────────┬─────┬───────────┬─────┬─────────────┬─────────◀
       ├─MONDAY─────┤     ├─WEEKDAY───┤     ├─HOLIDAY─────┤
       ├─TUESDAY────┤     └─WEEKEND───┘     └─NOHOLIDAY───┘
       ├─WEDNESDAY──┤
       ├─THURSDAY───┤
       ├─FRIDAY─────┤
       ├─SATURDAY───┤
       └─SUNDAY─────┘
```

* **Required:** None | **Default:** `ID(name)` auto-generated unique identifier (`1–99999999`)
* **Aliases:** `ACTION`/`CMD` (`COMMAND`), `INTV` (`INTERVAL`), `COUNT` (`LIMIT`), `WORKINGDAY` (`NOHOLIDAY`)
* **Operands:**
  * `SET`: Defines a new timed command request.
  * `ID(name)`: Up to 8-byte identifier (auto-generated if omitted).
  * `DESCRIPTION(string)`: Up to 255 characters of descriptive text (enclose in apostrophes if containing blanks/special characters).
  * `COMMAND(string)`: Up to 94 characters for the command to execute (enclose in apostrophes if containing blanks/special characters).
  * `DATE(start[,stop])`: Start and optional end date formatted as `YY.DDD`, `DDD`, `DD.MM.YY`, or `DD.MM`.
  * `TIME(start[,stop])`: Start and optional end time formatted as `HHMMSS` or `HH:MM:SS`.
  * `INTERVAL(interval)`: Repeat interval formatted as `SSSSS` (omit leading zeros), `HH:MM:SS`, or `MM:SS`.
  * `LIMIT(number)`: Up to 8 digits specifying maximum repetitions within the `TIME` window.
  * `DAY(day...)`: Specific day(s) or ranges of the month (e.g., `DAY(1,2,3)`, `DAY(1:6)`, `DAY(1:6,8:30)`).
  * `MONTH(month...)`: Specific month(s) or ranges of the year (e.g., `MONTH(1:6,8:12)`, `MONTH(JAN,MAI:OCT,12)`).
  * `MONDAY` .. `SUNDAY`, `WEEKDAY`, `WEEKEND`: Restricts execution to specific days of the week.
  * `HOLIDAY` / `NOHOLIDAY`: Restricts execution to holidays only or working days only.
  * `FORMAT` / `DUMP`: Displays a formatted or unformatted hex dump of the timed command queue element (`TCQE`).

#### `*TCMD LIST`
```text
──▶──*TCMD──LIST──┬─ID(─name─)──┬─────┬─────────┬───────────────────◀
                  ├─CURRENT─────┤     ├─FORMAT──┤
                  └─ALL─────────┘     └─DUMP────┘
```

* **Required:** None | **Default:** `ALL`
* **Operands:** `LIST` displays timed requests; `ID(name)` targets a specific entry; `CURRENT` shows the next scheduled event-driven request; `ALL` lists all queued requests; `FORMAT` / `DUMP` controls formatted vs. unformatted output.


```
#### `*TCMD` — `DELETE`, `HALT`, and `RESUME`
```text
──▶──*TCMD──┬─DELETE──┬───┬─ID(─name─)─┬───────────────────────────◀
            ├─HALT────┤   ├─CURRENT────┤
            └─RESUME──┘   └─ALL────────┘
```

* **Required:** None | **Default:** None
* **Operands:**
  * `DELETE`: Deletes one or all timed command requests and removes them from the CMD timer queue.
  * `HALT`: Halts one or all active timed command requests (entries remain on the timer queue until expiration).
  * `RESUME`: Resumes one or all halted timed command requests.
  * `ID(name)`: Specifies the name of the timed command request.
  * `CURRENT`: Targets the current timed command request scheduled as the next event-driven request.
  * `ALL`: Deletes, halts, or resumes all timed command requests.

#### `*TCMD TRACE`
```text
──▶──*TCMD──TRACE───┬───────────────────┬──────────────────────────◀
                    └─LEVEL(─┬─0─────┬)─┘
                             └─level─┘
```

* **Required:** None | **Default:** `LEVEL(0)`
* **Operands:**
  * `TRACE`: Starts and stops the WTO trace at the specified level.
  * `LEVEL(0..4)`: Sets the trace level for the `CMDTT` WTO trace (`0` disables the WTO trace).
* **Return Codes:** `0` (Normal completion), `12` (Command authorization failed or invalid command request), `20` (System error)

#### `*TCMD` Examples
```text
*TCMD ID(TODAY) SET FORMAT TIME(08:00)
      CMD('%TCQE ID(TODAY)') DESC('TODAY, AT 08:00')

*TCMD ID(DAY-1) SET FORMAT TIME(08:00) INTV(24:00:00)
      CMD('%TCQE ID(DAY-1)') DESC('EVERY DAY, AT 08:00')
*TCMD ID(DAY-2) SET FORMAT TIME(08:00) WEEKDAY WEEKEND
      CMD('%TCQE ID(DAY-2)') DESC('EVERY DAY, AT 08:00')

*TCMD ID(7DAY-1) SET FORMAT TIME(08:00) INTV(24:00:00) LIMIT(7)
      CMD('%TCQE ID(7DAY-1)') DESC('7 DAYS, AT 08:00')
*TCMD ID(7DAY-2) SET FORMAT TIME(08:00) LIMIT(7)
      CMD('%TCQE ID(7DAY-2)') DESC('7 DAYS, AT 08:00')
*TCMD ID(7DAY-3) SET FORMAT TIME(08:00,10:00) LIMIT(7)
      CMD('%TCQE ID(7DAY-3)') DESC('7 DAYS, AT 08:00')
*TCMD ID(7DAY-4) SET FORMAT TIME(08:00) DATE(255,261)
      CMD('%TCQE ID(7DAY-4)') DESC('7 DAYS, AT 08:00')
*TCMD ID(7DAY-5) SET FORMAT TIME(08:00,10:00) DATE(255,261)
      CMD('%TCQE ID(7DAY-5)') DESC('7 DAYS, AT 08:00')

*TCMD ID(T08-10-1) SET FORMAT TIME(08:00,10:00) INTV(15:00)
      CMD('%TCQE ID(T08-10-1)')
      DESC('TODAY, BETWEEN 08:00 AND 10:00 IN 15 MIN INTERVAL')

*TCMD ID(T7X08-10) SET FORMAT TIME(08:00) INTV(10:00)
      LIMIT(7) CMD('%TCQE ID(T7X08-10)')
      DESC('TODAY, 7 TIMES STARTING AT 08 WITH 10 MIN INTERVAL')

*TCMD ID(7T08-10.1) SET FORMAT TIME(08:00,10:00) INTV(15:00)
      LIMIT(7) CMD('%TCQE ID(7T08-10.1)')
      DESC('7 DAYS, BETWEEN 08 AND 10 IN 15 MIN INTERVAL')
*TCMD ID(7T08-10.2) SET FORMAT TIME(08:00,10:00) DATE(255,261)
      INTV(15:00) CMD('%TCQE ID(7T08-10.2)')
      DESC('7 DAYS, BETWEEN 08 AND 10 IN 15 MIN INTERVAL')
```

---

### `*TIMEOUT`
Lists or sets the real-time execution timeout limit (in seconds) for function requests running under CMD. Commands exceeding this limit are automatically interrupted.

```text
──▶──*TIMEOUT───┬─────────────────────┬────────────────────────────◀
                ├─LIST────────────────┤
                └─LIMIT(─┬─30───┬─)───┘
                         └─secs─┘
```

* **Required:** None | **Defaults:** `LIST`, `LIMIT(30)`
* **Operands:** `LIMIT(secs)` sets the timeout in seconds; `LIST` displays the current limit.
* **Return Codes:** `0` (Normal completion), `12` (Command authorization failed), `20` (System error)

---

### `*VDELETE`
Deletes one or more variables from the ITS/CMD variable pool.

```text
                 ┌─────┐
                 ▼     │
──▶──*VDELETE──(──name──)───┬──ASIS────┬───────────────────────────◀
                            ├──SHARED──┤
                            └──PROFILE─┘
```

* **Required:** `name` | **Default:** `ASIS`
* **Operands:** `name` (comma- or blank-separated variable names), `SHARED` (shared pool only), `PROFILE` (profile pool only), `ASIS` (searches shared pool first, then profile pool).
* **Return Codes:** `0` (Normal completion), `4` (Variable not found), `20` (System error)
### `*VGET`
Copies one or more variables from the ITS/CMD variable pool into the active CLIST variable pool (creating the CLIST variable if it does not already exist). *(Must be embedded in a CLIST.)*

```text
                 ┌─────┐
                 ▼     │
──▶──*VGET─────(──name──)───┬──ASIS────┬───────────────────────────◀
                            ├──SHARED──┤
                            └──PROFILE─┘
```

* **Required:** `name` | **Default:** `ASIS`
* **Operands:** `name` (comma- or blank-separated variable names), `SHARED` (shared pool), `PROFILE` (profile pool), `ASIS` (shared pool first, then profile pool).
* **Return Codes:** `0` (Normal completion), `4` (Variable not found), `20` (System error)

---

### `*VLIST`
Sequentially retrieves defined CMD variables and copies their type, name, and value into the CLIST variable pool up to the limit specified in `&ZVARIABLES`. *(Must be embedded in a CLIST.)*

```text
──▶──*VLIST────┬──ALL──────┬───────────────────────────────────────◀
               ├──SHARED───┤
               ├──PROFILE──┤
               └──FUNCTION─┘
```

* **Required:** None | **Default:** `ALL`
* **CLIST Output Variables:** Sets `&ZVARIABLES` to the actual count of copied variables and populates suffixed arrays (up to 6 digits without leading zeros): `&ZVARTYPE1..n`, `&ZVARIABLE1..n`, and `&ZVALUE1..n`.
* **Operands:** `ALL` (all pools), `SHARED`, `PROFILE`, `FUNCTION`.
* **Return Codes:** `0` (Normal completion), `4` (Pool variable count exceeds `&ZVARIABLES`), `20` (System error)

---

### `*VPUT`
Saves one or more CLIST variables into the ITS/CMD variable pool so they can be shared across nested CLISTs or separate command requests. *(Must be embedded in a CLIST.)*

```text
                 ┌─────┐
                 ▼     │
──▶──*VPUT─────(──name──)───┬──ASIS────┬───────────────────────────◀
                            ├──SHARED──┤
                            └──PROFILE─┘
```

* **Required:** `name` | **Default:** `ASIS`
* **Operands:**
  * `name`: Comma- or blank-separated variable names.
  * `SHARED`: Saves to the shared pool (or updates an existing profile variable of the same name).
  * `PROFILE`: Saves to the profile pool (moving the variable out of the shared pool if present).
  * `ASIS`: Updates the existing pool location, or creates a new variable in the shared pool if undefined.
* **Return Codes:** `0` (Normal completion), `8` (Attempted update of read-only function variable), `12` (Command authorization failed), `20` (System error)

---

## IMS/VS Message Automation

Every MTO message received by the `DFSAOUE0` exit is matched by its message ID against the ITS/CMD variable pool. Unmatched messages are ignored (or written to `SYSTSPRT` if `&Z$$LOG` is `ON`), while matched messages populate system function variables (`&ZACTION`, `&ZLOG`, `&ZRUN`, and full message text in `&ZCMD`) for the `$$AOI` driver CLIST.

Rules are configured via the `SETMSG` CLIST using the following syntax:

```text
──▶──msgid───┬──────────────────┬──────────────────────────────────▶
             └─CMD(─command─)───┘

   ─▶──────┬───────────────┬──┬───────────────┬────────────────────◀
           └─LOG(─┬─YES─┬)─┘  └─RUN(─┬─YES─┬)─┘
                  └─NO──┘            └─NO──┘
```

* **Required:** None | **Defaults:** `CMD(msgid)`, `LOG(YES)`, `RUN(YES)` | **Aliases:** `ON` (`YES`), `OFF` (`NO`)
* **Operands:**
  * `msgid`: The IMS/VS message ID to intercept for automated operations.
  * `CMD(command)`: Name of the CLIST to execute along with any required operands.
  * `LOG(YES|NO)`: Specifies whether (`YES`) or not (`NO`) the incoming message is logged to `SYSTSPRT`.
  * `RUN(YES|NO)`: Specifies whether (`YES`) or not (`NO`) the associated CLIST is executed.
