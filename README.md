# CAO Applicant System

A modular, batch-oriented **COBOL** application built with **GnuCOBOL 3.2.0** that processes Central Applications Office (CAO) applicant records, matches Leaving Certificate examination results, evaluates general and course-specific eligibility, calculates Leaving Certificate points (including Higher Level Mathematics bonus points), generates sorted course-points output, and produces summary reports using **COBOL Report Writer**.

Based on the University of Limerick CAO Points Calculator exercise.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Technology Stack](#technology-stack)
3. [Project Directory Structure](#project-directory-structure)
4. [Features Implemented](#features-implemented)
5. [Points Calculation and Eligibility Rules](#points-calculation-and-eligibility-rules)
6. [Input Files](#input-files)
7. [Output Files and Reports](#output-files-and-reports)
8. [Installation and Setup (Windows)](#installation-and-setup-windows)
9. [Compilation](#compilation)
10. [Running the Application](#running-the-application)
11. [Sample Testing Results](#sample-testing-results)
12. [COBOL Concepts Demonstrated](#cobol-concepts-demonstrated)
13. [Future Improvements](#future-improvements)
14. [Author](#author)

---

## Project Overview

In Ireland, the **Central Applications Office (CAO)** processes undergraduate applications for higher education institutions. Each applicant submits personal details and up to ten ranked course choices, which are later matched against their **Leaving Certificate** examination results to determine course eligibility and total points.

The **CAO Applicant System** is an educational batch-processing application that models this workflow in COBOL:

- Reads fixed-position applicant records and Leaving Certificate examination result records from sequential files.
- Validates applicant data and matches applicants to their examination results using their 8-character CAO number.
- Evaluates general matriculation requirements and course-specific entry requirements through dedicated callable subprograms.
- Calculates Leaving Certificate points from the applicant's best six distinct subjects, including Higher Level Mathematics bonus points.
- Produces a sorted `COURSE-POINTS.DAT` output file and two formatted summary reports using the COBOL Report Writer.

COBOL is well suited for this domain because it provides native fixed-length record layouts (`PIC` clauses), deterministic decimal arithmetic, built-in `SORT` and `SEARCH` verbs, `FILE STATUS` error handling, and declarative `REPORT SECTION` formatting for record-oriented batch workloads.

---

## Technology Stack

- **Language:** COBOL (`>>SOURCE FORMAT IS FREE`)
- **Compiler:** GnuCOBOL 3.2.0 (MinGW)
- **Shell / Runtime:** Windows Command Prompt
- **Editor:** Visual Studio Code
- **Version Control:** Git and GitHub

---

## Project Directory Structure

```text
CAO-Applicant-System/
├── build/
│   └── CAOAPPS.exe            # Compiled Windows executable
├── input/
│   ├── CAOAPPS.dat            # Sample applicant input file (gitignored)
│   └── LC-Results.dat         # Sample Leaving Certificate results file
├── output/
│   ├── COURSE-POINTS.DAT      # Generated 19-char course points output (gitignored)
│   ├── COUNTY-REPORT.TXT      # Generated Report Writer county summary (gitignored)
│   └── COURSE-REPORT.TXT      # Generated Report Writer UL first-choice report (gitignored)
├── src/
│   ├── CAOAPPS.cbl            # Main driver program (I/O, matching, scoring, sorting, reports)
│   ├── MATHBON.cbl            # Subprogram: Higher Level Mathematics bonus points
│   ├── GENREQ.cbl             # Subprogram: General Leaving Certificate requirements
│   ├── SPECREQ.cbl            # Subprogram: Special course requirements (LM020/21/50/51)
│   ├── caocommon.cpy          # Copybook: Shared Linkage/Working-Storage interface block
│   └── caosubj.cpy            # Copybook: Official 3-character Leaving Cert subject code table
├── .gitignore                 # Excludes input/CAOAPPS.dat, build/, and output/ from Git
└── README.md                  # Project documentation
```

### Source File Roles

| File | Program / Copybook | Role |
| :--- | :--- | :--- |
| `src/CAOAPPS.cbl` | `CAOAPPS` | Main program: reads inputs, validates applicants, runs interactive search, matches LC results, computes best-6 scores, writes `COURSE-POINTS.DAT`, and generates Report Writer reports. |
| `src/MATHBON.cbl` | `MATHBON` | Callable subprogram that computes Higher Level Mathematics (`MTH`) bonus points (`HA1`–`HC3`). |
| `src/GENREQ.cbl` | `GENREQ` | Callable subprogram that checks general Leaving Certificate matriculation requirements. |
| `src/SPECREQ.cbl` | `SPECREQ` | Callable subprogram that checks course-specific requirements for `LM020`, `LM021`, `LM050`, and `LM051`. |
| `src/caosubj.cpy` | `SubjectList` | Copybook containing `SubjectTable` (99 entries mapping 3-character subject codes to numeric codes). |
| `src/caocommon.cpy` | `WS-SUB-LINKAGE-BLOCK` | Copybook defining the shared 14-subject results table and eligibility/bonus fields passed via `CALL ... USING`. |

---

## Features Implemented

1. **Applicant Record Reading and Validation** (`CAOAPPS.cbl` — `PROCESS-APPLICANT`): Reads `input/CAOAPPS.DAT`, extracts ID, name, address, and 10 course choices, checks for blank required fields, and counts valid and invalid applicants.
2. **Applicant Information Display** (`CAOAPPS.cbl` — `PROCESS-APPLICANT`): Displays validation status, ID, name, address, and all 10 course choices for the first three applicant records.
3. **Applicant Search by CAO ID** (`CAOAPPS.cbl` — `SEARCH-APPLICANT`, `CHECK-SEARCH-RECORD`): Prompts for a CAO ID and searches `input/CAOAPPS.DAT` to display the matching applicant's details.
4. **Matching Applicants with Leaving Certificate Results** (`CAOAPPS.cbl` — `READ-LC-RESULTS`, `MATCH-APPLICANT-RESULTS`): Reads `input/LC-Results.dat`, matches 8-character CAO IDs against the in-memory applicant table, ignores duplicate result records, and prints a matching summary.
5. **General Leaving Certificate Requirements** (`GENREQ.cbl`): Verifies minimum Higher Level, Ordinary Level/passing subject counts, Mathematics, English, and accepted language requirements. Sets course points to `000` if not met.
6. **Course-Specific Special Requirements** (`SPECREQ.cbl`): Checks special subject and grade rules individually for `LM020`, `LM021`, `LM050`, and `LM051`.
7. **Leaving Certificate Points Calculation** (`CAOAPPS.cbl` — `PARSE-AND-SCORE-LC-RESULTS`, `VALIDATE-SUBJECT-CODE`, `GRADE-TO-POINTS`): Validates subject codes against `caosubj.cpy`, converts Higher and Ordinary Level grades to points, and safely ignores blank or invalid entries.
8. **Mathematics Bonus Calculation** (`MATHBON.cbl`): Awards bonus points once for qualifying Higher Level `MTH` grades (`HA1`–`HC3`) and adds the bonus before selecting the best six subjects.
9. **Best-Six-Subject Points Calculation** (`CAOAPPS.cbl` — `DEDUPLICATE-SUBJECT-ENTRIES`, `CALCULATE-APPLICANT-POINTS`): Deduplicates subject codes so no subject is counted more than once, then sums the six highest eligible subject scores.
10. **Course Points Output File Generation** (`CAOAPPS.cbl` — `GENERATE-COURSE-POINTS`): Sorts matched applicants in ascending CAO ID order, processes their 10 course choices in original order, generates a 3-digit `FUNCTION RANDOM` tie-breaker, and writes 19-character records to `output/COURSE-POINTS.DAT`.
11. **Ineligible Course Handling** (`CAOAPPS.cbl` + `GENREQ.cbl` + `SPECREQ.cbl`): Applicants failing general requirements receive `000` points; courses whose special requirements are not satisfied are omitted from `output/COURSE-POINTS.DAT`.
12. **Applicants-by-County Report** (`CAOAPPS.cbl` — `EXTRACT-COUNTY`, `GENERATE-COUNTY-REPORT`): Extracts each applicant's county from their address, sorts records using COBOL `SORT`, and generates `output/COUNTY-REPORT.TXT` via `REPORT SECTION` (`COUNTY-REPORT`) with control breaks and a grand total.
13. **UL First-Choice Course Report** (`CAOAPPS.cbl` — `GENERATE-COURSE-REPORT`): Filters applicants whose first course choice starts with `LM`, sorts by course code, and generates `output/COURSE-REPORT.TXT` via `REPORT SECTION` (`COURSE-CHOICE-REPORT`) showing counts per UL course and total UL first choices.

---

## Points Calculation and Eligibility Rules

### Grade Points Table

| Higher Level Grade | Points | Ordinary Level Grade | Points |
| :--- | :---: | :--- | :---: |
| `HA1` | 100 | `OA1` | 60 |
| `HA2` | 90 | `OA2` | 50 |
| `HB1` | 85 | `OB1` | 45 |
| `HB2` | 80 | `OB2` | 40 |
| `HB3` | 75 | `OB3` | 35 |
| `HC1` | 70 | `OC1` | 30 |
| `HC2` | 65 | `OC2` | 25 |
| `HC3` | 60 | `OC3` | 20 |
| `HD1` | 55 | `OD1` | 15 |
| `HD2` | 50 | `OD2` | 10 |
| `HD3` | 45 | `OD3` | 5 |

Any unrecognized grade or blank subject entry receives `0` points and is excluded from scoring.

### Higher Level Mathematics Bonus (`MATHBON.cbl`)

When `MTH` appears in the applicant's results with a qualifying Higher Level grade, the bonus is added to the `MTH` score **before** the top six subjects are selected:

| `MTH` Grade | Bonus Points | Total `MTH` Score |
| :--- | :---: | :---: |
| `HA1` | +40 | 140 |
| `HA2` | +35 | 125 |
| `HB1` | +30 | 115 |
| `HB2` | +25 | 105 |
| `HB3` | +20 | 95 |
| `HC1` | +15 | 85 |
| `HC2` | +10 | 75 |
| `HC3` | +5 | 65 |

Ordinary Level Mathematics (`OA1`–`OD3`) and Lower Higher Level grades (`HD1`–`HD3`) receive `0` bonus points.

### Best Six Subjects

- All 14 subject-result entries are parsed and validated against `SubjectTable` in `src/caosubj.cpy`.
- Duplicate subject codes within an applicant's results are deduplicated (keeping the highest-scoring entry) so no subject or bonus is counted more than once.
- After applying `MATHBON` to `MTH`, the top 6 distinct subject scores are summed.

### General Requirements (`GENREQ.cbl`)

An applicant must satisfy **all** of the following to receive non-zero course points:

1. At least **2 Higher Level subjects** with grade `HC3` or better (`HA1`–`HC3`).
2. At least **4 additional subjects** with grade `OD3` or better (`OA1`–`OD3` or Higher Level `HA1`–`HD3`, making at least 6 distinct passing subjects).
3. At least `OD3` (or Higher Level pass) in **Mathematics** (`MTH`).
4. At least `OD3` (or Higher Level pass) in **English** (`ENG`).
5. At least `OD3` (or Higher Level pass) in **Irish or another accepted language** from:
   `IRS`, `ENG`, `FRH`, `SPH`, `GER`, `ITA`, `DUT`, `DAN`, `GRM`, `POR`, `RUS`.

If general requirements are not met, the applicant's calculated points are set to `000`.

### Special Course Requirements (`SPECREQ.cbl`)

Evaluated independently for each of the applicant's 10 course choices:

| Course Code | Requirement |
| :--- | :--- |
| `LM020` | `OC3` or better in Mathematics (`MTH`) (or Higher Level `HA1`–`HD3`). |
| `LM021` | `HB3` or better in `FRH`, `GER`, `SPH`, or `IRS`, **and** `OB3` or better in Mathematics (`MTH`) (or Higher Level `HA1`–`HD3`). |
| `LM050` | `OC3` or better in Mathematics (`MTH`) (or Higher Level `HA1`–`HD3`). |
| `LM051` | `OB3` or `HD3` or better in Mathematics (`MTH`). |
| All other courses | No additional special requirements. |

---

## Input Files

> **Privacy Note:** `input/CAOAPPS.DAT` and `input/LC-Results.dat` are sample/test input files used for local development. Real applicant data containing personal names or addresses must **not** be committed to version control (`input/CAOAPPS.dat` is excluded in `.gitignore`).

### 1. `input/CAOAPPS.DAT` (`LINE SEQUENTIAL`)

| Position | Length | Description |
| :--- | :---: | :--- |
| `1..8` | 8 | CAO Applicant ID (the display/search parser also handles a 9-char ID if col 10 is space) |
| `9..68` | 60 | Applicant Name |
| `69..168` | 100 | Applicant Address (county extracted from `,CO. <County>.`) |
| `169..218` | 50 | 10 ranked course choices (10 × 5-character course codes) |

### 2. `input/LC-Results.dat` (`LINE SEQUENTIAL`, 92 characters)

| Position | Length | Description |
| :--- | :---: | :--- |
| `1..8` | 8 | CAO Applicant ID |
| `9..92` | 84 | 14 subject-result entries (each 6 characters: 3-char subject code + 3-char grade) |

Example anonymized `LC-Results.dat` record:

```text
X1234567IRSHC1ENGHC1MTHHC1HISHC2GGYHC2FRHHB1SPHOB1PHYHC2CHMHC2BGYOB2ACCOB2GEROB3ITAOD1DUTOD2
```

---

## Output Files and Reports

### 1. Course Points Output — `output/COURSE-POINTS.DAT`

`LINE SEQUENTIAL` file containing 19-character records sorted in **ascending CAO ID order**, with each applicant's eligible course choices preserved in original preference order (1–10):

| Position | Length | Field | Description |
| :--- | :---: | :--- | :--- |
| `1..8` | 8 | `CP-CAO-ID` | 8-character CAO Applicant ID |
| `9..13` | 5 | `CP-COURSE-CODE` | 5-character course code |
| `14..16` | 3 | `CP-POINTS` | 3-digit points (`000`–`640`) |
| `17..19` | 3 | `CP-RANDOM-NUM` | 3-digit tie-breaker generated via `FUNCTION RANDOM` (`000`–`999`) |

Sample anonymized records:

```text
X1234567LM050440312
X1234567LM051440745
X1234567LM090440109
```

### 2. Applicants by County Report — `output/COUNTY-REPORT.TXT`

Generated using COBOL Report Writer (`RD COUNTY-REPORT`) after sorting applicants by extracted county name (`SORT COUNTY-SORT-FILE ON ASCENDING KEY CS-COUNTY`). Prints each county, its applicant count (`SUM`), and the total applicant count.

### 3. UL First-Choice Course Report — `output/COURSE-REPORT.TXT`

Generated using COBOL Report Writer (`RD COURSE-CHOICE-REPORT`) after filtering applicants whose first choice begins with `LM` and sorting by course code (`SORT COURSE-SORT-FILE ON ASCENDING KEY CRS-COURSE-CODE`). Prints each UL course code, its first-choice count, and the total UL first choices.

### Sample Terminal Output (Anonymized)

```text
====================================
    MATCHING EXAM RESULTS
====================================
MATCHED APPLICANT ID: X1234567

------------------------------------
       MATCHING SUMMARY
------------------------------------
TOTAL APPLICANT RECORDS:      0021
TOTAL EXAM-RESULTS RECORDS:   0001
TOTAL MATCHED RECORDS:        0001
APPLICANTS WITHOUT RESULTS:   0020
UNMATCHED EXAM RECORDS:       0000
------------------------------------

====================================
   COURSE POINTS CALCULATION
====================================
APPLICANT ID: X1234567 | GEN REQ: Y | POINTS: 440
COURSE-POINTS RECORDS WRITTEN: 00010
INELIGIBLE COURSES OMITTED:    00000
```

---

## Installation and Setup (Windows)

1. **Install GnuCOBOL 3.2.0** (for example, extracted to `C:\Users\lenovo\Downloads\GnuCOBOL`).
2. **Clone the repository:**
   ```cmd
   git clone https://github.com/ubadtermux/CAO-Applicant-System.git
   cd CAO-Applicant-System
   ```
3. **Open the project in VS Code:**
   ```cmd
   code .
   ```
4. **Activate the GnuCOBOL environment** in Windows Command Prompt (required before running `cobc` unless GnuCOBOL `bin` is already on your system `PATH`):
   ```cmd
   call "C:\Users\lenovo\Downloads\GnuCOBOL\set_env.cmd"
   ```
5. **Verify the compiler version:**
   ```cmd
   cobc --version
   ```
6. **Compile and run** using the commands in the next two sections.

---

## Compilation

Compile the main program and all three subprograms into `build\CAOAPPS.exe`:

```cmd
cobc -I src -x -Wall -o build\CAOAPPS.exe src\CAOAPPS.cbl src\MATHBON.cbl src\GENREQ.cbl src\SPECREQ.cbl
```

### Why These Files and Flags Are Used

- **All four `.cbl` files (`CAOAPPS.cbl`, `MATHBON.cbl`, `GENREQ.cbl`, `SPECREQ.cbl`):** `CAOAPPS` statically links and calls `MATHBON`, `GENREQ`, and `SPECREQ` via `CALL` statements, so all four compilation units must be compiled and linked together.
- **`-I src`:** Adds the `src` directory to the copybook search path so `COPY "caosubj.cpy".` and `COPY "caocommon.cpy".` resolve cleanly.
- **`-x`:** Builds a standalone executable (`CAOAPPS.exe`).
- **`-Wall`:** Enables compiler warnings to catch potential issues during compilation.
- **`-o build\CAOAPPS.exe`:** Places the compiled executable in the `build\` directory.

---

## Running the Application

Run the executable from the project root directory (`C:\COBOL-PROJECT\CAO-Applicant-System`):

```cmd
build\CAOAPPS.exe
```

When executed, the program runs through the following stages:

1. **Applicant Validation & Display:** Reads `input/CAOAPPS.DAT`, validates all records, and displays the first three applicant records.
2. **Applicant Search Prompt:** Prompts `Enter Applicant ID:` (`ACCEPT WS-SEARCH-ID`) and displays the matching record if found (for example, sample test ID `A6657391` in the sample dataset).
3. **Exam-Results Matching:** Reads `input/LC-Results.dat`, matches CAO IDs, and prints the matching summary.
4. **Course Points Calculation:** Invokes `MATHBON`, `GENREQ`, and `SPECREQ` for matched applicants and writes `output/COURSE-POINTS.DAT`.
5. **Report Generation:** Sorts and writes `output/COUNTY-REPORT.TXT` and `output/COURSE-REPORT.TXT` using COBOL Report Writer and displays both reports in the terminal.
6. **Processing Completion:** Prints total, valid, and invalid applicant counts.

---

## Sample Testing Results

The following results were observed when running the compiled application against the project's sample test dataset (`input/CAOAPPS.DAT` and `input/LC-Results.dat` with sample test ID `A6657391` entered at the search prompt). These figures reflect this specific sample dataset and will vary with other input files:

| Metric | Sample Test Result |
| :--- | :---: |
| Total applicant records | 21 |
| Valid applicants | 21 |
| Invalid applicants | 0 |
| Total exam-results records | 1 |
| Total matched records | 1 |
| Applicants without results | 20 |
| Unmatched exam records | 0 |
| General requirements (`GEN REQ`) for matched sample applicant | `Y` |
| Calculated points for matched sample applicant | 440 |
| Course-points records written (`output/COURSE-POINTS.DAT`) | 10 |
| Ineligible courses omitted | 0 |
| Total applicants in county report (`output/COUNTY-REPORT.TXT`) | 21 |
| Total UL first choices (`output/COURSE-REPORT.TXT`) | 20 |

---

## COBOL Concepts Demonstrated

- **Four COBOL Divisions:** `IDENTIFICATION DIVISION`, `ENVIRONMENT DIVISION`, `DATA DIVISION`, and `PROCEDURE DIVISION` across all four program units.
- **Free-Format Source:** `>>SOURCE FORMAT IS FREE` directive.
- **Sequential File Processing & Error Handling:** `ORGANIZATION IS LINE SEQUENTIAL`, `FILE STATUS` checking (`"00"`, `"10"`, error handling), `OPEN`, `READ`, `WRITE`, and `CLOSE`.
- **Copybooks:** `COPY "caosubj.cpy".` and `COPY "caocommon.cpy".` for reusable data definitions.
- **Modular Subprograms:** `CALL "MATHBON"`, `CALL "GENREQ"`, and `CALL "SPECREQ"` with `LINKAGE SECTION` parameters and `GOBACK`.
- **Tables and Searching:** Fixed-size tables (`OCCURS 500 TIMES`, `OCCURS 14 TIMES`, `OCCURS 10 TIMES`) and `SEARCH SubjectTable` with `INDEXED BY Sub`.
- **Conditional Logic & Modular Paragraphs:** `EVALUATE`, `IF/ELSE`, `PERFORM VARYING`, `PERFORM UNTIL`, and single-purpose paragraphs.
- **Internal Sorting:** `SD` sort files (`COUNTY-SORT-FILE`, `COURSE-SORT-FILE`) with `SORT ... ON ASCENDING KEY ... INPUT PROCEDURE ... OUTPUT PROCEDURE` (`RELEASE` / `RETURN`).
- **COBOL Report Writer:** `REPORT SECTION`, `RD` definitions with `CONTROLS ARE FINAL`, `PAGE HEADING`, `DETAIL`, `CONTROL FOOTING` with `SUM`, and `INITIATE` / `GENERATE` / `TERMINATE`.
- **Intrinsic Functions:** `FUNCTION TRIM`, `FUNCTION UPPER-CASE`, `FUNCTION LENGTH`, `FUNCTION CURRENT-DATE`, `FUNCTION RANDOM`, and `FUNCTION INTEGER`.

---

## Future Improvements

- Add larger sample Leaving Certificate result datasets covering more matched applicants across multiple counties and edge cases.
- Expand automated regression test scripts to cover additional grade, language, and course-requirement combinations.
- Write rejected or malformed input records to a dedicated error/audit log file for easier diagnostics.
- Enhance Report Writer layouts with report dates, page numbers, and aligned column formatting.
- Support additional special course requirements if new CAO course codes are added.

---

## Author

**Mohammad Ubad**  
GitHub: https://github.com/ubadtermux  
LinkedIn: https://www.linkedin.com/in/mohammad-ubad-b2859028a
