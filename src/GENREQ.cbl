       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. GENREQ.
AUTHOR. UBAD.
*> Evaluates general Leaving Certificate matriculation requirements:
*>   1. At least 2 Higher Level subjects with grade HC3 or better.
*>   2. At least 4 Ordinary Level (or HL passing) subjects with grade OD3 or better
*>      (6 distinct passing subjects total: 2 HL >= HC3 and 4 >= OD3).
*>   3. At least OD3 in Mathematics (MTH).
*>   4. At least OD3 in Irish or another accepted language.
*>   5. At least OD3 in English (ENG).

DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-IDX                      PIC 9(2) VALUE ZERO.
01 WS-SUBJ-CODE                PIC X(3) VALUE SPACES.
01 WS-GRADE                    PIC X(3) VALUE SPACES.
01 WS-IS-HL-HC3-PLUS           PIC X VALUE "N".
01 WS-IS-PASS-OD3-PLUS         PIC X VALUE "N".
01 WS-HL-HC3-COUNT             PIC 9(2) VALUE ZERO.
01 WS-OTHER-PASS-COUNT         PIC 9(2) VALUE ZERO.
01 WS-HAS-MATH-OD3             PIC X VALUE "N".
01 WS-HAS-ENG-OD3              PIC X VALUE "N".
01 WS-HAS-LANG-OD3             PIC X VALUE "N".

01 WS-BEST-IDX                 PIC 9(2) VALUE ZERO.
01 WS-SEEN-COUNT               PIC 9(2) VALUE ZERO.
01 WS-SEEN-IDX                 PIC 9(2) VALUE ZERO.
01 WS-DUP-FOUND                PIC X VALUE "N".
01 WS-SEEN-SUBJS.
   05 WS-SEEN-ENTRY OCCURS 14 TIMES.
      10 WS-SEEN-CODE          PIC X(3).
      10 WS-SEEN-HL-HC3        PIC X.
      10 WS-SEEN-PASS-OD3      PIC X.

LINKAGE SECTION.
01 LS-RESULTS-TABLE.
   05 LS-RESULT-ENTRY OCCURS 14 TIMES.
      10 LS-SUBJ-CODE          PIC X(3).
      10 LS-SUBJ-GRADE         PIC X(3).
      10 LS-SUBJ-PTS           PIC 9(3).
      10 LS-SUBJ-VALID         PIC X.
01 LS-GEN-ELIGIBLE             PIC X.

PROCEDURE DIVISION USING LS-RESULTS-TABLE LS-GEN-ELIGIBLE.
MAIN-GENREQ.
    MOVE "N" TO LS-GEN-ELIGIBLE
    MOVE ZERO TO WS-HL-HC3-COUNT
    MOVE ZERO TO WS-OTHER-PASS-COUNT
    MOVE ZERO TO WS-SEEN-COUNT
    MOVE "N" TO WS-HAS-MATH-OD3
    MOVE "N" TO WS-HAS-ENG-OD3
    MOVE "N" TO WS-HAS-LANG-OD3
    INITIALIZE WS-SEEN-SUBJS

    *> Deduplicate subject codes so a repeated subject is never counted twice
    PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 14
        IF LS-SUBJ-VALID(WS-IDX) = "Y"
            MOVE FUNCTION UPPER-CASE(LS-SUBJ-CODE(WS-IDX)) TO WS-SUBJ-CODE
            MOVE FUNCTION UPPER-CASE(LS-SUBJ-GRADE(WS-IDX)) TO WS-GRADE
            PERFORM CLASSIFY-GRADE

            IF WS-IS-PASS-OD3-PLUS = "Y"
                PERFORM UPDATE-SEEN-SUBJECT
            END-IF
        END-IF
    END-PERFORM

    PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > WS-SEEN-COUNT
        IF WS-SEEN-HL-HC3(WS-IDX) = "Y"
            ADD 1 TO WS-HL-HC3-COUNT
        ELSE
            IF WS-SEEN-PASS-OD3(WS-IDX) = "Y"
                ADD 1 TO WS-OTHER-PASS-COUNT
            END-IF
        END-IF

        *> If more than 2 HL HC3+ exist, extra HL subjects satisfy OL OD3+ slots
        IF WS-SEEN-CODE(WS-IDX) = "MTH"
            MOVE "Y" TO WS-HAS-MATH-OD3
        END-IF

        IF WS-SEEN-CODE(WS-IDX) = "ENG"
            MOVE "Y" TO WS-HAS-ENG-OD3
        END-IF

        IF WS-SEEN-CODE(WS-IDX) = "IRS" OR "ENG" OR "FRH" OR "SPH"
           OR "GER" OR "ITA" OR "DUT" OR "DAN" OR "GRM" OR "POR"
           OR "RUS"
            MOVE "Y" TO WS-HAS-LANG-OD3
        END-IF
    END-PERFORM

    IF WS-HL-HC3-COUNT >= 2
       AND (WS-HL-HC3-COUNT + WS-OTHER-PASS-COUNT) >= 6
       AND WS-HAS-MATH-OD3 = "Y"
       AND WS-HAS-ENG-OD3 = "Y"
       AND WS-HAS-LANG-OD3 = "Y"
        MOVE "Y" TO LS-GEN-ELIGIBLE
    END-IF

    GOBACK.

CLASSIFY-GRADE.
    MOVE "N" TO WS-IS-HL-HC3-PLUS
    MOVE "N" TO WS-IS-PASS-OD3-PLUS

    EVALUATE WS-GRADE
        WHEN "HA1" WHEN "HA2"
        WHEN "HB1" WHEN "HB2" WHEN "HB3"
        WHEN "HC1" WHEN "HC2" WHEN "HC3"
            MOVE "Y" TO WS-IS-HL-HC3-PLUS
            MOVE "Y" TO WS-IS-PASS-OD3-PLUS
        WHEN "HD1" WHEN "HD2" WHEN "HD3"
        WHEN "OA1" WHEN "OA2"
        WHEN "OB1" WHEN "OB2" WHEN "OB3"
        WHEN "OC1" WHEN "OC2" WHEN "OC3"
        WHEN "OD1" WHEN "OD2" WHEN "OD3"
            MOVE "Y" TO WS-IS-PASS-OD3-PLUS
        WHEN OTHER
            CONTINUE
    END-EVALUATE.

UPDATE-SEEN-SUBJECT.
    MOVE "N" TO WS-DUP-FOUND
    PERFORM VARYING WS-SEEN-IDX FROM 1 BY 1
        UNTIL WS-SEEN-IDX > WS-SEEN-COUNT OR WS-DUP-FOUND = "Y"
        IF WS-SEEN-CODE(WS-SEEN-IDX) = WS-SUBJ-CODE
            MOVE "Y" TO WS-DUP-FOUND
            IF WS-IS-HL-HC3-PLUS = "Y"
                MOVE "Y" TO WS-SEEN-HL-HC3(WS-SEEN-IDX)
            END-IF
            MOVE "Y" TO WS-SEEN-PASS-OD3(WS-SEEN-IDX)
        END-IF
    END-PERFORM

    IF WS-DUP-FOUND = "N" AND WS-SEEN-COUNT < 14
        ADD 1 TO WS-SEEN-COUNT
        MOVE WS-SUBJ-CODE TO WS-SEEN-CODE(WS-SEEN-COUNT)
        MOVE WS-IS-HL-HC3-PLUS TO WS-SEEN-HL-HC3(WS-SEEN-COUNT)
        MOVE WS-IS-PASS-OD3-PLUS TO WS-SEEN-PASS-OD3(WS-SEEN-COUNT)
    END-IF.
