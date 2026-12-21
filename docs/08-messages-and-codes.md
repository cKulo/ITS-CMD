# System Messages and Codes



---

### `CMD000E`
**COMMAND TERMINATED nnnnnnnn, R15=x'rc'**


* **Explanation:** CMD has encountered an error while processing one of the following
requests:


  * **BLDL CP:** Linklist directory search for command processor

  * **GETLINE:** Getline request to obtain a logical line from the TSO input stack.

  * **IDENT TT:** Identify (SVC 41) of CMDTT

  * **SCAN1:** Invocation of IKJSCAN for message routed from IMS/VS automated
operator user exit DFSAOUE0

  * **SCAN2:** Invocation of IKJSCAN for message issued from an IMS/VS terminal

  * **SCAN3:** Invocation of IKJSCAN for CMD subcommands


* **System Action:** The CMD Online Program terminates with RC=12.

* **Operator Response:** Notify the system programmer.


---

### `CMD001I`
**NO COMMAND ENTERED**


* **Explanation:** No command was found in the input message.

* **System Action:** None

* **Operator Response:** Enter a valid command.


---

### `CMD002I`
**AUTOSCHED MESSAGE mmmmmmmm TOO LONG**


* **Explanation:** A message, or one or more segments of a message, routed from the
IMS/VS automated operator user exit DFSAOUE0 exceeds the limit of 2048
bytes.

* **System Action:** Processing continues with the truncated input message.

* **Operator Response:** None.


---

### `CMD003I`
**INVALID COMMAND NAME SYNTAX**


* **Explanation:** The command name on the input line has an invalid syntax.

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD004I`
**SHUTDOWN IN PROGRESS**


* **Explanation:** A *END subcommand was entered, and the CMD Online Program has
initiated the shutdown process.

* **System Action:** CMD invokes the $$END driver CLISTS for shutdown processing and
terminates.

* **Operator Response:** None.


---

### `CMD005I`
**CONTROL COMMAND cccccccc NOT RECOGNIZED**


* **Explanation:** An invalid control command was entered in the command line, or the
control command was not defined in the external control command table
(CTL).

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD006I`
**COMAND cccccccc NOT FOUND**


* **Explanation:** The command could not be found neither by searching the link list nor
by an implicit invokation of the EXEC command processor.

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.





---

### `CMD008I`
**TIMEOUT LIMIT REACHED**


* **Explanation:** The specified timout limit was exceeded by the executing request, and
the request was interrupted.

* **System Action:** The request was interupted when the timeout limit was reached.

* **Operator Response:** Verify the reason for the timeout interupt.  If the request was neither
in a wait nor in a loop, the timeout limit may be increased.  A possible
reason may be the invocation of a command processor, which is waiting
for subcommands for further processing.


---

### `CMD009I`
**EXEC PHASE 1 NOT COMPLETED, R15=X'retcode'**


* **Explanation:** The EXEC phase 1 processing has not been completed.

* **System Action:** CMD continues with the next input message.

* **Operator Response:** Notify the system programmer.


---

### `CMD010I`
**CMD IGNORED, SHUTDOWN IN PROGRESS**


* **Explanation:** A command was entered during the shutdown processing of the CMD Online
Program.

* **System Action:** The command is ignored.

* **Operator Response:** None.


---

### `CMD011I`
**INSUFFICIENT AUTHORITY FOR ttt COMMAND cccccccc, PROFILE=pppppppp,
RC=rc**


* **Explanation:** The user entered a command for which he is not authorized. The name ttt
indicates the type of the command, cccccccc is the name of the command,
and pppppppp is the name of the profile used for authorization
checking.

* **System Action:** The command is not executed.

* **Operator Response:** Reenter a command for which you are authorized.


---

### `CMD012I`
**COMMAND COMPLETED**


* **Explanation:** The command processing was completed.

* **System Action:** None.

* **Operator Response:** None.





---

### `CMD030I`
**UNABLE TO ESTABLISH ESTAE ENVIRONMENT**


