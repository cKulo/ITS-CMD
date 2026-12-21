# System Messages and Codes



---

### `\`
****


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

### `\`
****


* **Explanation:** No command was found in the input message.

* **System Action:** None

* **Operator Response:** Enter a valid command.


---

### `\`
****


* **Explanation:** A message, or one or more segments of a message, routed from the
IMS/VS automated operator user exit DFSAOUE0 exceeds the limit of 2048
bytes.

* **System Action:** Processing continues with the truncated input message.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The command name on the input line has an invalid syntax.

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** A *END subcommand was entered, and the CMD Online Program has
initiated the shutdown process.

* **System Action:** CMD invokes the $$END driver CLISTS for shutdown processing and
terminates.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** An invalid control command was entered in the command line, or the
control command was not defined in the external control command table
(CTL).

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The command could not be found neither by searching the link list nor
by an implicit invokation of the EXEC command processor.

* **System Action:** The input is ignored.

* **Operator Response:** Reenter the correct command.





---

### `\`
****


* **Explanation:** The specified timout limit was exceeded by the executing request, and
the request was interrupted.

* **System Action:** The request was interupted when the timeout limit was reached.

* **Operator Response:** Verify the reason for the timeout interupt.  If the request was neither
in a wait nor in a loop, the timeout limit may be increased.  A possible
reason may be the invocation of a command processor, which is waiting
for subcommands for further processing.


---

### `\`
****


* **Explanation:** The EXEC phase 1 processing has not been completed.

* **System Action:** CMD continues with the next input message.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** A command was entered during the shutdown processing of the CMD Online
Program.

* **System Action:** The command is ignored.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The user entered a command for which he is not authorized. The name ttt
indicates the type of the command, cccccccc is the name of the command,
and pppppppp is the name of the profile used for authorization
checking.

* **System Action:** The command is not executed.

* **Operator Response:** Reenter a command for which you are authorized.


---

### `\`
****


* **Explanation:** The command processing was completed.

* **System Action:** None.

* **Operator Response:** None.





---

### `\`
****


* **Explanation:** The CMD Online Program could not establish the recovery environment.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** An invalid PSB was passed to the CMD Online Program.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** An invalid return code was passed from the initialization exit CMDIX.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** A return code of 8 was passed from the initialization exit CMDIX,
indicating that installation setup was not successful.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The initialization exit CMDIX has passed the address of the APF
routines, but CMD could not obtain or release APF authorization.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD Online Program was not started under the control of the TSO/E
terminal monitor program IKJEFT01.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD Online Program was started, but the current version of TSO/E is
not TSO/E Version 1 Release 4 or a subsequent release.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** During initialization of the CMD Online Program a open request is
performed for file SYSPROC and failed, because no SYSPROC DD statment
was not supplied in the started task procedure.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The value of nnnn represents the name of a required driver CLIST, which
cannot be found during CMD startup processing.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** Identify SVC failed for CMDGCPPL. This program is required to obtain
the addresses of some TSO control blocks.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** CMDGCPPL execution was unsuccessful.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The initialization of the CMD subsystem was not requested. The
initialization exit CMDIX has set the field $IXPSSNM to blanks.

* **System Action:** The CMD subsystem required for the MVS Command Support Facility is not
initialized. Command response to MVS commands are not available to
display on the IMS/VS terminal.  The CMD Online Program continues
without the CMD subsystem component.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** During the initialization of the CMD subsystem component, an internal
error was detected, while locating the UCM for the subsystem allocatable
console.

* **System Action:** The CMD Online Program continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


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

### `\`
****


* **Explanation:** The operator requested, that the CMD Online Program should share an
active CMD subsystem component.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The operator requested, that the CMD Online Program should reuse an
active CMD subsystem component.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** CMD subsystem initialization was requested, but no subsystem definition
was found for the CMD subsystem. The CMD Online Program built a SSCT for
the CMD subsystem.  Provide an entry in the subsystem name table to
prevent the dynamic SSCT to be built.

