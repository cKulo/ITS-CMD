# Appendix A: Automated Operator User Exit (`DFSAOUE0`)

**Source:** [`asm/DFSAOUE0.asm`](../asm/DFSAOUE0.asm)  
**Attributes:** `AMODE 31`, `RMODE ANY`, IMS/VS Control Region Exit

## Overview

`DFSAOUE0` is the IMS/VS Automated Operator Interface (AOI) user exit running inside the IMS Control Region. It intercepts system messages destined for the Master Terminal Operator (MTO) as well as terminal-entered commands, routing copies to alternate destinations (such as the `CMD` WFI BMP) via the User Exit Header Block (`UEHB`).

## Key Mechanisms

1. **Automated Region Bootstrap (`DFS994I`):**
   When IMS finishes startup and issues `DFS994I` (excluding `*CHKPT` restarts), `DFSAOUE0` invokes the internal `DFSCFI` macro to issue `/STA REG $$SETUP`, automatically launching the ITS/CMD region without operator intervention.
2. **Dual Routing Channels (`FLAGMSG` & `FLAGCMD`):**
   * **Message Routing (`UEH1CPYP`):** Copies MTO system messages to the configured message destination (default: transaction `CMD`) using return code `UEHRCIS` (`0`).
   * **Command Routing (`UEH1CMD`):** Copies entered commands and responses to an audit/command destination (default: `HDCOPY`), appending a 20-byte trailer containing the user ID (`CTBUSID`) and VTAM node name (`UEHNODE`).
3. **Dynamic Online Administration via `/LOG`:**
   Because IMS passes `/LOG` commands through the AOI exit, `DFSAOUE0` intercepts `/LOG ... AOI` directives to reconfigure routing targets, toggle flags, and return formatted status responses (`AOI000`) directly to the requesting terminal (`UEHNODE`) formatted with MFS MOD `DFSMO2`.

## Online Operator Commands

| Command | Function |
| :--- | :--- |
| `/LOG ASS AOI CMD <dest>` | Sets the alternate destination for routed commands (default: `HDCOPY`). |
| `/LOG ASS AOI MSG <dest>` | Sets the alternate destination for routed MTO messages (default: `CMD`). |
| `/LOG ASS AOI MOD <modname>` | Sets the MFS Message Output Descriptor used for routed output (default: `DFSMO2`). |
| `/LOG STA AOI CMD \| MSG` | Enables command routing or message routing online. |
| `/LOG STO AOI CMD \| MSG` | Disables command routing or message routing online. |
| `/LOG DIS AOI` | Displays current active/inactive flags, destinations, and MFS MOD name (`AOI000`). |
