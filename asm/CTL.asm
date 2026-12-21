CTL      TITLE '***   CMD  EXTERNAL CONTROL COMMAND TABLE   ***'
CTL      CSECT
         DC    A(TABLE)
         DC    C'---'
         DC    C' EXTERNAL CONTROL COMMAND TABLE '
         DC    C' &SYSDATE '
         DC    C' &SYSTIME '
         DC    C'---'
         SPACE 3
TABLE    DS    0A
         DC    CL8'INIT'
         DC    AL1($CTL1CIT+$CTL1IGN)
         DC    X'000000'
         DC    V(CTLINIT)
*
         DC    CL8'MASK'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLMASK)
*
         DC    CL8'GROUP'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLGROUP)
*
         DC    CL8'TIMEOUT'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLTIME)
*
         DC    CL8'STATUS'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLSTAT)
*
         DC    CL8'PROFILE'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLPROF)
*
         DC    CL8'TCMD'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLTCMD)
*
         DC    CL8'VPUT'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CMDVPOOL)
*
         DC    CL8'VGET'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CMDVPOOL)
*
         DC    CL8'VLIST'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CMDVPOOL)
*
         DC    CL8'VDELETE'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CMDVPOOL)
*
         DC    CL8'CONTROL'
         DC    AL1(0)
         DC    X'000000'
         DC    V(CTLCNTL)
*
         DC    CL8'SSR'
         DC    AL1($CTL1VCA)
         DC    X'000000'
         DC    V(CTLSSR)
*
         DC    CL8'********'
         DC    AL1($CTL1VL)
         DC    X'000000'
         DC    A(0)
*
         $CTL
*
         END   CTL