* **Explanation:** The CMD Online Program could not establish the recovery environment.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD031E`
**INVALID PCB LIST, EXECUTION TERMINATED**


* **Explanation:** An invalid PSB was passed to the CMD Online Program.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD032E`
**BAD RETURN CODE FROM CMDIX, EXECUTION TERMINATED**


* **Explanation:** An invalid return code was passed from the initialization exit CMDIX.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD033E`
**CMDIX INITIALIZATION ERROR, EXECUTION TERMINATED**


* **Explanation:** A return code of 8 was passed from the initialization exit CMDIX,
indicating that installation setup was not successful.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD034E`
**INVALID APF ROUTINES, EXECUTION TERMINATED**


* **Explanation:** The initialization exit CMDIX has passed the address of the APF
routines, but CMD could not obtain or release APF authorization.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD035E`
**TSO/E ENVIRONMENT REQUIRED, EXECUTION TERMINATED**


* **Explanation:** The CMD Online Program was not started under the control of the TSO/E
terminal monitor program IKJEFT01.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD036E`
**TSO/E VERSION 1 RELEASE 4 IS A PREREQUISITE FOR CMD**


* **Explanation:** The CMD Online Program was started, but the current version of TSO/E is
not TSO/E Version 1 Release 4 or a subsequent release.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD037E`
**OPEN FAILED FOR FILE SYSPROC, EXECUTION TERMINATED**


* **Explanation:** During initialization of the CMD Online Program a open request is
performed for file SYSPROC and failed, because no SYSPROC DD statment
was not supplied in the started task procedure.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD038E`
**MEMBER nnnn NOT FOUND IN SYSPROC, EXECUTION TERMINATED**


* **Explanation:** The value of nnnn represents the name of a required driver CLIST, which
cannot be found during CMD startup processing.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD039E`
**IDENTIFY OF CMDGCPPL FAILED, EXECUTION TERMINATED**


* **Explanation:** Identify SVC failed for CMDGCPPL. This program is required to obtain
the addresses of some TSO control blocks.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD040E`
**CMDGCPPL FAILED, EXECUTION TERMINATED**


* **Explanation:** CMDGCPPL execution was unsuccessful.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `CMD049I`
**SUBSYSTEM INITIALIZATION NOT REQUESTED**


* **Explanation:** The initialization of the CMD subsystem was not requested. The
initialization exit CMDIX has set the field $IXPSSNM to blanks.

* **System Action:** The CMD subsystem required for the MVS Command Support Facility is not
initialized. Command response to MVS commands are not available to
display on the IMS/VS terminal.  The CMD Online Program continues
without the CMD subsystem component.

* **Operator Response:** None.


---

### `CMD050E`
**UCM LOOKUP FOR SUBSYSTEM CONSOLE FAILED**


* **Explanation:** During the initialization of the CMD subsystem component, an internal
error was detected, while locating the UCM for the subsystem allocatable
console.

* **System Action:** The CMD Online Program continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD051A`
**SUBSYSTEM ssnm ACTIVE, SHOULD REUSE(Y,N) OR SHARE(S) ??**


* **Explanation:** During initialization of the CMD subsystem component, a SSCT with the
subsystem identifier ssnm is found for an active subsystem.

* **System Action:** The CMD Online Program waits for a valid operator reply.

* **Operator Response:** Enter


  * **Y:** to reuse the active subsystem.
:note.Specify Y only, if a previous CMD Online Program resource
cleanup has failed without terminating the CMD subsystem component.

  * **N:** to abort the initialization of the CMD subsystem component.

  * **S:** to share the active subsystem.



---

### `CMD052I`
**SHARING ACTIVE SUBSYSTEM**


* **Explanation:** The operator requested, that the CMD Online Program should share an
active CMD subsystem component.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `CMD053I`
**REUSING ACTIVE SSCT FOR SUBSYSTEM INITIALIZATION**


* **Explanation:** The operator requested, that the CMD Online Program should reuse an
active CMD subsystem component.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `CMD054I`
**DYNAMIC SSCT BUILT**


* **Explanation:** CMD subsystem initialization was requested, but no subsystem definition
was found for the CMD subsystem. The CMD Online Program built a SSCT for
the CMD subsystem.  Provide an entry in the subsystem name table to
prevent the dynamic SSCT to be built.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `CMD055I`
**OBTAIN AUTHORITY OF CONSOLE FAILED**


* **Explanation:** The subsystem console service routine was invoked, and the console
authority for the subsystem console was not returned.

* **System Action:** Initialization continues.

* **Operator Response:** Notify the system programmer.

:dt.CMD056I
:dd
OADCAST WTOS TO SUBSYSTEMS FAILED

* **Explanation:** The number of subsystems requesting broadcast messages could not be
increased during dynamic definition of the CMD subsytem component.
Provide an entry in the subsystem name table to prevent the dynamic SSCT
to be built.

* **System Action:** Initialization continues.

* **Operator Response:** Notify the system programmer.


---

### `CMD057I`
**ALLOCATION OF SUBSYSTEM CONSOLE FAILED**


* **Explanation:** The subsystem console service routine was invoked, but the allocation
of the subsystem console failed.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD058I`
**NO AVAILABLE SUBSYSTEM CONSOLE FOUND**


