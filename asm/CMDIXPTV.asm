CMDIX    TITLE '*** CMDIX  DEFAULT INITIALIZATION EXIT ***'
*
*        CMDIX        INITIALIZATION EXIT
*
*           FOR CORRECT EXECUTION OF CMD IT IS NECESSARY TO
*        SUPPLY THE ADDRESS OF TWO ROUTINES, ONE TO AQUIRE AND
*        ONE TO RELEASE APF AUTHORIZATION.
*
*           TO USE THE CMD MODIFY PROGRAM FOR THE TIME INITIATED
*        COMMAND FACILITY, THE EXIT MUST SET THE $IXP1OSM FLAG
*        OF THE $IXPFLG1 FIELD.
*
*           ADDITIONALY THE NAME OF THE CMD SUBSYSTEM CAN BE
*        OVERWRITTEN.
*
*        REGISTER ON ENTRY:
*
*              R1 ...... ADDRESS OF PARMLIST
*              R13 ..... SAVE AREA ADDRESS
*              R14 ..... RETURN ADDRESS
*              R15 ..... ENTRY POINT ADDRESS
*
*        THE PARMLIST CONTAINS:
*
*              A($IXPL)                INIT EXIT PARAMETER LIST
*
*
*        WHEN THE INITIALIZATION EXIT HAS COMPLETED, R15 SHOULD
*        CONTAIN ONE OF THE FOLLOWING RETURN CODES:
*
*        RETURN CODE
*
*              0     APF ROUTINES ARE AVAILABLE
*
*              4     APF ROUTINES ARE NOT AVAILABLE
*
*              8     INITIALIZATION ERROR  (E.G.  BAD ENVIRONMENT)
*
*
         EJECT
CMDIX    CSECT
         SAVE  (14,12),,CMDIX-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15
         USING CMDIX,10
         L     2,0(1)
         USING $IXPL,2
CMDIX010 DS    0H
         LOAD  EP=CMDSSM09,ERRET=CMDIX012
         DELETE EP=CMDSSM09
         MVC   $IXPSSNM,=C'CMD '       SET SUBSYSTEM NAME
         WTO   'CMDIX  CMD SUBSYSTEM INITIALIZATION REQUEST ISSUED',   X
               ROUTCDE=11
         B     CMDIX020
CMDIX012 DS    0H
         MVC   $IXPSSNM,=C'    '       SET SUBSYSTEM NAME
         WTO   'CMDIX  CMDSSM09 NOT FOUND, CMD SUBSYSTEM INITIALIZATIONX
                IS BYPASSED',ROUTCDE=11
CMDIX020 DS    0H
         OI    $IXPFLG1,$IXP1OSW       USE OS REPLY TO WTOR FOR *TCMD
         MVC   $IXPAPF0,=V(APFOFF)
         MVC   $IXPAPF1,=V(APFON)
         L     15,$IXPAPF1             GET A(APF ON ROUTINE)
         BALR  14,15
         TESTAUTH FCTN=1               VERIFY AUTHORIZATION
         LTR   15,15                   IS APF ON ?
         BNZ   CMDIXRC4                NO ... WHAT A PITTY!
         L     15,$IXPAPF0             GET A(APF OFF ROUTINE)
         BALR  14,15
         TESTAUTH FCTN=1               VERIFY AUTHORIZATION
         LTR   15,15                   IS APF OFF ?
         BNZ   CMDIXRC0                YES ... ALL RIGHT
         DROP  2
CMDIXRC4 DS    0H
         WTO   'CMDIX  CMD STARTED WITHOUT APF AUTHORIZATION',         X
               ROUTCDE=11
         LA    15,4
         B     CMDIXRC
CMDIXRC0 DS    0H
         WTO   'CMDIX  CMD STARTED WITH APF AUTHORIZATION',            X
               ROUTCDE=11
         LA    15,0
CMDIXRC  DS    0H
         RETURN (14,12),T,RC=(15)
         SPACE 3
APFON    CSECT
         LA    0,1
         SVC   214                     GET SOME SPINACH FOR POPEYE
         BR    14
         SPACE 3
APFOFF   CSECT
         LA    0,0
         SVC   214
         BR    14
         SPACE
         $IXPL DSECT=YES
         END   CMDIX
