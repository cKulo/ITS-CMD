CMDMT    TITLE '*** CMDMT   MESSAGE TABLE CSECT ***'
CMDMT    CSECT
*
         PRINT ON,NOGEN
*
     IKJTSMSG (' '),                                                   X
               0000
*
     IKJTSMSG ('CMD001I  NO COMMAND ENTERED'),                         X
               001I
*
     IKJTSMSG ('CMD002I  AUTOSHED MESSAGE ',,' TOO LONG'),             X
               002I
*
     IKJTSMSG ('CMD003I  INVALID COMMAND NAME SYNTAX'),                X
               003I
*
     IKJTSMSG ('CMD004I  SHUTDOWN IN PROGRESS'),                       X
               004I
*
     IKJTSMSG ('CMD005I  CONTROL COMMAND ',,' NOT RECOGNIZED'),        X
               005I
*
     IKJTSMSG ('CMD006I  COMMAND ',,' NOT FOUND'),                     X
               006I
*
     IKJTSMSG ('CMD007I  ',,' IS UNSUPPORTED COMMAND NAME IN BACKGROUNDX
               '),007I
*
     IKJTSMSG ('CMD008I  TIMEOUT LIMIT REACHED'),                      X
               008I
*
     IKJTSMSG ('CMD009I  EXEC PHASE 1 NOT COMPLETED, R15=X''',''''),   X
               009I
*
     IKJTSMSG ('CMD010I  CMD IGNORED, SHUTDOWN IN PROGESS'),           X
               010I
*
     IKJTSMSG ('CMD011I  INSUFFICIENT AUTHORITY FOR ',,' COMMAND ',,   X
               '    PROFILE=',,'  RC=',),011I
*
     IKJTSMSG ('CMD012I  COMMAND COMPLETED'),                          X
               012I
*
     IKJTSMSG ('CMD013I  COMMAND ',,' NOT SUPPORTED  RC=',),013I
*
     IKJTSMSG ('CMD099I  SHUTDOWN COMPLETED'),                         X
               099I
*
*
*
     IKJTSMSG ('CMD201I  NO SUCH COMMAND'),                            X
               201I
*
     IKJTSMSG ('CMD202I  COMMAND NOT ALLOWED FOR AOI'),                X
               202I
*
     IKJTSMSG ('CMD203I  COMMAND SECURITY VIOLATION'),                 X
               203I
*
     IKJTSMSG ('CMD204I  COMMAND SYSTEM ERROR'),                       X
               204I
*
     IKJTSMSG ('CMD205I  COMMAND COMPLETED'),                          X
               205I
*
     IKJTSMSG ('CMD205E    INSUFFICIENT SPACE IN WKAP TO BUILD EXCEPTIOX
               N RESPONSE'),205E,205I
*
     IKJTSMSG ('CMD206E  CANNOT ISSUE COMMAND, IOAREA SIZE IS INSUFFICIX
               ENT'),206E
*
     IKJTSMSG ('CMD207E  CANNOT ISSUE COMMAND, GROUP ',,' NOT FOUND'), X
               207E
*
     IKJTSMSG ('CMD208I  GENERIC NAME LIST EXPANDED TO ',,' NAME(S)'), X
               208I
*
     IKJTSMSG ('CMD299T  IBUF1: ',,',',,'  IBUF2: ',,',',,             X
               '  IBUF3: ',,',',),                                     X
               299T
*
*
*
     IKJTSMSG ('CMD301I  ',,' TABLE INITIALIZED, TOTAL COUNT:    ',),  X
               301I
*
     IKJTSMSG ('CMD302I  ',,' TABLE INITIALIZATION FAILED '),          X
               302E
*
*
*
     IKJTSMSG ('CMD401I  MASK BYTE FOR ',,' CHARACTER(S) IS ',),       X
               401I
*
*
*
     IKJTSMSG ('CMD501I  NO APPLICATION GROUPS DEFINED '),             X
               501I
*
     IKJTSMSG ('CMD502I  APPLICATION GROUP ',,' NOT FOUND '),          X
               502I
*
     IKJTSMSG ('CMD503I  APPLICATION GROUP ',,' ',),                   X
               503I      ADDED/ALTERED/DELETED
*
     IKJTSMSG (' INFORMATION FOR APPLICATION GROUP  ',),               X
               504I
*
     IKJTSMSG ('     ',),                                              X
               505I
*
     IKJTSMSG ('CMD506I  INVALID GROUP NAME , ',),                     X
               506I
*
     IKJTSMSG ('CMD507I  NO APPLICATION GROUP LISTED '),               X
               507*,501I
*
     IKJTSMSG ('CMD507I  APPLICATION GROUP ',,' NOT LISTED '),         X
               507I,501I
*
     IKJTSMSG ('CMD508I  NO APPLICATION GROUP DELETED '),              X
               508*,501I
*
     IKJTSMSG ('CMD508I  APPLICATION GROUP ',,' NOT DELETED '),        X
               508I,501I
*
     IKJTSMSG ('CMD509I  APPLICATION GROUP ',,' NOT ALTERED '),        X
               509I,501I
*
     IKJTSMSG ('CMD510I  APPLICATION GROUP ',,' ALREADY EXISTS'),      X
               510I
*
     IKJTSMSG ('       AREA:     ',),551I
     IKJTSMSG ('       DATABASE: ',),552I
     IKJTSMSG ('       DBD:      ',),553I
     IKJTSMSG ('       LINE:     ',),554I
     IKJTSMSG ('       LINK:     ',),555I
     IKJTSMSG ('       LTERM:    ',),556I
     IKJTSMSG ('       MSNAME:   ',),557I
     IKJTSMSG ('       NODE:     ',),558I
     IKJTSMSG ('       PROGRAM:  ',),559I
     IKJTSMSG ('       PSB:      ',),560I
     IKJTSMSG ('       RTCODE:   ',),561I
     IKJTSMSG ('       TRAN:     ',),562I
     IKJTSMSG ('                 ',),550C
*
*
*
     IKJTSMSG ('CMD601I  TIMEOUT LIMIT IS ',),                         X
               601I
*
     IKJTSMSG ('CMD602I  NEW TIMEOUT LIMIT SET TO ',),                 X
               602I
*
*
*
     IKJTSMSG ('    ',,' TABLE IS INITIALIZED, TOTAL COUNT:    ',),710I
     IKJTSMSG ('    ',,' TABLE IS NOT INITIALIZED '),710N
*
     IKJTSMSG ('    ',,' APPLICATION GROUP(S) DEFINED'),720I
*
     IKJTSMSG ('    ',,' USER PROFILE(S) DEFINED'),721U
     IKJTSMSG ('    ',,' GROUP PROFILE(S) DEFINED'),721G
     IKJTSMSG ('    DEFAULT PROFILE IS',,' AVAILABLE '),721D
*
     IKJTSMSG ('    ',,' TIMEOUT INTERUPT(S) OCCURED '),722I
*
     IKJTSMSG ('    ',,' TERMINAL INPUT MESSAGES PROCESSED '),723I
     IKJTSMSG ('    ',,' INPUT MESSAGES ROUTED BY AOI '),724I
     IKJTSMSG ('    ',,' AOI MESSAGES NOT PROCESSED '),725I
     IKJTSMSG ('    ',,' INPUT MESSAGES IGNORED '),726I
*
     IKJTSMSG ('    APF EXIT ROUTINES ARE',,' AVAILABLE '),727I
*
     IKJTSMSG ('    GENERIC COMMAND BUFFER SIZE IS ',,' BYTES '),728I
*
*
*
     IKJTSMSG ('CMD801I  NO PROFILE DEFINED '),                        X
               801I
*
     IKJTSMSG ('CMD801I  NO DEFAULT PROFILE DEFINED '),                X
               801D
*
     IKJTSMSG ('CMD802I  PROFILE ',,' NOT FOUND '),                    X
               802I
*
     IKJTSMSG ('CMD802I  NO CURRENT PROFILE FOUND '),                  X
               802C
*
     IKJTSMSG ('CMD803I  PROFILE ',,' ',),                             X
               803I      ADDED/REPLACED/DELETED
*
     IKJTSMSG ('CMD804I  PROFILE ',,' WAS IN USE, CHANGED TO CURRENT DEX
               FAULT PROFILE ',),804I
*
     IKJTSMSG ('CMD804W  PROFILE ',,' WAS IN USE, NO CURRENT DEFAULT PRX
               OFILE AVAILABLE'),804W
*
     IKJTSMSG ('CMD806I  INVALID PROFILE NAME , ',),                   X
               806I
*
     IKJTSMSG ('CMD807I  NO PROFILE LISTED '),                         X
               807*,801I
*
     IKJTSMSG ('CMD807I  PROFILE ',,' NOT LISTED '),                   X
               807I,801I
*
     IKJTSMSG ('CMD808I  NO PROFILE DELETED '),                        X
               808*,801I
*
     IKJTSMSG ('CMD808I  PROFILE ',,' NOT DELETED '),                  X
               808I,801I
*
     IKJTSMSG ('CMD809I  PROFILE NOT ADDED '),                         X
               809I
*
     IKJTSMSG ('CMD810I  PROFILE ',,' ALREADY EXISTS '),               X
               810I,809I
*
     IKJTSMSG ('CMD810I  DEFAULT PROFILE ALREADY EXISTS '),            X
               810D,809I
*
     IKJTSMSG ('CMD811I  PROFILE NOT ALTERED '),                       X
               811I
*
     IKJTSMSG ('CMD811I  NO PROFILE ALTERED '),                        X
               811*,801I
*
     IKJTSMSG ('CMD812I  PROFILE ',,' NOT FOUND '),                    X
               812I,811I
*
     IKJTSMSG ('CMD812I  DEFAULT PROFILE NOT FOUND '),                 X
               812D,811I
*
     IKJTSMSG ('CMD812I  NO CURRENT PROFILE AVAILABLE'),               X
               812C,811I
*
     IKJTSMSG (' INFORMATION FOR PROFILE  ',),880I
*
     IKJTSMSG ('    GROUP PROFILE'),881G
     IKJTSMSG ('    USER PROFILE'),881U
     IKJTSMSG ('    DEFAULT PROFILE'),881D
*
     IKJTSMSG ('    PROFILE OWNER IS ',),882I
     IKJTSMSG ('    NO PROFILE OWNER '),882N
*
     IKJTSMSG ('    MFSMOD NAME IS ',),883I
*
     IKJTSMSG ('    COPY DESTINATION IS ',),884I
     IKJTSMSG ('    NO COPY DESTINATION'),884N
*
     IKJTSMSG ('    USE IO PCB FOR RESPONSE'),885I
     IKJTSMSG ('    USE ALTERNATE PCB FOR RESPONSE'),885A
     IKJTSMSG ('    USE EXPRESS ALTERNATE PCB FOR RESPONSE'),885E
*
     IKJTSMSG ('    DISPLAY IMS FORMAT IDENTIFIERS'),886I
     IKJTSMSG ('    DO NOT DISPLAY IMS FORMAT IDENTIFIERS'),886N
*
     IKJTSMSG ('    DISPLAY GENERIC NAME LIST COUNT'),887I
     IKJTSMSG ('    DO NOT DISPLAY GENERIC NAME LIST COUNT'),887N
*
     IKJTSMSG ('    PROFILE AVAILABLE ON ANY LTERM '),895I
     IKJTSMSG ('    PROFILE RESTRICTED TO LTERM(S): ',),895N
     IKJTSMSG ('                                    ',),895C
*
     IKJTSMSG ('    AUTHORIZED FOR'),897I
*
     IKJTSMSG ('      IMS/VS COMMAND:  ',),898I
     IKJTSMSG ('                       ',),899I
     IKJTSMSG ('      CONTROL COMMAND: ',),898C
     IKJTSMSG ('                       ',),899C
     IKJTSMSG ('      TSO COMMAND:     ',),898T
     IKJTSMSG ('                       ',),899T
     IKJTSMSG ('      MVS CMD GROUP:   ',),898M
*
*
*
     IKJTSMSG ('CMD900A  CMDTT TASK HAS ABENDED, *TCMD UNAVAILABLE'),  X
               900A
*
     IKJTSMSG ('CMD901I  NO $TCQE FOUND ON QUEUE'),                    X
               901N
*
     IKJTSMSG ('CMD901I  NO CURRENT $TCQE'),                           X
               901C
*
     IKJTSMSG ('CMD902I  $TCQE ID=',,' NOT FOUND'),                    X
               902I
*
     IKJTSMSG ('CMD903I  $TCQE ID=',,' ',),                            X
               903I
*
     IKJTSMSG ('CMD904I  DUPLICATE REQUEST ID; $TCQE ID=',),           X
               904I
*
     IKJTSMSG ('CMD905I  KEYWORD CURRENT/ALL INVALID WITH SET'),       X
               905I
*
     IKJTSMSG ('CMD906I  COMMAND INCOMPLETE; ENTER ID(..), CURRENT, OR X
               ALL'),906I
*
     IKJTSMSG ('CMD907I  $TCQE ID=',,' DELETE IN PROGRESS'),           X
               907I
*
     IKJTSMSG ('CMD908I  *TCMD IS UNAVAILABLE'),                       X
               908I
*
     IKJTSMSG ('  $TCQE LOCATED AT ',,'   TIME= ',,'  ID=',,'    ',),  X
               900H
*
     IKJTSMSG ('  CREATED AT:  ',,'  ',,'     STATUS: ',),             X
               900C
*
     IKJTSMSG ('    ID(',,')   DATE(',,',',,')   TIME(',,',',,')'),    X
               900T
*
     IKJTSMSG ('    INTERVAL(',,')   COUNT(',,')'),                    X
               900I
*
     IKJTSMSG ('    ',,'    ',),                                       X
               900W
*
     IKJTSMSG ('    DAY(',,')'),                                       X
               900D
*
     IKJTSMSG ('    MONTH(',,')'),                                     X
               900M
*
     IKJTSMSG ('    YEAR(',,')'),                                      X
               900Y
*
     IKJTSMSG ('    DESC(''',,''')'),9D10
     IKJTSMSG ('    DESC(''',,'+'),9D1C
     IKJTSMSG ('          ',,'+'),9D2C
     IKJTSMSG ('          ',,''')'),9D20
*
     IKJTSMSG ('    CMD(''',,''')'),9C10
     IKJTSMSG ('    CMD(''',,'+'),9C1C
     IKJTSMSG ('         ',,'+'),9C2C
     IKJTSMSG ('         ',,''')'),9C20
*
*
*
     IKJTSMSG ('CMD1010I  SUBSYSTEM STOPPED, COMMAND REJECTED'),       X
               SSNC
*
     IKJTSMSG ('CMD1001I  /DISPLAY SUBSYS COMMAND SECURITY VIOLATION'),X
               CSEC
*
     IKJTSMSG ('CMD1018I  SPECIFIED COMMAND RECOGNITION CHARACTER NOT FX
               OUND'),SSNF
*
     IKJTSMSG ('CMD1003I  DB2 CAF ERROR DETECTED, RETURN CODE=',,      X
               ' REASON CODE=',),BCAF
*
     IKJTSMSG ('CMD1002I  LOAD FAILED FOR DB2 CAF LANGUAGE INTERFACE MOX
               DULE',),NCAF
*
     IKJTSMSG ('      ',,'  ',,' ',,' ',,' ',,'   ',),DUMP
*
     IKJTSMSG ('CMD000A  TOD CLOCK SET TO PRENATAL PERIOD'),PREN
*
     IKJTSMSG ('CMD000A  ITS/CMD EXPIRATION DATE EXCEEDED'),EXPD
*
     IKJTSMSG ('CMD000A  ITS/CMD EXPIRATION DATE REACHED'),EXPL
*
     IKJTSMSG ('CMD000A  ITS/CMD WILL EXPIRE IN ',,' DAY(S)'),EXPM
*
     IKJTSMSG ('  -----------------------------------------------------X
               --------------------------------------------------------X
               -------------------  '),CPYA
     IKJTSMSG ('  --                                                   X
                                                                       X
                                --  '),CPYB
     IKJTSMSG ('  --    (c) Copyright 1989,   Kulovits Christian       X
                                                                       X
                                --  '),CPYC
     IKJTSMSG ('  --        Licensed Material - Program Property of KulX
               ovits Christian                                         X
                                --  '),CPYD
