# Implementation Plan: Programming in C Summative (30/30 Target)

## Goal Description

Design, implement, stress-test, and document all five compulsory projects for the **Programming_C_Summative** assessment (30 points total: 5 technical projects at 5 points each, plus 5 points for the 10-15 minute live demo / presentation recording), due **Thursday, November 26, 2026 at 11:59 PM**.

This plan engineers every deliverable cleanly around the highest grading tier (Exemplary, 5/5 per project) by closing common grading traps early:
- **Zero broken builds or unhandled edge cases** (integer overflow, `NaN`, duplicate IDs, division by zero, `NULL` allocation checks, trailing whitespace, long input lines, and inaccessible files).
- **Strict adherence to algorithmic rules**, notably manual searching and manual sorting with **zero use of `qsort()`** in Projects 3 and 4, and lock-free independent thread workspaces joined safely with `pthread_join()` in Project 5.
- **Modular architecture** using `.h` header files, cohesive `.c` modules, and `Makefile` automation rather than bloated single-file monoliths.
- **Unified public GitHub repository** and an executive-grade PDF/DOCX submission compiled via `markdown-doc-studio`, paired with a live demo runbook and Q&A defense sheet.

```mermaid
flowchart TB
    REPO["Public GitHub Repo: Programming_C_Summative"]
    REPO --> P1["Project 1: Arduino + Tinkercad\nOccupancy & Access Control"]
    REPO --> P2["Project 2: Linux Bash\nSystem Health Monitor"]
    REPO --> P3["Project 3: Modular C\nStudent Analytics & Persistence"]
    REPO --> P4["Project 4: Modular C\nSales Engine, Fn Pointers & Callbacks"]
    REPO --> P5["Project 5: POSIX Pthreads C\nParallel Document Analyzer"]
    P1 & P2 & P3 & P4 & P5 --> DOC["Submission Package\nPDF + DOCX + Demo Runbook"]
```

---

## User Review Required

