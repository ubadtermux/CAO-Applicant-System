\# CAO Applicant Processing System



A COBOL-based applicant processing application developed using GnuCOBOL.



\## Project Overview



This project reads and processes CAO applicant records containing applicant IDs, names, addresses, and course choices.



\## Technologies Used



\- COBOL

\- GnuCOBOL 3.2.0

\- Visual Studio Code

\- Git and GitHub



\## Current Features



\- Reads applicant records from a sequential input file.

\- Handles 8-character and 9-character applicant IDs.

\- Extracts applicant names and addresses.

\- Processes 10 course choices per applicant.

\- Successfully processes 21 applicant records.



\## Project Structure



```text

CAO-Applicant-System/

├── input/

├── output/

├── src/

│   └── CAOAPPS.cbl

├── build/

└── .gitignore

```



\## Compile and Run



Compile:



```bash

cobc -x -o build/CAOAPPS.exe src/CAOAPPS.cbl

```



Run on Windows:



```bash

build\\CAOAPPS.exe

```



\## Development Status



Currently implementing applicant search, validation, CAO points calculation, and output-file generation.



\## Author



Mohammad Ubad



GitHub: https://github.com/ubadtermux

