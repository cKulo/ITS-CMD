IGC0021D CSECT
IGC0021D AMODE 31
IGC0021D RMODE ANY
*---------------------------------------------------------------------*
*                                                                     *
*        AUTHORIZE A USER UNDER CONTROL OF RACF.                      *
*        TO MAKE THIS FUNCTION AVAILABLE, A USER                      *
*                                                                     *
*           + MUST BE IN SUPERVISOR STATE, KEY ZERO OR APF AUTHORIZED *
*           + MUST ISSUE THE SVC FROM A PROGRAM WHICH RESIDES         *
*             IN THE LPA OR LPA EXTENDED (FLPA, MLPA, PLPA).          *
*           + MUST HAVE AT LEAST READ AUTHORITY TO:                   *
*                  CLASS='APPL'                                       *
*                  RESOURCE='IGC0021D'                                *
*                                                                     *
*---------------------------------------------------------------------*
*        REGISTERS ON ENTRY:                                          *
*                                                                     *
*        R0      BYTES 0-2             RESERVED                       *
*                                                                     *
*                BYTE 3                                               *
*                                                                     *
*                B'00......'           RESERVED                       *
*                B'..10....'           KEY=ZERO                       *
*                B'..11....'           KEY=NZERO                      *
*                                                                     *
*                B'....01..'           MODE=PROB                      *
*                B'....11..'           MODE=SUP                       *
*                                                                     *
*                B'......10'           APF=ASIS                       *
*                B'......01'           APF=ON                         *
*                B'......00'           APF=OFF                        *
*                                                                     *
*        R1      N/A                                                  *
*        R2      N/A                                                  *
*        R3      A(CVT)                                               *
*        R4      A(TCB)                                               *
*        R5      A(SVRB)                                              *
*        R6      A(ENTRY POINT)                                       *
*        R7      A(ASID)                                              *
*        R8-R13  N/A                                                  *
*        R14     RETURN ADDRESS                                       *
*        R15     N/A                                                  *
*                                                                     *
*        REGISTERS ON RETURN:                                         *
*                                                                     *
*        R14     RETURN ADDRESS                                       *
*        R15     RETURN CODE:                                         *
*                                                                     *
*                        00            USER IS AUTHORIZED             *
*                        04            RESOURCE NOT DEFINED           *
*                        08            USER NOT AUTHORIZED            *
*                                                                     *
*---------------------------------------------------------------------*
         EJECT
         PRINT ON,GEN
         USING IEZJSCB,2
         USING CVTMAP,3
         USING TCB,4
         USING RBBASIC,5
         USING IGC0021D,6
         B     BEGIN
APPL     DC    C'APPL '
SVCID    DC    C'IGC0021D '
         DC    C'&SYSDATE '
         DC    C'&SYSTIME '
         DC    C'KULOVITS '
         DC    C'CHRISTIAN'
*
BEGIN    L     2,TCBJSCB
         L     5,RBLINK                GET ADDRESS OF PREVIOUS RB
         LR    12,0
*
         TM    RBOPSW+1,X'01'          SUPERVISOR STATE ?
         BZ    PRIVLGD                 YES ...
*
         TM    RBOPSW+1,X'80'          KEY 0-7 ?
         BZ    PRIVLGD                 YES ...
*
         TM    JSCBOPTS,JSCBAUTH       APF ?
         BO    PRIVLGD                 YES ...
*
         L     7,RBOPSW+4              GET ADDRESS FROM OPSW
         SLL   7,1                     RESET ADDRESSING MODE INDICATOR
         SRL   7,1
*
         L     11,CVTSMEXT             ADDRESS OF STORAGE MAP EXTENSION
         USING CVTVSTGX,11
LPA      LM    8,9,CVTMLPAS            START & END OF MLPA
         BAL   10,BETWEEN
         LM    8,9,CVTFLPAS            START & END OF FLPA
         BAL   10,BETWEEN
         LM    8,9,CVTPLPAS            START & END OF PLPA
         BAL   10,BETWEEN
