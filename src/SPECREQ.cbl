       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. SPECREQ.
AUTHOR. UBAD.
*> Evaluates course-specific special Leaving Certificate requirements:
*>   LM020: OC3 Mathematics (or Higher Level pass HA1-HD3).
*>   LM021: HB3 in FRH, GER, SPH, or IRS, and OB3 Mathematics (or HL pass).
*>   LM050: OC3 Mathematics (or Higher Level pass HA1-HD3).
*>   LM051: OB3 or HD3 Mathematics (or higher).
*>   All other courses: no special requirements.

DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-IDX                      PIC 9(2) VALUE ZERO.
01 WS-COURSE-UPPER             PIC X(5) VALUE SPACES.
01 WS-SUBJ-CODE                PIC X(3) VALUE SPACES.
01 WS-GRADE                    PIC X(3) VALUE SPACES.

01 WS-MTH-OC3-PLUS             PIC X VALUE "N".
01 WS-MTH-OB3-OR-HD3           PIC X VALUE "N".
01 WS-LANG-HB3-PLUS            PIC X VALUE "N".

LINKAGE SECTION.
01 LS-COURSE-CODE              PIC X(5).
01 LS-RESULTS-TABLE.
   05 LS-RESULT-ENTRY OCCURS 14 TIMES.
      10 LS-SUBJ-CODE          PIC X(3).
      10 LS-SUBJ-GRADE         PIC X(3).
      10 LS-SUBJ-PTS           PIC 9(3).
      10 LS-SUBJ-VALID         PIC X.
01 LS-COURSE-ELIGIBLE          PIC X.

PROCEDURE DIVISION USING LS-COURSE-CODE LS-RESULTS-TABLE LS-COURSE-ELIGIBLE.
MAIN-SPECREQ.
    MOVE FUNCTION UPPER-CASE(LS-COURSE-CODE) TO WS-COURSE-UPPER
    MOVE "N" TO LS-COURSE-ELIGIBLE
    MOVE "N" TO WS-MTH-OC3-PLUS
    MOVE "N" TO WS-MTH-OB3-OR-HD3
    MOVE "N" TO WS-LANG-HB3-PLUS

    PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 14
        IF LS-SUBJ-VALID(WS-IDX) = "Y"
            MOVE FUNCTION UPPER-CASE(LS-SUBJ-CODE(WS-IDX)) TO WS-SUBJ-CODE
            MOVE FUNCTION UPPER-CASE(LS-SUBJ-GRADE(WS-IDX)) TO WS-GRADE

            IF WS-SUBJ-CODE = "MTH"
                PERFORM CHECK-MATH-GRADE
            END-IF

            IF WS-SUBJ-CODE = "FRH" OR "GER" OR "SPH" OR "IRS"
                PERFORM CHECK-LANG-HB3
            END-IF
        END-IF
    END-PERFORM

    EVALUATE WS-COURSE-UPPER
        WHEN "LM020"
            IF WS-MTH-OC3-PLUS = "Y"
                MOVE "Y" TO LS-COURSE-ELIGIBLE
            END-IF
        WHEN "LM021"
            IF WS-LANG-HB3-PLUS = "Y" AND WS-MTH-OB3-OR-HD3 = "Y"
                MOVE "Y" TO LS-COURSE-ELIGIBLE
            END-IF
        WHEN "LM050"
            IF WS-MTH-OC3-PLUS = "Y"
                MOVE "Y" TO LS-COURSE-ELIGIBLE
            END-IF
        WHEN "LM051"
            IF WS-MTH-OB3-OR-HD3 = "Y"
                MOVE "Y" TO LS-COURSE-ELIGIBLE
            END-IF
        WHEN OTHER
            MOVE "Y" TO LS-COURSE-ELIGIBLE
    END-EVALUATE

    GOBACK.

CHECK-MATH-GRADE.
    EVALUATE WS-GRADE
        WHEN "HA1" WHEN "HA2"
        WHEN "HB1" WHEN "HB2" WHEN "HB3"
        WHEN "HC1" WHEN "HC2" WHEN "HC3"
        WHEN "HD1" WHEN "HD2" WHEN "HD3"
        WHEN "OA1" WHEN "OA2"
        WHEN "OB1" WHEN "OB2" WHEN "OB3"
            MOVE "Y" TO WS-MTH-OB3-OR-HD3
            MOVE "Y" TO WS-MTH-OC3-PLUS
        WHEN "OC1" WHEN "OC2" WHEN "OC3"
            MOVE "Y" TO WS-MTH-OC3-PLUS
        WHEN OTHER
            CONTINUE
    END-EVALUATE.

CHECK-LANG-HB3.
    EVALUATE WS-GRADE
        WHEN "HA1" WHEN "HA2"
        WHEN "HB1" WHEN "HB2" WHEN "HB3"
            MOVE "Y" TO WS-LANG-HB3-PLUS
        WHEN OTHER
            CONTINUE
    END-EVALUATE.