> [!IMPORTANT]
> **Sandbox Environment Boundaries (Honest Execution Assessment):**
> 1. **WSL / Linux inside Sandbox:** Running `wsl.exe` inside the terminal sandbox fails with `Wsl/E_ACCESSDENIED`, and local `MinGW gcc` is inaccessible inside the sandbox. MSVC (`cl.exe`) and Git Bash (`bash.exe`) work inside the sandbox. Projects 3 and 4 (plus Project 1's pure logic tests) will be compiled and stress-tested inside the sandbox with MSVC `/W4 /WX`, whereas **Project 2 (full Linux runtime)** and **Project 5 (`gcc -pthread`)** require running verification commands in your Ubuntu/WSL environment (either approved outside the sandbox or executed by you locally to capture terminal screenshots).
> 2. **Tinkercad Hardware Simulation (Project 1):** Browser UI interaction is manual on your end. We will provide the verified pin-out, wiring instructions, conflict-free Arduino sketch, and host-side state-machine tests; you will build the circuit in Tinkercad, run the tests, and capture the circuit + LCD + Serial Monitor screenshots.

> [!WARNING]
> **Hard Submission & Grading Constraints:**
> - **Manual Sorting Only (Projects 3 & 4):** Both Project 3 (page 12) and Project 4 (page 17) explicitly forbid `qsort()`. Every sort must be hand-written (we will use Merge Sort / Selection Sort driven by comparator callbacks).
> - **Dynamic Allocation + `free()` on Arduino (Project 1):** Naively calling `malloc()` in `setup()` without `free()` fails "Validate allocation and release memory using `free()` where appropriate." Our sketch will dynamically allocate both the state struct (`calloc`) and a bounded event batch buffer (`malloc`/`free`) with strict `NULL` checks.
> - **Nested Pointer Serialization (Project 3):** Because `struct Student` holds a dynamic `struct Course *courses` pointer, dumping raw `struct Student` bytes directly with `fwrite()` would write invalid memory addresses to disk. We will implement structured length-prefixed serialization that reconstructs each student's heap course array cleanly on load.

---

## Open Questions

> [!IMPORTANT]
> Please confirm these 5 decisions before implementation begins:
>
> 1. **Linux Verification Workflow (`Project 2` & `Project 5`):** Do you have an active Ubuntu/WSL environment on your machine to run the automated test script and capture screenshots for CPU/memory/disk monitoring and multi-threaded execution, or should we run single WSL verification steps outside the sandbox when testing?
> 2. **GitHub Repository Name & Student Banner:** Confirm whether to initialize under `C:\Users\HP\Programming_C_Summative` (matching `https://github.com/Code-with-Gideon/Programming_C_Summative`, public until grades are published) with Name `Erioluwa Gideon Olowoyo` and Student ID `1376251039`.
> 3. **Project 3 Pass/Fail Aggregation Rule:** For the cohort summary report ("Number of students passing and failing"), should a student with `>= 1` courses be counted as **Passing** when their weighted overall average is `>= 50%` (while per-course records separately show Pass/Fail per course) and students with `0` courses be listed separately as `Not Graded (0 courses)` so they do not skew min/max/pass counts?
> 4. **File Persistence Format (`Project 3` & `Project 4`):** Do you prefer **binary serialization** (demonstrating `fopen("wb"/"rb")`, `fread`/`fwrite`, and length-prefixed dynamic reconstruction) or human-inspectable **CSV/structured text**? (Binary with structured length headers scores strongly for "manipulate file system using structures", and we can include a readable export/display check alongside it.)
> 5. **Submission Upload Format:** Both `.pdf` and `.docx` are accepted on Canvas. Are you good with generating both via `markdown-doc-studio` and uploading the **`.pdf`** so code blocks, wiring tables, Mermaid diagrams, and screenshots stay pixel-accurate across graders' computers?

---

## Proposed Changes

### Repository Scaffold & Shared Build System

#### [NEW] .gitignore
Ignore compiled binaries (`*.exe`, `*.o`, `*.obj`, `*.out`), runtime test scratch files, and local `.docx`/`.html` intermediates (or optionally keep final `.pdf` tracked as done in Project 2).

#### [NEW] README.md
Executive project directory map, build instructions (`make` / `gcc` flags `-Wall -Wextra -Werror -std=c99 -pthread`), Arduino wiring overview, Linux script usage, and sample test commands.

---

### Project 1: Smart Occupancy Monitoring and Access Control System (`Project1_Smart_Occupancy/`)

Designed around non-blocking timing (`millis()`), conflict-free Arduino Uno pin mapping, pull-down button hardware matching the components table, and clean pointer/struct dynamic memory patterns safe for ATmega328P's 2 KB SRAM.

**Pin Map (Conflict-Free for Tinkercad):**

| Component | Arduino Uno Pin | Circuit Detail |
| :--- | :--- | :--- |
| Entry Push Button | `D8` | +5V through switch to D8 + 10k Ohm pull-down resistor to GND (active-HIGH) |
| Exit Push Button | `D9` | +5V through switch to D9 + 10k Ohm pull-down resistor to GND (active-HIGH) |
| Green LED | `D10` | Pin 10 -> 220 Ohm resistor -> Anode (+) -> Cathode (-) to GND |
| Red LED | `D13` | Pin 13 -> 220 Ohm resistor -> Anode (+) -> Cathode (-) to GND |
| 16x2 LCD (`LiquidCrystal`) | `RS=12, E=11, D4=5, D5=4, D6=3, D7=2` | VSS/RW/K -> GND; VDD -> 5V; V0 -> Potentiometer/resistor divider; A -> 220 Ohm to 5V |

#### [NEW] smart_occupancy.ino
- **Structs & Pointers:**
  - `typedef struct { int currentCount; int maxCapacity; unsigned long totalEntries; unsigned long totalExits; unsigned long rejectedEntries; unsigned long rejectedExits; bool lcdDirty; } OccupancyRecord;`
  - `typedef struct { uint8_t pin; int lastRaw; int stableState; unsigned long lastChangeMs; } DebouncedButton;`
  - `typedef struct { unsigned long timestampMs; char action; int resultingCount; } EventEntry;`
- **Dynamic Memory & `free()` Safety:**
  - Allocate `OccupancyRecord *gOccupancy = (OccupancyRecord *)calloc(1, sizeof(OccupancyRecord));` in `setup()`, checking `if (gOccupancy == NULL)` and signaling fatal allocation failure via Serial + rapid LED blink.
  - Maintain a compact heap batch log (`EventEntry *gBatchLog = (EventEntry *)malloc(...)`) that logs timestamps cleanly and flushes + `free()`s + reallocates on Serial `RESET` or `FLUSH` commands (and every 8 events), demonstrating real `calloc`/`malloc`/`free` lifecycle without fragmenting 2 KB SRAM.
- **Non-Blocking State Machine (`millis()`):**
  - 50 ms edge-triggered button debouncing (pressing and holding a button increments/decrements **exactly once**, preventing runaway counts).
  - 250 ms periodic LCD refresh (`if (millis() - lastLcdMs >= LCD_INTERVAL_MS && gOccupancy->lcdDirty)`).
  - Rejection feedback: attempting Entry at max capacity rejects increment, logs `[ERROR] Capacity full! Entry denied.` to Serial, updates rejected counter, keeps Green OFF / Red ON (plus non-blocking brief pulse if already ON), and keeps `currentCount == maxCapacity`. Attempting Exit at `0` logs `[ERROR] Facility empty! Exit denied.` without going negative.
  - Serial control commands (`STATUS`, `RESET`, `CAP <n>`) so you can demonstrate dynamic reconfiguration and `free()`/`calloc()` cleanup live during your 10-15 minute demo.

#### [NEW] wiring_guide.md
Step-by-step Tinkercad component placement checklist, ASCII/Mermaid schematic, and exact verification test cases (0 -> 1 -> max -> rejected entry -> exit -> 0 -> rejected exit).

#### [NEW] logic_test/test_occupancy.c
Host-compiled C unit test validating the pure state transitions, debounce edge logic, boundary clamping, pointer updates, and `calloc`/`free` invariants locally before pasting into Tinkercad.

---

### Project 2: Linux System Health and Resource Monitoring Manager (`Project2_Linux_System_Monitor/`)

#### [NEW] system_monitor.sh
Pure POSIX/GNU Bash monitoring suite engineered to run cleanly on minimal Linux / WSL without failing if optional packages like `sysstat` are absent:
- **Zero-Dependency Metric Collectors:**
  - **System Info:** `hostname`, `/etc/os-release`, `uname -r`, `uptime -p`, `date`.
  - **CPU Utilization:** Samples `/proc/stat` across a 0.5 s window with `LC_ALL=C awk` for accurate user+system CPU %, falling back to `top -bn1` if `/proc/stat` is unavailable, plus top 5 CPU processes (`ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu`).
  - **Memory Utilization:** Parses `/proc/meminfo` (or `free -m`) via `awk` (`LC_ALL=C`) to compute Total, Used, Available (MB), and utilization `%`.
  - **Disk Utilization:** Runs `df -P -h` filtering out pseudo-filesystems (`tmpfs`, `devtmpfs`, `efivarfs`) and flags any filesystem exceeding the disk threshold.
- **Configurable Threshold Warnings:** Interactive threshold validation (`1-100` integer check) for CPU, Memory, and Disk, automatically raising `[WARNING]` banners and writing entries to `activity.log`.
- **Safe Process Search & Protected Termination:**
  - Search running processes by numeric PID or case-insensitive command name, showing `PID`, `PPID`, `USER`, `%CPU`, `%MEM`, `STAT`, `COMMAND`.
  - Protected process guard: rejects terminating `PID <= 1`, self PID `$$`, parent shell `$PPID`, kernel threads (`[...]`), critical system daemons (`systemd`, `init`, `kthreadd`, `sshd`, `dbus-daemon`, `journald`), and processes owned by other users when unprivileged, **plus** requires explicit `y/N` confirmation before sending `SIGTERM` and inspects `kill` exit status cleanly.
- **Timestamped Reporting & Log Management:**
  - Generates `system_health_report_YYYY-MM-DD_HH-MM-SS.txt` inside a validated, user-chosen directory (verifying existence, write access, or offering `mkdir -p` with error checks).
  - Maintains `system_monitor_activity.log` for every action, warning, report export, and termination attempt, with full View and confirmed Clear (`y/N`) menu options.
- **10-Option Interactive Menu** matching all 10 required menu items (pages 8-9).

#### [NEW] test_monitor.sh
Automated Bash verification script validating syntax (`bash -n`), invalid menu rejections, bad threshold inputs, non-existent/protected PID 1 termination blocks, missing/read-only report directories, and report/log generation on Linux.

---

### Project 3: Student Academic Records and Performance Analytics System (`Project3_Student_Analytics/`)

Multi-file modular C99 project demonstrating nested dynamic memory (`Student *` array holding per-student `Course *` arrays), manual searching, manual sorting (no `qsort()`), statistical analytics, and structured binary persistence.

#### [NEW] utils.h / utils.c
Defensive `fgets`-based input parsing (`read_int_range`, `read_float_range`, `read_nonempty_line`), buffer overflow flushing, `ERANGE` / `NaN` / `Inf` guards, whitespace trimming, and case-insensitive string utilities (`str_casecmp`, `str_contains_nocase`).

#### [NEW] student.h / student.c
- Structures:
  ```c
  typedef struct {
      char code[16];
      char name[64];
      float marks_obtained;
      float max_marks;
  } Course;

  typedef struct {
      int student_id;
      char first_name[40];
      char last_name[40];
      char programme[64];
      int year_of_study;
      int num_courses;
      int course_cap;
      Course *courses;
  } Student;

  typedef struct {
      Student *items;
      int count;
      int capacity;
  } StudentRegistry;
  ```
- CRUD operations with pointer traversal (`Student *p = reg->items; p < end; p++`), duplicate Student ID prevention, duplicate course code prevention per student, `marks <= max_marks` and `max_marks > 0` checks, and `realloc` safety (`tmp = realloc(...)` before overwriting pointer; nested `free(target->courses)` on student delete and registry teardown).

#### [NEW] analytics.h / analytics.c
- **Overall Average Helper:** Computes weighted academic average `(sum(marks_obtained) / sum(max_marks)) * 100.0f` cleanly, avoiding division by zero when `num_courses == 0` or `sum_max == 0`.
- **Manual Search Functions:** Search by ID (displays single student detail), First or Last Name (partial case-insensitive match), and Programme (all matching students).
- **Manual Sorting (Explicitly NO `qsort()`):** Hand-written Merge Sort / Selection Sort supporting:
  1. Student ID (ascending)
  2. Student Name (alphabetical last name, then first name, case-insensitive)
  3. Overall Academic Average (descending, placing 0-course ungraded records cleanly at bottom)
  4. Programme of Study (alphabetical, tie-breaking by ID)
- **Full 8-Metric Performance Report:** Total students, total course enrollments, overall cohort average, highest & lowest average students (excluding 0-course students from ranking and noting ungraded count clearly), passing/failing student counts (`>= 50%`), dynamic per-course aggregate average across all students enrolled in each course code, and dynamic per-programme student distribution.

#### [NEW] storage.h / storage.c
- **Nested Dynamic Serialization (`students_data.bin`):** Writes magic header (`"SREC"` + version + `reg->count`), then for each student writes fixed scalar fields (`id`, names, `programme`, `year`, `num_courses`) followed by `fwrite(s->courses, sizeof(Course), s->num_courses, fp)`. On load, validates header and allocation bounds, rebuilds every `s->courses` array via `malloc`/`calloc`, handles partial/corrupt read cleanup safely without leaks, and starts cleanly with an empty registry if no file exists yet (plus optional seed-sample loader for quick demoing!).

#### [NEW] main.c & Makefile
Clean menu-driven driver with auto-load on start, explicit Save/Load menu options, dirty-state prompt before exit, and `test_p3.c` automated stress verification.

---

### Project 4: Sales Transaction Processing and Analysis System (`Project4_Sales_Analysis/`)

Multi-file modular C99 system centered on **function pointers**, **callback predicates with `void *` context**, **manual sorting via comparator callbacks (no `qsort()`)**, dynamic `realloc` storage, and binary file persistence.

#### [NEW] sales.h / sales.c
- Structure:
  ```c
  typedef struct {
      int transaction_id;
      char product_name[64];
      int quantity;
      double unit_price;
      double total_amount;
      char transaction_date[12]; // YYYY-MM-DD validated
  } Transaction;
  ```
- Dynamic array (`capacity` doubling via `realloc`), CRUD operations (preventing duplicate IDs, validating quantity > 0, unit_price >= 0, real calendar date validation checking leap years/days per month, auto-recomputing `total_amount = quantity * unit_price`), pointer iteration across records.

#### [NEW] analytics.h / analytics.c
- **Function Pointer Operations Table (Requirement B):** Typedef `typedef double (*SalesAggregateFn)(const Transaction *arr, int count, int *out_index);` dispatched at runtime via `struct MetricEntry metrics[5]`:
  1. Total Revenue
  2. Average Transaction Value (div-by-zero guarded)
  3. Highest-Value Transaction
  4. Lowest-Value Transaction
  5. Total Units Sold
- **Callback Functions with Context (Requirement C):**
  - `typedef int (*TxPredicate)(const Transaction *tx, const void *ctx);`
  - Higher-order functions `filter_transactions(..., TxPredicate cb, const void *ctx)` and `count_transactions(..., TxPredicate cb, const void *ctx)` invoked with callbacks `cb_amount_above`, `cb_product_equals`, and `cb_date_equals`.
- **Manual Search & Manual Sort with Comparator Callbacks (Requirement E, NO `qsort()`):**
  - Search by ID, Product Name (case-insensitive), and Transaction Amount (epsilon `fabs(tx->total_amount - target) < 0.01`).
  - `typedef int (*TxComparator)(const Transaction *a, const Transaction *b);`
  - Hand-written Selection/Insertion Sort accepting `TxComparator` callbacks (`cmp_tx_id`, `cmp_tx_product`, `cmp_tx_total`) with ascending/descending flag.
- **Comprehensive Sales Report (Requirement F):** All 6 required metrics including revenue generated by a user-selected product.

#### [NEW] storage.h / storage.c, utils.h / utils.c, main.c, Makefile
- Suggested 12-option menu (`1..11` + `0. Exit`) matching pages 18-19 verbatim.
- Binary persistence (`sales_data.bin`) + error-handled auto-load on startup + sample seed option + automated adversarial verification (`test_p4.c`).

---

### Project 5: Multi-threaded Document Search and Analysis System (`Project5_Multithreaded_Search/`)

CLI-driven POSIX Threads (`pthread.h`) analyzer demonstrating lock-free concurrent file processing across an arbitrary number of input documents passed via `argv`.

#### [NEW] analyzer.h / analyzer.c
- Per-thread isolated state structure (eliminating synchronization overhead during analysis):
  ```c
  typedef struct {
      int thread_index;        // 1-based display ID
      const char *input_path;
      const char *keyword;
      char report_path[512];
      long total_lines;
      long total_occurrences;
      long matching_lines_count;
      long *match_line_nums;   // Dynamically grown via realloc
      size_t match_cap;
      int success;
      char error_msg[128];
  } FileTask;
  ```
- **Dynamic Line Reader (`read_line_dynamic`):** Reads lines of arbitrary length using `realloc` so keywords are never missed or double-counted across fixed `fgets` chunk boundaries.
- **Case-Insensitive Substring Matcher (`count_keyword_in_line`):** Counts every non-overlapping case-insensitive occurrence (`tolower`) within each line (`line_hits`) and records the 1-based line number once if `line_hits > 0`.
- **Per-Thread Report Generator:** Builds `<stem>_report.txt` cleanly (e.g., `document1.txt` -> `document1_report.txt`), writes all 7 mandatory fields (input filename, search keyword, total lines processed, total occurrences, matching line count, comma-separated matching line numbers or `None`, processing status), and checks write errors.

#### [NEW] utils.h / utils.c, main.c, Makefile, samples/
- Argument validation (`argc < 3` prints usage and exits safely; empty keyword rejected).
- Allocates `pthread_t *threads`, `int *created`, and `FileTask *tasks` with `calloc`, tracks creation success individually so `pthread_join()` only runs on created threads, and handles individual file/thread failures gracefully without killing sibling workers.
- Terminal output matching pages 22-23 (`===== MULTI-THREADED DOCUMENT ANALYZER =====` and `===== PROCESSING SUMMARY =====`).
- Sample documents (`samples/document1.txt`, `document2.txt`, `document3.txt`) showcasing multi-match lines, mixed casing (`"IoT"`, `"iot"`, `"IOT"`), zero-match documents, and a missing-file error-handling test case.

---

### Deliverables, Documentation & Live Demo Prep

#### [NEW] Summative_Submission_Doc.md -> .docx + .pdf
Master technical report compiled via `markdown-doc-studio` (zero em-dashes, humanized pre-2010 engineering prose, no rubric/prompt meta-references inside the report body) containing:
- Project 1-5 architectures, Mermaid diagrams, full verified source code, test transcripts, adversarial edge-case proof, and hardware/OS screenshots.

#### [NEW] Live_Demo_Runbook.md
Internal 10-15 minute demo script & technical Q&A defense prep (not submitted inside the PDF, used strictly to rehearse confident live execution and oral defense questions for the 5-pt Presentation criterion).

---

## Verification Plan

### Automated Tests (Host-Executable in Sandbox + Linux Follow-Up)
1. **Project 1 Logic Test (Sandbox MSVC `/W4 /WX`):**
   - Run `cl /nologo /W4 /WX Project1_Smart_Occupancy/logic_test/test_occupancy.c` asserting debouncing edge rejection, upper/lower clamping (`0..maxCapacity`), pointer mutation, and `calloc`/`free` cycles.
2. **Project 3 & Project 4 Adversarial Harness (Sandbox MSVC `/W4 /WX`):**
   - Compile all multi-file `.c` targets with `/W4 /WX` (zero warnings tolerated) and pipe automated test scripts covering: CRUD, duplicate IDs, invalid grades/dates/prices, manual search on all keys, manual sort on all keys (`qsort` symbol explicitly audited absent with regex check), function pointer / callback filtering, div-by-zero on empty datasets, `Save -> Exit -> Restart -> Reload` persistence round-trip, and exit memory-free verification.
3. **Project 2 & Project 5 Syntax + Linux Execution Checks:**
   - Run `C:\Program Files\Git\bin\bash.exe -n Project2_Linux_System_Monitor/system_monitor.sh` in sandbox.
   - Run **Linux verification commands** (on WSL / Ubuntu, either approved outside sandbox or run directly by user with our test script):
     - `bash Project2_Linux_System_Monitor/test_monitor.sh`
     - `cd Project5_Multithreaded_Search && make && ./document_analyzer "IoT" samples/document1.txt samples/document2.txt samples/document3.txt samples/missing.txt`
     - `valgrind --leak-check=full` (if installed on WSL) or `-fsanitize=address` check on Projects 3, 4, and 5!

### Manual Verification (User Actions Required)
1. Assemble the Tinkercad circuit using `Project1_Smart_Occupancy/wiring_guide.md`, paste `smart_occupancy.ino`, test entry/exit buttons, max-full red LED & serial error, empty-exit error, and capture screenshots.
2. Run Project 2 and Project 5 in a Linux/WSL terminal (if not run via sandbox bypass) to capture CPU/memory/disk screenshots, sample reports, and thread output for inclusion in `Summative_Submission_Doc.md` before final PDF export.
3. Rehearse the 10-15 minute demo using `Live_Demo_Runbook.md`.