* **System Action:** Initialization continues.

* **Operator Response:** None.


---

### `\`
****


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

### `\`
****


* **Explanation:** The subsystem console service routine was invoked, but the allocation
of the subsystem console failed.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The subsystem console service routine was invoked, but there is no
available subsystem console.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** An error during the CMD subsystem initialization has occured.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD subsystem component was disconnected during normal termination
processing of the CMD Online Program.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The subsystem console service routine was invoked to release the
subsystem console.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The subsystem console service routine was invoked to allocate a
subsystem console. The field conid is the identifier of the subsytem
console aquired for the CMD subsystem component.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CMD Subsystem Support Module nnnnnnnn could not be found during
initialization of the CMD subsystem component.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD subsystem component was successfully initialized and is now
available for the CMD MVS Command Support Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The Subsystem console service routine was invoked and returned an
unexpected return code.

* **System Action:** Initialization continues without the CMD subsystem component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** During initialization or termination processing of the CMD subsystem
component the subsystem console service routine was invokde to release
the CMD subsystem console, but the request failed.

* **System Action:** Termination or initialization continues without the CMD subsystem
component.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD subsystem component is now inactive. The message is issued from
the CMD Online Program after normal shutdown processing has completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CMD subsystem component was disconnected during abnormal termination
of the CMD Online Program.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The subsystem console service routine was invoked by the error recovery
routine to release the subsystem console.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The recovery routine received control during abnormal termination
of the CMD Online Program. This message is issued after all termination
function has completed normaly.

* **System Action:** 
* **Operator Response:** ---

### `\`
****


* **Explanation:** The error recovery routine received control during abnormal termination
of the CMD Online Program. The message shows the current PSW and
general register contents.

* **System Action:** The CMD Online Program terminates abnormaly.

* **Operator Response:** Notify the system porgrammer.


---

### `\`
****


* **Explanation:** The CMD Time Initiated Command Facility was customized to use OS REPLY
commands in response to the IMS/VS WTOR, but message DFS996I was not
outstanding.

* **System Action:** The time initiated command is not executed.

* **Operator Response:** Verify the reason for this situation. If necessary, reenter the ignored
time initiated command, after the problem is resolved.


---

### `\`
****


* **Explanation:** The CMD Time Initiated Command Facility was customized to use OS REPLY
commands in response to the IMS/VS WTOR, but no IMS/VS WTOR could be
found.

* **System Action:** The time initiated command is not executed.

* **Operator Response:** Verify the reason for this situation. If necessary, reenter the ignored
time initiated command, after the problem is resolved.


---

### `\`
****


* **Explanation:** The *TCMD trace was activated.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The shutdown processing scheduled by the CMD Online Program has been
completed.

* **System Action:** The CMD Online Program terminates.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CMD Modify Program issued a SYNC DL/1 call and received a
status code of XD.

* **System Action:** The CMD Modify Program terminates.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The system operator entered a STOP command for the CMD Modify Program.

* **System Action:** The CMD Modify Program terminates.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CMD Modify Program detected an internal error during CIB chain
processing.

* **System Action:** Processing continues.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The CMD Modify Program is initialized and ready for processing of
OS MODIFY and STOP commands.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The command entered was not a valid IMS/VS command.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The command entered was not an IMS/VS command available for automated
operator programs.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The command entered was not allowed for the transaction code of the CMD
Online Program.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer, if you need to issue the command.


---

### `\`
****


* **Explanation:** The CMD Online Program issued a CMD DL/1 call and received a status
code indicating, that an IMS/VS system error had occured during
the processing of the issued command.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the command. Notify the system programmer, if the error
condition occurs again.


---

### `\`
****


* **Explanation:** The CMD Online Program issued a CMD DL/1 call but no response messages
were generated by the IMS/VS system.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CMD Online Program issued a CMD DL/1 call, and the command was
processed, but resulted in a exeption response that could not be built,
because of an insufficient amount of WKAP buffer space available.

