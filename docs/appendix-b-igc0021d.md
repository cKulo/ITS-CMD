## Three-Tier Security & Integrity Validation

Before modifying the caller's `RBOPSW` or `JSCBOPTS`, `IGC0021D` traverses `RBLINK` to inspect the caller's Request Block (`RB`) and evaluates three security tiers in order:

1. **Already Privileged Caller (`RBOPSW` / `JSCBOPTS`):**  
   If the caller is already executing in Supervisor State, Key 0–7, or with `JSCBAUTH` enabled, `RACROUTE` is bypassed and execution branches directly to `PRIVLGD`.
2. **Trusted System Storage Origin (`CVTSMEXT` & `GDA`):**  
   The SVC extracts the 31-bit instruction address from `RBOPSW+4` and checks via `BETWEEN` whether the `SVC` instruction resides in protected common/LPA storage (`MLPA`, `FLPA`, `PLPA`, `EPLPA`, `EFLPA`, `EMLPA`, `CSA`, or `ECSA`). Because placing code into these system areas requires privileged systems programming authority (such as an IPL with `CLPA`), callers originating from these regions also bypass RACF and branch directly to `PRIVLGD`.
3. **RACF Authorization for Private-Area Callers (`RACROUTE REQUEST=AUTH`):**  
   If the caller executes from unprivileged private storage (such as an IMS BMP region), `IGC0021D` allocates a reentrant work area via `GETMAIN` and verifies at least `READ` access to resource `IGC0021D` in `CLASS=APPL` before granting privileges.

## Register Interface

### Entry (`R0` Bit Flags)
The low-order 6 bits of `R0` control PSW key, execution mode, and APF state in a single call:

| Bits (`Byte 3`) | Value | Action |
| :--- | :---: | :--- |
| `..10....` | `KEY=ZERO` | Clears PSW key bits in `RBOPSW+1` (sets Key 0). |
| `..11....` | `KEY=NZERO` | Restores user protection key from `TCBPKF`. |
| `....01..` | `MODE=PROB` | Sets Problem State bit (`X'01'`) in `RBOPSW+1`. |
| `....11..` | `MODE=SUP` | Clears Problem State bit in `RBOPSW+1` (Supervisor State). |
| `......10` | `APF=ASIS` | Leaves `JSCBAUTH` unchanged. |
| `......01` | `APF=ON` | Sets `JSCBAUTH` in `JSCBOPTS`. |
| `......00` | `APF=OFF` | Clears `JSCBAUTH` in `JSCBOPTS`. |

### Return (`R15` Return Codes)
* **`00`:** User authorized and requested state applied.
* **`04`:** RACF resource not defined or authorization check failed (original RACF return code saved in `R0`).
