CMDIMSVS TITLE 'CMDIMSVS      RESOLVE  ALL REFERENCES TO IMS/VS'
CMDIMSVS AMODE 24
CMDIMSVS RMODE 24
CMDIMSVS CSECT
         SAVE  (14,12),,                                               X
               CMDIMSVS-220-&SYSDATE-&SYSTIME-CHRISTIAN-KULOVITS
         LR    10,15                   LOAD FIRST BASE REGISTER
         USING CMDIMSVS,10
         LA    15,LSA
         ST    15,8(13)                SAVE IN HSA
         ST    13,4(15)                SAVE IN LSA
         LR    13,15
*
         L     9,0(,1)
         USING $ECT,9                  ESTABLISH PERM. BASE FOR $ECT
         LTR   9,9                     $ECT AVAILABLE ?
         BZ    RC08                    NO ...
*
         TM    $DAFLAG1,$DA1INIT
         BO    TESTAPF
         LA    15,$DA
         ST    15,$ECT$DA
*
TESTAPF  DS    0H
         TM    $ECTFLG1,$ECTAPF        APF AVAILABLE ?
         BNO   RC04                    NO ...
*
         L     6,$ECTSCD
         USING SCD,6
         L     7,$ECTPST
         USING PST,7
*
         L     15,$ECTAPF1
         BASR  14,15                   BRANCH TO APF ROUTINE
*
         MODESET KEY=ZERO
         MVC   $DAMFLG1,SCDMFLG1
         MVC   $DACKCTL,SCDCKCTL
         TM    $DAFLAG1,$DA1INIT
         BO    MODEOFF
*
         OI    $DAFLAG1,$DA1INIT       SET FLAG
         MVC   $DAKAIDC,SCDKAIDC
         MVC   $DAIMSNM,SCDIMSNM
         MVC   $DARACID,SCDRACID
         MVC   $DAROUT,SSCDROUT
         MVC   $DADESC,SSCDDESC
         MVC   $DAIMID,SSCDIMID
         MVC   $DADLIJN,SCDDLIJN
         MVC   $DABRCJN,SCDBRCJN
         MVC   $DARLMNM,SCDRLMNM
         MVC   $DANSUFX,SCDNSUFX
*
         MVC   $DANJOB,PSTNJOB
         MVC   $DANSTEP,PSTNSTEP
         MVC   $DANPGM,PSTDBN
*
         L     14,SCDKASBC             A(CTL ASCB)
         USING ASCB,14
         L     15,ASCBJBNS             JOBNAME IF STC
         LTR   15,15
         BNZ   COPY110
         L     15,ASCBJBNI             JOBNAME IF JOB
COPY110  DS    0H
         MVC   $DACTLJN,0(15)
         DROP  14
         SPACE 3
         MODESET MODE=SUP,KEY=ZERO
         LA    2,1                     SET AUTHORISATION INDEX TO 1
         AXSET AX=(2)
         LH    1,SCDKAIDC              ASID(IMS CTL REGION)
         SSAR  1                       SET SECONDARY ASID
         LA    5,$DAPMTRM              CNTNAME TARGET ADDRESS
         L     1,SCDPMTRM              A(CNT OF PRIMARY MASTER)
         LA    14,CNTNAME-CNT(1)
         LA    15,8                    L'CNTNAME
         IC    0,SCDCTLKY              CTL REGION PROTECTION KEY
         MVCP  0(15,5),0(14),0         MOVE PRIMARY MASTER CNTNAME
*
         LA    5,$DASMTRM              CNTNAME TARGET ADDRESS
         L     1,SCDSMTRM              A(CNT OF SECONDARY MASTER)
         LTR   1,1
         BZ    COPY120
         LA    14,CNTNAME-CNT(1)
         LA    15,8                    L'CNTNAME
         IC    0,SCDCTLKY              CTL REGION PROTECTION KEY
         MVCP  0(15,5),0(14),0         MOVE SECONDARY MASTER CNTNAME
COPY120  DS    0H
         LA    5,$DATRNCD              TRXCODE TARGET ADDRESS
         L     1,PSTSMB                A(ASSIGNED SMB)
         LA    14,SMBTRNCD-SMB(1)
         LA    15,8                    L'SMBTRNCD
         IC    0,SCDCTLKY              CTL REGION PROTECTION KEY
         MVCP  0(15,5),0(14),0         MOVE TRANSACTION CODE
COPY130  DS    0H
         EPAR  1                       EXTRACT PRIMARY ASID
         SSAR  1                       RESET SECONDARY ASID
         XR    2,2
         AXSET AX=(2)                  RESET AUTHORISATION INDEX
MODEOFF  DS    0H
         MODESET MODE=PROB,KEY=NZERO
         L     15,$ECTAPF0
         BASR  14,15
         SPACE 3
*
RC00     DS    0H                      ALL IS OK
         LA    15,0
         B     RETURN
RC04     DS    0H                      NO APF AUTHORIZATION
         LA    15,4
         B     RETURN
RC08     DS    0H                      $ECT NOT AVAILABLE
         LA    15,8
RETURN   DS    0H
         L     13,4(13)
         RETURN (14,12),T,RC=(15)
*
LSA      DS    18A
         $DA   DSECT=NO
*
         $ECT  DSECT=YES
*
         ISCD  SCDBASE=0
         ICLI  CNTBASE=0
         IAPS  SMBBASE=0
         IPST  PSTBASE=0
*
         IHAASCB
*
         END