* **Explanation:** The subsystem console service routine was invoked, but there is no
available subsystem console.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD059I`
**CMD SUBSYSTEM INITIALIZATION FAILED**


* **Explanation:** An error during the CMD subsystem initialization has occured.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD060I`
**CMD SUBSYSTEM DISCONNECTED**


* **Explanation:** The CMD subsystem component was disconnected during normal termination
processing of the CMD Online Program.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD061I`
**SUBSYSTEM CONSOLE RELEASED**


* **Explanation:** The subsystem console service routine was invoked to release the
subsystem console.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD062I`
**SUBSYSTEM CONSOLE ALLOCATED, ID=conid**


* **Explanation:** The subsystem console service routine was invoked to allocate a
subsystem console. The field conid is the identifier of the subsytem
console aquired for the CMD subsystem component.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD063I`
**LOAD FAILED FOR SUBSYSTEM MODULE nnnnnnnn**


* **Explanation:** The CMD Subsystem Support Module nnnnnnnn could not be found during
initialization of the CMD subsystem component.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD064I`
**CMD SUBSYSTEM ACTIVE, SUBSYSTEM NAME=ssnm**


* **Explanation:** The CMD subsystem component was successfully initialized and is now
available for the CMD MVS Command Support Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD065I`
**BAD RETURN CODE FROM IEAVG100, RC=rc**


* **Explanation:** The Subsystem console service routine was invoked and returned an
unexpected return code.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `CMD066I`
**RELEASE OF SUBSYSTEM CONSOLE FAILED, RC=rc**


* **Explanation:** During initialization or termination processing of the CMD subsystem
component the subsystem console service routine was invokde to release
the CMD subsystem console, but the request failed.

* **System Action:** Termination or initialization continues without the CMD subsystem
component.

* **Operator Response:** Notify the system programmer.


---

### `CMD067I`
**SUBSYSTEM RESOURCE CLEANUP COMPLETED**


* **Explanation:** The CMD subsystem component is now inactive. The message is issued from
the CMD Online Program after normal shutdown processing has completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD068I`
**CMD SUBSYSTEM DISCONNECTED BY ERROR RECOVERY ROUTINE**


* **Explanation:** The CMD subsystem component was disconnected during abnormal termination
of the CMD Online Program.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD069I`
**CMD SUBSYSTEM CONSOLE RELEASED BY ERROR RECOVERY ROUTINE**


* **Explanation:** The subsystem console service routine was invoked by the error recovery
routine to release the subsystem console.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD070I`
**RESOURCE CLEANUP COMPLETED BY ERROR RECOVERY ROUTINE**


* **Explanation:** The recovery routine received control during abnormal termination
of the CMD Online Program. This message is issued after all termination
function has completed normaly.

* **System Action:** 
* **Operator Response:** ---

### `CMD071E`
**CMDESTAE SYMPTOM DUMP OUTPUT**


