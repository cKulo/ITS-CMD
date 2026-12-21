CMDHD    CSECT
*
         DC    AL2(HDAYS)
*
         DC    X'001C'                 1.1.  NEUJAHR
         DC    X'006C'                 1.6.  HL. 3 KOENIGE
         DC    X'000F'                 +0    OSTERSONNTAG
         DC    X'001F'                 +1    OSTERMONTAG
         DC    X'121C'                 1.5.  STAATSFEIERTAG
         DC    X'039F'                 +39   CHRISTI HIMMELFAHRT
         DC    X'049F'                 +49   PFINGSTSONNTAG
         DC    X'050F'                 +50   PFINGSTMONTAG
         DC    X'060F'                 +60   FRONLEICHNAM
         DC    X'227C'                 15.8. MARIA HIMMELFAHRT
         DC    X'299C'                 26.10. NATIONALFEIERTAG
         DC    X'305C'                 1.11. ALLERHEILIGEN
         DC    X'342C'                 8.12. MARIA EMPFAENGNIS
         DC    X'359C'                 25.12. WEIHNACHTEN
         DC    X'360C'                 26.12. STEPHANITAG
*
HDAYS    EQU   (*-CMDHD)/2-1
*
         END CMDHD
