# Demo Recording Script (Plain English, 10 to 12 Minutes)

**Presenter:** Erioluwa Gideon Olowoyo (ID: `1376251039`)  
**Goal:** Keep the whole video between **10 and 12 minutes**. Do NOT click every single submenu in Projects 3 and 4; run the quick demo clicks below so you stay relaxed and finish on time.

### Quick Word Guide (Read Out Loud Naturally)
- `millis()` -> say **"the Arduino timer clock"**
- `calloc` / `malloc` / `free` -> say **"grabbing memory from the heap and cleaning it up with `free`"**
- `/proc/stat` and `/proc/meminfo` -> say **"Linux's built-in system files inside `/proc`"**
- `qsort()` -> say **"the built-in quick-sort helper"**
- `void *ctx` -> say **"a flexible pointer that lets one filter work for numbers, names, or dates"**
- `pthreads` -> say **"POSIX threads"** (no need to spell out compiler flags like `-Wall -Wextra -Werror`)

---

## 0:00 - 0:45 | Quick Intro & GitHub Layout
- **Show on screen:** Your GitHub repo (`Programming_C_Summative`) and folder list in Ubuntu terminal (`ls`).
- **Say:**
  > "Hi, I am Erioluwa Gideon, Student ID 1376251039. Today I am walking through my five Programming in C summative projects. Every project sits in its own folder with its own main program, split header and code files, build scripts, and tests so each one builds and runs on its own."

---

## 0:45 - 3:00 | Project 1: Smart Occupancy Monitor (Tinkercad)
- **Show on screen:** Your Tinkercad tab -> click **Start Simulation** -> open **Serial Monitor** at the bottom right.
- **Click through quickly:**
  1. Press the **Exit button** (right button) while count is `0` -> point to the error message on Serial (`facility is already empty`).
  2. Hold the **Entry button** (left button) down for 1 full second -> point out it only counts **once**, not 5 times.
  3. Click **Entry** up to `8` -> point out `"Flushing Event Batch (8 entries)"` freeing and resetting the log automatically.
  4. Click **Entry** to `10` -> Green turns **OFF**, Red turns **ON**, LCD shows **`FULL!`**. Click Entry once more -> count stays capped at `10`.
  5. Click **Exit** once -> drops to `9`, Green light comes back **ON**.
  6. Type `STATUS` or `RESET` in Serial Monitor (optional 5 seconds).
- **Say:**
  > "This Arduino board tracks how many people are inside a room up to 10. I wired two push buttons with 10-kilohm pull-down resistors, two LEDs with 220-ohm resistors, and a 16-by-2 LCD screen with a potentiometer for contrast.
  >
  > Two design choices make this reliable. First, I never used `delay()` inside the loop. If you use `delay()`, the chip freezes and misses button clicks. Instead, I check the Arduino timer clock (`millis`) so button debounce takes 50 milliseconds and the LCD updates every quarter second without blocking anything. Second, my counter and 8-event log live in dynamic memory (`calloc` and `malloc`). After 8 events fill up, the code prints the batch to Serial, calls `free()` to release that block, and grabs a fresh one cleanly."

---

## 3:00 - 5:15 | Project 2: Linux System Health Monitor
- **Run in Ubuntu terminal:**
  ```bash
  bash Project2_Linux_System_Monitor/test_monitor.sh
  ./Project2_Linux_System_Monitor/system_monitor.sh
  ```
  (Inside the menu, run just **4 quick picks**: `1` Sys Info -> `2` CPU [press Enter] -> `6` Terminate -> type **`1`** to show `systemd` is blocked -> `7` Health Report [press Enter] -> `10` Exit.)
- **Say:**
  > "Project 2 is my Linux health check script. First I run the test script to show all checks pass. Inside the live menu, let me show system info and CPU usage.
  >
  > One important choice here: a lot of fresh Linux machines do not come with extra tools like `sysstat` pre-installed. So instead of failing on a missing tool, my script reads CPU ticks and RAM numbers straight out of Linux's built-in `/proc/stat` and `/proc/meminfo` files. Also, for safety, if someone tries to kill a critical system process like PID 1 (`systemd`) or a process they do not own, the script blocks them before touching `kill`. And every action gets logged with a timestamp and saved into a text health report."