* **Explanation:** The error recovery routine received control during abnormal termination
of the CMD Online Program. The message shows the current PSW and
general register contents.

* **System Action:** The CMD Online Program terminates abnormaly.

* **Operator Response:** Notify the system porgrammer.


---

### `CMD072A`
**IMS/VS WTOR DFS996I MISSING**


* **Explanation:** The CMD Time Initiated Command Facility was customized to use OS REPLY
commands in response to the IMS/VS WTOR, but message DFS996I was not
outstanding.

* **System Action:** The time initiated command is not executed.

* **Operator Response:** Verify the reason for this situation. If necessary, reenter the ignored
time initiated command, after the problem is resolved.


---

### `CMD073A`
**IMS/VS HAS NO OUTSTANDING WTOR**


* **Explanation:** The CMD Time Initiated Command Facility was customized to use OS REPLY
commands in response to the IMS/VS WTOR, but no IMS/VS WTOR could be
found.

* **System Action:** The time initiated command is not executed.

* **Operator Response:** Verify the reason for this situation. If necessary, reenter the ignored
time initiated command, after the problem is resolved.


---

### `CMD074`
**$TCQE REMOVED FROM REQUEST QUEUE, ID=name

STIMER SET, ID=name

DEQUEUE $TCQE FROM TIMER QUEUE: previous  current  next

ENQUEUE $TCQE ON TIMER QUEUE: previous  current  next**


* **Explanation:** The *TCMD trace was activated.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD099I`
**SHUTDOWN COMPLETED**


* **Explanation:** The shutdown processing scheduled by the CMD Online Program has been
completed.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** None.


---

### `CMD100I`
**IMS/VS IS TERMINATING**


* **Explanation:** The CMD Modify Program issued a SYNC DL/1 call and received a
status code of XD.

* **System Action:** The CMD Modify Program terminates.

* **Operator Response:** None.


---

### `CMD101I`
**STOP COMMAND RECEIVED, CMD MODIFY TASK IS TERMINATING**


* **Explanation:** The system operator entered a STOP command for the CMD Modify Program.

* **System Action:** The CMD Modify Program terminates.

* **Operator Response:** None.


---

### `CMD102I`
**START CIB NOT FREED**


* **Explanation:** The CMD Modify Program detected an internal error during CIB chain
processing.

* **System Action:** Processing continues.

* **Operator Response:** Notify the system programmer.


---

### `CMD103I`
**CMD MODIFY TASK IS WAITING FOR REQUESTS**


* **Explanation:** The CMD Modify Program is initialized and ready for processing of
OS MODIFY and STOP commands.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD201I`
**NO SUCH COMMAND**


* **Explanation:** The command entered was not a valid IMS/VS command.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD202I`
**COMMAND NOT ALLOWED FOR AOI**


* **Explanation:** The command entered was not an IMS/VS command available for automated
operator programs.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD203I`
**COMMAND SECURITY VIOLATION**


* **Explanation:** The command entered was not allowed for the transaction code of the CMD
Online Program.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer, if you need to issue the command.


---

### `CMD204I`
**COMMAND SYSTEM ERROR**


* **Explanation:** The CMD Online Program issued a CMD DL/1 call and received a status
code indicating, that an IMS/VS system error had occured during
the processing of the issued command.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the command. Notify the system programmer, if the error
condition occurs again.


---

### `CMD205I`
**COMMAND COMPLETED**


* **Explanation:** The CMD Online Program issued a CMD DL/1 call but no response messages
were generated by the IMS/VS system.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD205E`
**INSUFFICIENT SPACE IN WKAP TO BUILD EXCEPTION RESPONSE**


* **Explanation:** The CMD Online Program issued a CMD DL/1 call, and the command was
processed, but resulted in a exeption response that could not be built,
because of an insufficient amount of WKAP buffer space available.

* **System Action:** None.

* **Operator Response:** Notify the system programmer to increase the WKAP buffer if necessary.


---

### `CMD206E`
**CANNOT ISSUE COMMAND, IOAREA SIZE IS INSUFFICIENT**


* **Explanation:** The CMD Online Program cannot expand an IMS/VS command with generic
name specification in the resource name list, because the length of the
command without the resource name list exceeds the length of the generic
command buffer.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD207E`
**CANNOT ISSUE COMMAND, GROUP gggggggg NOT FOUND**