* **System Action:** None.

* **Operator Response:** Notify the system programmer to increase the WKAP buffer if necessary.


---

### `\`
****


* **Explanation:** The CMD Online Program cannot expand an IMS/VS command with generic
name specification in the resource name list, because the length of the
command without the resource name list exceeds the length of the generic
command buffer.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The CMD Online Program cannot expand an IMS/VS command with an
application group name specification in the resource name list,
because the application group is not defined.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The CMD Online Program has expanded an IMS/VS command with an
application group name or generic name specification in the resource
name list, and nnnnn shows the number of recource names in the expanded
command.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The *INIT subcommand has completed, and cccc is the total number of
recource names for the resource type nnnnn available for CMD Generic
Resource Name Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The *INIT subcommand has completed, but the resource class nnnnn is
unavailable for the CMD Generic Resource Name Facility.  This may or may
not an exceptional condition, and depends on the IMS/VS features
installed.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** This message shows the special characters used for the CMD Generic
Resource Name Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The *GROUP subcommand could not be list, alter or delete the specified
group, because no group was currently defined.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The *GROUP subcommand could not be list, alter or delete the specified
group, because the group was not defined.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The application group specification are listed now for the group
gggggggg.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The application group name specified has invalid syntax.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The list request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** The delete request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** The alter request for group gggggggg did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** A duplicate application group name was defined for a new group.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** hh:mm:ss:th shows the timeout limit for the CMD Command
Timeout Facility.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** A new timeout limit was set by the *TIMEOUT subcommand.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The command did not complete, because no profile or no default profile
is available.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The command did not complete, because the profile pppppppp or the
default profile is not available.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** A delete request for the current profile was in progress, and the
default profile was used for further authority checking.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** A delete request for the current profile was in progress, but no default
profile was used for further authority checking.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The profile name specified has invalid syntax.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The list request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** The delete request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** The add request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** A duplicate profile name was defined for a new group.

* **System Action:** The command was not executed.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The alter request for profile pppppppp did not complete.

* **System Action:** None.

* **Operator Response:** See preceeding messages for the reason and reenter the correct command.


---

### `\`
****


* **Explanation:** A list, alter, or delete request failed, because the requested profile
could not be found.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The CMDTT subtask is unavailable after an abnormal termination. No more
time initiated command processing is done.

* **System Action:** The CMD Online Program continues without the Time Initiated Command
Facility.

* **Operator Response:** Restart the CMD Online Program to make the Time Initiated Command
Facility available.


---

### `\`
****


* **Explanation:** The requested function failed, because there is no $TCQE on the
timer queue.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The requested function failed, because the $TCQE identified by the
name nnnnnnnn could not be found on the timer queue.

* **System Action:** None.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** The requested function has been completed.

* **System Action:** None.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** A duplicate request id was defined for a new $TCQE.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** A request to add a new $TCQE was entered with the CURRENT or ALL
keyword.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** A *TCMD subcommand was entered without identification of a $TCQE,
which is to be listed, halted or resumed.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.


---

### `\`
****


* **Explanation:** A delete request for the current active $TCQE was issued.

* **System Action:** The $TCQE was removed from the queue, after some system service
requests has been completed.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The requested function is not available.

* **System Action:** APF authorization is required for the Time Initiated Command Facility,
but APF authority is not available.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The ITS/CMD has insufficient command authority to process the *SSR
command.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The DB2 call attach facility language interface module could not
be loaded.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** An error was reported from the DB2 call attach facility.

* **System Action:** The command was ignored.

* **Operator Response:** Notify the system programmer.


---

### `\`
****


* **Explanation:** The external subsystem identified by the CRC is stopped.

* **System Action:** The command was ignored.

* **Operator Response:** None.


---

### `\`
****


* **Explanation:** The CRC is not valid for identification of an external subsystem.

* **System Action:** The command was ignored.

* **Operator Response:** Reenter the correct command.
.*