ELPA     LM    8,9,CVTEPLPS            START & END OF EXTENDED PLPA
         BAL   10,BETWEEN
         LM    8,9,CVTEFLPS            START & END OF EXTENDED FLPA
         BAL   10,BETWEEN
         LM    8,9,CVTEMLPS            START & END OF EXTENDED MLPA
         BAL   10,BETWEEN
*
         L     11,CVTGDA               ADDRESS OF GLOBAL DATA AREA
         USING GDA,11
CSA      LM    8,9,GDACSA              START & LENGHT OF CSA
         AR    9,8                     END OF CSA
         BAL   10,BETWEEN
ECSA     LM    8,9,GDAECSA             START & LENGTH OF EXTENDED CSA
         AR    9,8                     END OF EXTENDED CSA
         BAL   10,BETWEEN
         DROP  11
*
         GETMAIN R,LV=512+RACWKL
         LR    2,1
         LA    8,RACWKL(,2)
         RACROUTE REQUEST=AUTH,WORKA=(8),MF=(E,(1)),                   X
               CLASS=APPL,ENTITY=SVCID,ATTR=READ
         LR    7,15
         FREEMAIN R,LV=512+RACWKL,A=(2)
         LTR   7,7
         BZ    PRIVLGD
         LR    0,7
         LA    15,4
         BR    14
*
PRIVLGD  DS    0H
         LR    0,12
         SLL   0,26
         SRL   0,26                    RESET BYTES 0-2, 3 BITS 0-1
ZERO     LA    9,B'00110000'           KEY=ZERO
         CR    0,9
         BL    NZERO
         NI    RBOPSW+1,X'0F'
         B     KEYRSET
NZERO    LA    9,B'00100000'           KEY=NZERO
         CR    0,9
         BL    KEYRSET
         OC    RBOPSW+1(1),TCBPKF
KEYRSET  SLL   0,28
         SRL   0,28
*
SUP      LA    9,B'00001100'           MODE=SUP
         CR    0,9
         BL    PROB
         NI    RBOPSW+1,X'FE'
         B     MODERSET
PROB     LA    9,B'00000100'           MODE=SUP
         CR    0,9
         BL    MODERSET
         OI    RBOPSW+1,X'01'
MODERSET SLL   0,30
         SRL   0,30
*
         LA    9,B'00000010'
         CR    0,9
         BL    APF
         SR    15,15
         BR    14
*
APF      LTR   0,0
         BZ    APFOFF
*
APFON    OI    JSCBOPTS,JSCBAUTH
         SR    15,15                   SET RETURN CODE
         BR    14
*
APFOFF   NI    JSCBOPTS,X'FF'-JSCBAUTH SET AUTHORIZATION OFF
         SR    15,15                   SET RETURN CODE
         BR    14
         SPACE 3
*---------------------------------------------------------------------*
*        COMPARE AN ADDRESS WITH THE HIGH AND LOW BOUNDARY OF A       *
*        SYSTEM AREA. IF THE ADDRESS IS BETWEEN THE SPECIFIED         *
*        BOUNDARIES A BRANCH TO LABEL PRIVLGD IS PERFORMED.           *
*---------------------------------------------------------------------*
BETWEEN  CR    7,8                     COMPARE WITH LOW BOUNDARY
         BLR   10
         CR    7,9                     COMPARE WITH HIGH BOUNDARY
         BL    PRIVLGD
         BR    10
         SPACE 3
*---------------------------------------------------------------------*
*        USED  DSECTS                                                 *
*---------------------------------------------------------------------*
RACWK    DSECT
         RACROUTE REQUEST=AUTH,MF=L
RACWKL   EQU   *-RACWK
         PRINT NOGEN
         CVT   DSECT=YES               COMMUNICATIONS VECTOR TABLE
         IKJTCB                        TASK CONTROL BLOCK
         IHARB DSECT=YES               REQUEST BLOCK
         IHAGDA                        GLOBAL DATA AREA
         IEZJSCB                       JOBSTEP CONTROL BLOCK
         END