* **Explanation:** The CMD Online Program cannot expand an IMS/VS command with an
application group name specification in the resource name list,
because the application group is not defined.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD208I`
**GENERIC NAME LIST EXPANDED TO nnnnn NAME(S)**


* **Explanation:** The CMD Online Program has expanded an IMS/VS command with an
application group name or generic name specification in the resource
name list, and nnnnn shows the number of recource names in the expanded
command.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD301I`
**nnnnn TABLE INITIALIZED, TOTAL COUNT:    cccc**


* **Explanation:** The *INIT subcommand has completed, and cccc is the total number of
recource names for the resource type nnnnn available for CMD Generic
Resource Name Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD302I`
**nnnnn TABLE INITIALIZATION FAILED**


* **Explanation:** The *INIT subcommand has completed, but the resource class nnnnn is
unavailable for the CMD Generic Resource Name Facility.  This may or may
not an exceptional condition, and depends on the IMS/VS features
installed.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD401I`
**MASK BYTE FOR aaaaaa CHARACTER(S) IS c**


* **Explanation:** This message shows the special characters used for the CMD Generic
Resource Name Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD501I`
**NO APPLICATION GROUPS DEFINED**


* **Explanation:** The *GROUP subcommand could not be list, alter or delete the specified
group, because no group was currently defined.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD502I`
**APPLICATION GROUP gggggggg NOT FOUND**


* **Explanation:** The *GROUP subcommand could not be list, alter or delete the specified
group, because the group was not defined.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD503I`
**APPLICATION GROUP gggggggg ADDED/ALTERED/DELETED**


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD504I`
**INFORMATION FOR APPLICATION GROUP gggggggg**


* **Explanation:** The application group specification are listed now for the group
gggggggg.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD506I`
**INVALID GROUP NAME gggggggg**


* **Explanation:** The application group name specified has invalid syntax.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD507I`
**NO APPLICATION GROUP LISTED

APPLICATION GROUP gggggggg NOT LISTED**


* **Explanation:** The list request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD508I`
**NO APPLICATION GROUP DELETED

APPLICATION GROUP gggggggg NOT DELETED**


* **Explanation:** The delete request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD509I`
**APPLICATION GROUP gggggggg NOT ALTERED**


* **Explanation:** The alter request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD510I`
**APPLICATION GROUP gggggggg ALREADY EXISTS**


* **Explanation:** A duplicate application group name was defined for a new group.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD601I`
**TIMEOUT LIMIT IS hh:mm:ss:th**


* **Explanation:** hh:mm:ss:th shows the timeout limit for the CMD Command
Timeout Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD602I`
**NEW TIMEOUT LIMIT SET TO hh:mm:ss:th**


* **Explanation:** A new timeout limit was set by the *TIMEOUT subcommand.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD801I`
**NO PROFILE DEFINED

NO DEFAULT PROFILE DEFINED**


* **Explanation:** The command did not complete, because no profile or no default profile
is available.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `CMD802I`
**PROFILE pppppppp NOT FOUND

NO CURRENT PROFILE FOUND**


* **Explanation:** The command did not complete, because the profile pppppppp or the
default profile is not available.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD803I`
**PROFILE pppppppp ADDED/REPLACED/DELETED**


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD804I`
**PROFILE pppppppp WAS IN USE, CHANGED TO CURRENT DEFAULT PROFILE**


* **Explanation:** A delete request for the current profile was in progress, and the
default profile was used for further authority checking.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD804W`
**PROFILE pppppppp WAS IN USE, NO CURRENT DEFAULT PROFILE AVAILABLE**


* **Explanation:** A delete request for the current profile was in progress, but no default
profile was used for further authority checking.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD806I`
**INVALID PROFILE NAME pppppppp**


