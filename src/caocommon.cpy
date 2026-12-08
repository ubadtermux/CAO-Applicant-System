*> Shared Linkage / Working-Storage structures for CAO Applicant System subprograms
 01 WS-SUB-LINKAGE-BLOCK.
    05 WS-LNK-RESULTS-TABLE.
       10 WS-LNK-RESULT-ENTRY OCCURS 14 TIMES.
          15 WS-LNK-SUBJ-CODE      PIC X(3).
          15 WS-LNK-SUBJ-GRADE     PIC X(3).
          15 WS-LNK-SUBJ-PTS       PIC 9(3).
          15 WS-LNK-SUBJ-VALID     PIC X.
    05 WS-LNK-MTH-GRADE            PIC X(3).
    05 WS-LNK-MTH-BONUS            PIC 9(2).
    05 WS-LNK-GEN-ELIGIBLE         PIC X.
    05 WS-LNK-COURSE-CODE          PIC X(5).
    05 WS-LNK-COURSE-ELIGIBLE      PIC X.
