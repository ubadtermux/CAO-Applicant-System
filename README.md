# CAO Applicant Processing System

A COBOL-based applicant processing and Leaving Certificate CAO points calculation system developed using **GnuCOBOL 3.2.0**, based on the University of Limerick CAO Points Calculator exercise.

## Features

- **Applicant Processing & Validation**: Reads applicant records from `input/CAOAPPS.DAT`, validates IDs, names, addresses, and 10 course choices, displays the first three records, and tracks valid/invalid counts.
- **Interactive Applicant Search**: Searches `input/CAOAPPS.DAT` by CAO applicant ID (`SEARCH-APPLICANT`).
- **Leaving Certificate Result Matching**: Reads `input/LC-Results.dat` (92-character records with 14 subject-grade entries), matches 8-character CAO IDs, ignores duplicate result records, and prints a matching summary.
- **Leaving Certificate Points & Mathematics Bonus (`MATHBON`)**:
  - Validates subject codes against `src/caosubj.cpy` and scores Higher (`HA1`–`HD3`) and Ordinary (`OA1`–`OD3`) grades.
  - Deduplicates subject entries so no subject or bonus is counted more than once.
  - Calls `MATHBON` to award Higher Level Mathematics (`MTH`) bonus points (`HA1`=+40 down to `HC3`=+5) before selecting the best 6 subjects.
- **General & Special Course Requirements (`GENREQ`, `SPECREQ`)**:
  - Calls `GENREQ` to enforce at least 2 Higher Level subjects `>= HC3`, 6 total passing subjects `>= OD3`, plus `OD3+` in `MTH`, `ENG`, and an accepted language (`IRS, ENG, FRH, SPH, GER, ITA, DUT, DAN, GRM, POR, RUS`). Applicants failing general requirements receive `000` points.
  - Calls `SPECREQ` per course choice to enforce special requirements (`LM020`, `LM021`, `LM050`, `LM051`); courses failing special requirements are not awarded points.
- **Course Points Output (`output/COURSE-POINTS.DAT`)**: Writes 19-character records (`8` CAO ID + `5` course code + `3` points + `3` `FUNCTION RANDOM` tie-breaker) in ascending CAO ID order, preserving each applicant's 10 course choices in original order.
- **COBOL Report Writer Reports**:
  - `output/COUNTY-REPORT.TXT`: Applicants by county (extracted from `,CO. <County>.`) with control-break subtotals and grand total.
  - `output/COURSE-REPORT.TXT`: First-choice University of Limerick (`LM*`) course counts and total UL first choices.

## Project Structure

```text
CAO-Applicant-System/
├── input/
│   ├── CAOAPPS.dat
│   └── LC-Results.dat
├── output/
│   ├── COURSE-POINTS.DAT
│   ├── COUNTY-REPORT.TXT
│   └── COURSE-REPORT.TXT
├── src/
│   ├── CAOAPPS.cbl
│   ├── MATHBON.cbl
│   ├── GENREQ.cbl
│   ├── SPECREQ.cbl
│   ├── caocommon.cpy
│   └── caosubj.cpy
├── build/
│   └── CAOAPPS.exe
├── .gitignore
└── README.md
```

## Input & Output Formats

- **`input/CAOAPPS.DAT`** (`LINE SEQUENTIAL`):
  - `1..8`: 8-char CAO number (or `1..9` when col 10 is space in display/search)
  - `9..68`: 60-char applicant name
  - `69..168`: 100-char address ending in `,CO. <County>.`
  - `169..218`: 10 × 5-char course choices
- **`input/LC-Results.dat`** (`LINE SEQUENTIAL`, 92 chars):
  - `1..8`: 8-char CAO number
  - `9..92`: 14 × 6-char entries (`3`-char subject code + `3`-char grade)
- **`output/COURSE-POINTS.DAT`** (`LINE SEQUENTIAL`, 19 chars):
  - `1..8`: 8-char CAO number
  - `9..13`: 5-char course code
  - `14..16`: 3-digit calculated points (`000`–`640`)
  - `17..19`: 3-digit `FUNCTION RANDOM` tie-breaker (`000`–`999`)

## Compile and Run (Windows / GnuCOBOL 3.2.0)

Activate the GnuCOBOL environment and compile all source modules:

```bat
C:\Users\lenovo\Downloads\GnuCOBOL\set_env.cmd cobc -x -I src -o build\CAOAPPS.exe src\CAOAPPS.cbl src\MATHBON.cbl src\GENREQ.cbl src\SPECREQ.cbl
```

Run the compiled program (example with `A6657391` for the interactive search prompt):

```bat
echo A6657391 | C:\Users\lenovo\Downloads\GnuCOBOL\set_env.cmd build\CAOAPPS.exe
```

## Author

Mohammad Ubad  
GitHub: https://github.com/ubadtermux