---

## 5:15 - 7:30 | Project 3: Student Academic Records & Analytics
- **Run in Ubuntu terminal:**
  ```bash
  make -C Project3_Student_Analytics clean all test
  cd Project3_Student_Analytics && ./student_analytics
  ```
  (Run **4 quick picks**: `14` load 5 sample students -> `10` then `3` sort by average -> `11` academic summary report -> `12` then `2` then press Enter to save CSV -> `0` exit -> `cd ..`.)
- **Say:**
  > "Next is Project 3, the student records manager. Running `make clean all test` compiles all five C files cleanly and passes the unit tests. Inside the app, I will load the five sample students, sort them by their average score, and print the cohort summary report.
  >
  > Under the hood, I used two layers of dynamic memory: a resizable list of students, where each student also owns a resizable list of courses. Deleting a student frees their courses first so nothing leaks. Grades are weighted across total marks obtained over total max marks, students with zero courses stay separate under 'Not Graded' so nobody divides by zero, and sorting uses my own pointer selection sort rather than calling the built-in `qsort` helper. Everything saves cleanly to both a binary file and a CSV spreadsheet."

---

## 7:30 - 9:45 | Project 4: Sales Transaction Analyzer
- **Run in Ubuntu terminal:**
  ```bash
  make -C Project4_Sales_Analysis clean all test
  cd Project4_Sales_Analysis && ./sales_analysis
  ```
  (Run **5 quick picks**: `11` then `3` load 6 sample sales -> `5` then `1` Total Revenue -> `6` then `1` then `80` filter above 80 -> `8` then `3` then `2` sort descending -> `9` then type `Arduino Uno Kit` -> `0` exit -> `cd ..`.)
- **Say:**
  > "Project 4 is the sales transaction manager. Again, `make clean all test` compiles cleanly and passes all unit tests. I will load the six sample sales, calculate total revenue, filter sales above 80, sort from highest to lowest, and pull up a product report for Arduino Uno Kit.
  >
  > The big C concept here is function pointers and callbacks. Instead of repeating big switch blocks, the metrics menu picks functions out of an array of function pointers at runtime. The filter scanner accepts a callback function plus a generic pointer parameter so the same loop filters by price, product name, or date. Sorting uses comparator callbacks with our own in-place loop instead of `qsort`, and dates validate real calendar rules including leap-year February dates."

---

## 9:45 - 11:45 | Project 5: Multi-Threaded Document Search Engine
- **Run in Ubuntu terminal:**
  ```bash
  make -C Project5_Multithreaded_Search clean all
  bash Project5_Multithreaded_Search/tests/test_p5.sh
  cat Project5_Multithreaded_Search/sample_reports/document1_report.txt
  cat Project5_Multithreaded_Search/sample_reports/zero_matches_report.txt
  ```
- **Say:**
  > "Finally, Project 5 uses POSIX threads to search multiple text files at the same time. Here you can see all four threads start together for the keyword 'IoT' and finish in parallel, generating one report file per document. Notice `document2.txt` has lines longer than 256 characters, and `zero_matches.txt` finishes cleanly with zero matches.
  >
  > I designed this so each thread gets its own private data box (`FileTask`) and writes only to its own report file. Because threads do not share the same write buffer while scanning, they never collide or wait on locks. My line reader dynamically grows with `realloc` for long lines, and our test script proves that even if one input file is missing, the other threads still finish cleanly without crashing."

---

## 11:45 - 12:00 | Wrap-Up
- **Run quick cleanup (optional):**
  ```bash
  make -C Project3_Student_Analytics clean && make -C Project4_Sales_Analysis clean && make -C Project5_Multithreaded_Search clean
  ```
- **Say:**
  > "All five projects build cleanly on Ubuntu and pass their automated tests. Everything is pushed on GitHub, and thank you for watching."