* **Explanation:** The profile name specified has invalid syntax.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD807I`
**NO PROFILE LISTED

PROFILE pppppppp NOT LISTED**


* **Explanation:** The list request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD808I`
**NO PROFILE DELETED

PROFILE pppppppp NOT DELETED**


* **Explanation:** The delete request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD809I`
**PROFILE pppppppp NOT ADDED**


* **Explanation:** The add request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD810I`
**PROFILE pppppppp ALREADY EXISTS

DEFAULT PROFILE ALREADY EXISTS**


* **Explanation:** A duplicate profile name was defined for a new group.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `CMD811I`
**PROFILE pppppppp NOT ALTERED

NO PROFILE ALTERED**


* **Explanation:** The alter request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `CMD812I`
**PROFILE pppppppp NOT FOUND

DEFAULT PROFILE NOT FOUND

NO CURRENT PROFILE AVAILABLE**


* **Explanation:** A list, alter, or delete request failed, because the requested profile
could not be found.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `CMD900A`
**CMDTT TASK HAS ABENDED, *TCMD UNAVAILABLE**


* **Explanation:** The CMDTT subtask is unavailable after an abnormal termination. No more
time initiated command processing is done.

* **System Action:** The CMD Online Program continues without the Time Initiated Command
Facility.

* **Operator Response:** Restart the CMD Online Program to make the Time Initiated Command
Facility available.


---

### `CMD901I`
**NO $TCQE FOUND ON QUEUE

NO CURRENT $TCQE**


* **Explanation:** The requested function failed, because there is no $TCQE on the
timer queue.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `CMD902I`
**$TCQE ID=nnnnnnnn NOT FOUND**


* **Explanation:** The requested function failed, because the $TCQE identified by the
name nnnnnnnn could not be found on the timer queue.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `CMD903I`
**$TCQE ID=nnnnnnnn HELD/RESUMED/DELETED**


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `CMD904I`
**DUPPLICATE REQUEST ID; $TCQE id=nnnnnnnn**


* **Explanation:** A duplicate request id was defined for a new $TCQE.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD905I`
**KEYWORD CURRENT/ALL INVALID WITH SET**


* **Explanation:** A request to add a new $TCQE was entered with the CURRENT or ALL
keyword.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD906I`
**COMMAND INCOMPLETED; ENTER ID(..), CURRENT, OR ALL**


* **Explanation:** A *TCMD subcommand was entered without identification of a $TCQE,
which is to be listed, halted or resumed.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `CMD907I`
**$TCQE ID=nnnnnnnn DELETE IN PROGRESS**


* **Explanation:** A delete request for the current active $TCQE was issued.

* **System Action:** The $TCQE was removed from the queue, after some system service
requests has been completed.

* **Operator Response:** None.


---

### `CMD908I`
**$TCMD IS UNAVAILABLE**


* **Explanation:** The requested function is not available.

* **System Action:** APF authorization is required for the Time Initiated Command Facility,
but APF authority is not available.

* **Operator Response:** None.


---

### `CMD1001I`
**/DISPLAY SUBSYS COMMAND SECURITY VIOLATION**


* **Explanation:** The ITS/CMD has insufficient command authority to process the *SSR
command.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `CMD1002I`
**LOAD FAILED FOR DB2 CAF LANGUAGE INTERFACE MODULE nnnnnnnn**


* **Explanation:** The DB2 call attach facility language interface module could not
be loaded.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `CMD1003I`
**DB2 CAF ERROR DETECTED, RETURN CODE=aa REASON CODE=bb**


* **Explanation:** An error was reported from the DB2 call attach facility.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `CMD1010I`
**SUBSYSTEM STOPPED, COMMAND REJECTED**


* **Explanation:** The external subsystem identified by the CRC is stopped.

* **System Action:** The command was ignored.

* **Operator Response:** None.


---

### `CMD1018I`
**SPECIFIED COMMAND RECOGNITION CHARACTER NOT FOUND**


* **Explanation:** The CRC is not valid for identification of an external subsystem.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.
.*


