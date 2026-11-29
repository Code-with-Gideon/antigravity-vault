# Project 2 Assignment Submission
**Name:** Erioluwa Gideon Olowoyo  
**Student ID:** 1376251039  
**GitHub Repository:** https://github.com/Code-with-Gideon/Project-2_Assignment

---

## Project 1: Dynamic Academic Performance and Risk Analysis Engine

### 1. C Source Code (`Project1_Academic_Engine/main.c`)

```c
#define __USE_MINGW_ANSI_STDIO 1
#define _CRT_SECURE_NO_WARNINGS

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <math.h>

#define STUDENT_ID     "1376251039"
#define NAME_MAX_LEN   64
#define COURSE_MAX_LEN 64
#define PASS_MARK      50.0f
#define INITIAL_COUNT  12

struct Student {
    int id;
    char name[NAME_MAX_LEN];
    char course[COURSE_MAX_LEN];
    float grade;
};

typedef void (*MenuOp)(struct Student **records, int *count);
typedef int (*CompareFn)(const struct Student *a, const struct Student *b);

void add_student(struct Student **records, int *count);
void display_students(struct Student **records, int *count);
void sort_students(struct Student **records, int *count);
void calculate_average(struct Student **records, int *count);
void find_top_student(struct Student **records, int *count);
void search_student(struct Student **records, int *count);
void remove_student(struct Student **records, int *count);
void custom_analysis(struct Student **records, int *count);
void generate_summary_report(struct Student **records, int *count);

// strip leading and trailing spaces in place so blank input gets caught
static void trim_spaces(char *s) {
    char *start = s;
    char *end;
    size_t len;

    if (s == NULL || *s == '\0') {
        return;
    }
    while (*start != '\0' && isspace((unsigned char)*start)) {
        start++;
    }
    len = strlen(start);
    if (start != s) {
        memmove(s, start, len + 1);
    }
    if (len == 0) {
        return;
    }
    end = s + len - 1;
    while (end >= s && isspace((unsigned char)*end)) {
        *end = '\0';
        end--;
    }
}

static int read_text_line(char *buf, size_t size) {
    size_t len;
    int ch;

    if (fgets(buf, (int)size, stdin) == NULL) {
        return 0;
    }
    len = strlen(buf);
    if (len > 0 && buf[len - 1] == '\n') {
        buf[len - 1] = '\0';
    } else {
        // flush leftover chars if user typed past buffer size
        while ((ch = getchar()) != '\n' && ch != EOF) {
        }
    }
    trim_spaces(buf);
    return 1;
}

static int read_int_checked(const char *prompt, int *out) {
    char line[128];
    char *endptr = NULL;
    long val;

    printf("%s", prompt);
    if (!read_text_line(line, sizeof(line))) {
        return 0;
    }
    if (line[0] == '\0') {
        return -1;
    }

    errno = 0;
    val = strtol(line, &endptr, 10);
    if (errno == ERANGE || endptr == line || (endptr != NULL && *endptr != '\0') ||
        val < (long)INT_MIN || val > (long)INT_MAX) {
        return -1;
    }

    *out = (int)val;
    return 1;
}

static int read_float_checked(const char *prompt, float *out) {
    char line[128];
    char *endptr = NULL;
    float val;

    printf("%s", prompt);
    if (!read_text_line(line, sizeof(line))) {
        return 0;
    }
    if (line[0] == '\0') {
        return -1;
    }

    errno = 0;
    val = strtof(line, &endptr);
    if (errno == ERANGE || endptr == line || (endptr != NULL && *endptr != '\0') ||
        isnan(val) || isinf(val)) {
        return -1;
    }

    *out = val;
    return 1;
}

// pointer traversal to check if a student id is already taken
static const struct Student *find_id_ptr(const struct Student *arr, int count, int id) {
    const struct Student *p;
    const struct Student *end = arr + count;

    for (p = arr; p < end; p++) {
        if (p->id == id) {
            return p;
        }
    }
    return NULL;
}

// lowercase copy comparison using strcmp so case doesnt mess up sorting or search
static int cmp_str_nocase(const char *a, const char *b) {
    char la[NAME_MAX_LEN];
    char lb[NAME_MAX_LEN];
    size_t i;

    for (i = 0; i < NAME_MAX_LEN - 1 && a[i] != '\0'; i++) {
        la[i] = (char)tolower((unsigned char)a[i]);
    }
    la[i] = '\0';

    for (i = 0; i < NAME_MAX_LEN - 1 && b[i] != '\0'; i++) {
        lb[i] = (char)tolower((unsigned char)b[i]);
    }
    lb[i] = '\0';

    return strcmp(la, lb);
}

static float mean_grade_ptr(const struct Student *arr, int count) {
    const struct Student *p;
    const struct Student *end = arr + count;
    float total = 0.0f;

    if (count <= 0 || arr == NULL) {
        return 0.0f;
    }
    for (p = arr; p < end; p++) {
        total += p->grade;
    }
    return total / (float)count;
}

// Academic Risk Index: combines deficit below 50 pass mark and lag behind class average
static float calc_ari(float grade, float mean) {
    float deficit = (grade < PASS_MARK) ? (PASS_MARK - grade) : 0.0f;
    float lag     = (grade < mean)      ? (mean - grade)      : 0.0f;
    float score   = (1.2f * deficit) + (0.8f * lag);

    return (score > 100.0f) ? 100.0f : score;
}

static const char *ari_category(float ari) {
    if (ari <= 0.0f) return "Safe";
    if (ari < 15.0f) return "Watchlist";
    if (ari < 35.0f) return "Moderate Risk";
    return "Critical Risk";
}

static struct Student *load_initial_students(int *out_count) {
    static const struct Student initial[INITIAL_COUNT] = {
        {1001, "Amina Uwimana",       "Low-Level C Programming",  88.5f},
        {1002, "Chinedu Okafor",      "Embedded Systems",         74.0f},
        {1003, "Grace Mensah",        "Data Structures",          94.0f},
        {1004, "Tariq El-Amin",       "Discrete Mathematics",     43.5f},
        {1005, "Kemi Adeyemi",        "Low-Level C Programming",  67.0f},
        {1006, "Jean-Paul Habimana",  "Computer Architecture",    36.0f},
        {1007, "Zainab Bello",        "Embedded Systems",         81.5f},
        {1008, "Samuel Boateng",      "Data Structures",          52.0f},
        {1009, "Nadia Kamau",         "Discrete Mathematics",     91.0f},
        {1010, "David Ndlovu",        "Computer Architecture",    48.0f},
        {1011, "Fatima Diallo",       "Low-Level C Programming",  76.5f},
        {1012, "Brian Mutua",         "Embedded Systems",         61.0f}
    };

    struct Student *block = (struct Student *)malloc(INITIAL_COUNT * sizeof(struct Student));
    const struct Student *src;
    struct Student *dst;

    if (block == NULL) {
        fprintf(stderr, "Error: initial malloc failed.\n");
        *out_count = 0;
        return NULL;
    }

    dst = block;
    for (src = initial; src < initial + INITIAL_COUNT; src++, dst++) {
        *dst = *src;
    }

    *out_count = INITIAL_COUNT;
    return block;
}

void add_student(struct Student **records, int *count) {
    int id;
    char name[NAME_MAX_LEN];
    char course[COURSE_MAX_LEN];
    float grade;
    struct Student *tmp;
    struct Student *slot;

    printf("\nAdd New Student\n");
    if (read_int_checked("Student ID: ", &id) <= 0 || id <= 0) {
        printf("Invalid student ID. Must be a positive integer.\n");
        return;
    }
    if (find_id_ptr(*records, *count, id) != NULL) {
        printf("Duplicate ID %d rejected. Student already exists.\n", id);
        return;
    }

    printf("Full Name: ");
    if (!read_text_line(name, sizeof(name)) || strlen(name) == 0) {
        printf("Name cannot be empty.\n");
        return;
    }

    printf("Course Name: ");
    if (!read_text_line(course, sizeof(course)) || strlen(course) == 0) {
        printf("Course name cannot be empty.\n");
        return;
    }

    if (read_float_checked("Grade (0 - 100): ", &grade) <= 0 ||
        grade < 0.0f || grade > 100.0f) {
        printf("Invalid grade. Enter a number from 0 to 100.\n");
        return;
    }

    // use temp ptr first so we dont leak the old array if realloc fails
    tmp = (struct Student *)realloc(*records, (size_t)(*count + 1) * sizeof(struct Student));
    if (tmp == NULL) {
        printf("Memory allocation failed while expanding array. Existing data kept.\n");
        return;
    }

    *records = tmp;
    slot = *records + *count;
    slot->id = id;
    strncpy(slot->name, name, NAME_MAX_LEN - 1);
    slot->name[NAME_MAX_LEN - 1] = '\0';
    strncpy(slot->course, course, COURSE_MAX_LEN - 1);
    slot->course[COURSE_MAX_LEN - 1] = '\0';
    slot->grade = grade;

    (*count)++;
    printf("Added %s (ID %d). Active records: %d (%lu bytes allocated).\n",
           slot->name, slot->id, *count,
           (unsigned long)((size_t)(*count) * sizeof(struct Student)));
}

void display_students(struct Student **records, int *count) {
    const struct Student *p;
    const struct Student *end;

    if (*count <= 0 || *records == NULL) {
        printf("\nNo student records to display.\n");
        return;
    }

    end = *records + *count;
    printf("\n%-6s  %-22s  %-25s  %6s  %-8s\n",
           "ID", "Full Name", "Course", "Grade", "Status");
    printf("---------------------------------------------------------------------------\n");

    for (p = *records; p < end; p++) {
        printf("%-6d  %-22.22s  %-25.25s  %6.2f  %-8s\n",
               p->id, p->name, p->course, p->grade,
               (p->grade >= PASS_MARK) ? "Pass" : "Below 50");
    }
    printf("Total students: %d\n", *count);
}

static int cmp_id_asc(const struct Student *a, const struct Student *b) {
    return (a->id > b->id) - (a->id < b->id);
}

static int cmp_grade_desc(const struct Student *a, const struct Student *b) {
    if (b->grade > a->grade) return 1;
    if (b->grade < a->grade) return -1;
    return cmp_id_asc(a, b);
}

static int cmp_name_asc(const struct Student *a, const struct Student *b) {
    int r = cmp_str_nocase(a->name, b->name);
    if (r != 0) return r;
    r = strcmp(a->name, b->name);
    if (r != 0) return r;
    return cmp_id_asc(a, b);
}

void sort_students(struct Student **records, int *count) {
    static const CompareFn comparators[3] = {
        cmp_grade_desc,
        cmp_name_asc,
        cmp_id_asc
    };
    static const char *labels[3] = {
        "grade (highest first)",
        "name (A to Z)",
        "student ID (ascending)"
    };

    int mode;
    CompareFn cmp;
    struct Student *i;
    struct Student *j;
    struct Student *end;

    if (*count <= 1 || *records == NULL) {
        printf("\nNot enough records to sort.\n");
        return;
    }

    printf("\nSort Options:\n");
    printf("1. By grade (descending)\n");
    printf("2. By name (alphabetical)\n");
    printf("3. By student ID (ascending)\n");

    if (read_int_checked("Sort by (1-3): ", &mode) <= 0 || mode < 1 || mode > 3) {
        printf("Invalid sort option.\n");
        return;
    }

    cmp = comparators[mode - 1];
    end = *records + *count;

    for (i = *records; i < end - 1; i++) {
        struct Student *best = i;
        for (j = i + 1; j < end; j++) {
            if (cmp(j, best) < 0) {
                best = j;
            }
        }
        if (best != i) {
            struct Student swap = *i;
            *i = *best;
            *best = swap;
        }
    }

    printf("Sorted %d records by %s.\n", *count, labels[mode - 1]);
    display_students(records, count);
}

void calculate_average(struct Student **records, int *count) {
    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }
    printf("\nClass average across %d students: %.2f\n",
           *count, mean_grade_ptr(*records, *count));
}

void find_top_student(struct Student **records, int *count) {
    const struct Student *p;
    const struct Student *end;
    const struct Student *top;

    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }

    top = *records;
    end = *records + *count;
    for (p = *records + 1; p < end; p++) {
        if (p->grade > top->grade) {
            top = p;
        }
    }

    printf("\nTop-Performing Student:\n");
    for (p = *records; p < end; p++) {
        if (fabsf(p->grade - top->grade) < 0.001f) {
            printf("ID: %d | Name: %s | Course: %s | Grade: %.2f\n",
                   p->id, p->name, p->course, p->grade);
        }
    }
}

void search_student(struct Student **records, int *count) {
    int mode;

    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }

    printf("\nSearch Mode:\n");
    printf("1. Search by ID\n");
    printf("2. Search by Name\n");

    if (read_int_checked("Option (1-2): ", &mode) <= 0 || (mode != 1 && mode != 2)) {
        printf("Invalid search mode.\n");
        return;
    }

    if (mode == 1) {
        int id;
        const struct Student *hit;

        if (read_int_checked("Enter Student ID: ", &id) <= 0 || id <= 0) {
            printf("Invalid ID.\n");
            return;
        }
        hit = find_id_ptr(*records, *count, id);
        if (hit != NULL) {
            printf("Found -> ID: %d | Name: %s | Course: %s | Grade: %.2f\n",
                   hit->id, hit->name, hit->course, hit->grade);
        } else {
            printf("No student found with ID %d.\n", id);
        }
    } else {
        char query[NAME_MAX_LEN];
        const struct Student *p;
        const struct Student *end = *records + *count;
        int found = 0;

        printf("Enter Full Name: ");
        if (!read_text_line(query, sizeof(query)) || strlen(query) == 0) {
            printf("Search name cannot be empty.\n");
            return;
        }

        for (p = *records; p < end; p++) {
            if (strcmp(p->name, query) == 0 || cmp_str_nocase(p->name, query) == 0) {
                printf("Found -> ID: %d | Name: %s | Course: %s | Grade: %.2f\n",
                       p->id, p->name, p->course, p->grade);
                found++;
            }
        }
        if (found == 0) {
            printf("No student matched '%s'.\n", query);
        }
    }
}

void remove_student(struct Student **records, int *count) {
    int id;
    struct Student *p;
    struct Student *end;
    struct Student *target = NULL;
    char old_name[NAME_MAX_LEN];

    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }

    if (read_int_checked("\nEnter Student ID to remove: ", &id) <= 0 || id <= 0) {
        printf("Invalid ID.\n");
        return;
    }

    end = *records + *count;
    for (p = *records; p < end; p++) {
        if (p->id == id) {
            target = p;
            break;
        }
    }
    if (target == NULL) {
        printf("Student ID %d not found.\n", id);
        return;
    }

    strncpy(old_name, target->name, NAME_MAX_LEN - 1);
    old_name[NAME_MAX_LEN - 1] = '\0';

    // shift remaining records one slot left via pointers
    for (p = target; p < end - 1; p++) {
        *p = *(p + 1);
    }
    (*count)--;

    if (*count == 0) {
        free(*records);
        *records = NULL;
        printf("Removed %s (ID %d). No records left; memory freed.\n", old_name, id);
    } else {
        struct Student *shrunk = (struct Student *)realloc(
            *records, (size_t)(*count) * sizeof(struct Student)
        );
        if (shrunk != NULL) {
            *records = shrunk;
        }
        printf("Removed %s (ID %d). Active records: %d (%lu bytes allocated).\n",
               old_name, id, *count,
               (unsigned long)((size_t)(*count) * sizeof(struct Student)));
    }
}

void custom_analysis(struct Student **records, int *count) {
    float mean;
    float var_sum = 0.0f;
    float std_dev;
    float ari_total = 0.0f;
    int safe = 0, watch = 0, mod = 0, crit = 0;
    const struct Student *p;
    const struct Student *end;

    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }

    mean = mean_grade_ptr(*records, *count);
    end = *records + *count;

    printf("\nAcademic Risk Index (ARI) Analysis\n");
    printf("Cohort Mean: %.2f | Pass Mark: %.1f\n", mean, PASS_MARK);
    printf("Formula: ARI = min(100, 1.2 * max(0, 50 - Grade) + 0.8 * max(0, Mean - Grade))\n\n");
    printf("%-6s  %-22s  %6s  %8s  %-15s\n", "ID", "Full Name", "Grade", "ARI", "Risk Level");
    printf("-------------------------------------------------------------------\n");

    for (p = *records; p < end; p++) {
        float diff = p->grade - mean;
        float ari = calc_ari(p->grade, mean);

        var_sum += diff * diff;
        ari_total += ari;

        if (ari <= 0.0f) safe++;
        else if (ari < 15.0f) watch++;
        else if (ari < 35.0f) mod++;
        else crit++;

        printf("%-6d  %-22.22s  %6.2f  %8.2f  %-15s\n",
               p->id, p->name, p->grade, ari, ari_category(ari));
    }

    std_dev = sqrtf(var_sum / (float)(*count));
    printf("-------------------------------------------------------------------\n");
    printf("Standard Deviation: %.2f | Mean ARI: %.2f\n", std_dev, ari_total / (float)(*count));
    printf("Counts -> Safe: %d, Watchlist: %d, Moderate Risk: %d, Critical Risk: %d\n",
           safe, watch, mod, crit);
}

void generate_summary_report(struct Student **records, int *count) {
    const struct Student *p;
    const struct Student *end;
    const struct Student *high;
    const struct Student *low;
    const struct Student *worst_risk;
    float mean;
    float ari_sum = 0.0f;
    float max_ari = -1.0f;
    int passed = 0, failed = 0, flagged = 0;

    if (*count <= 0 || *records == NULL) {
        printf("\nDataset is empty.\n");
        return;
    }

    mean = mean_grade_ptr(*records, *count);
    high = *records;
    low = *records;
    worst_risk = *records;
    end = *records + *count;

    for (p = *records; p < end; p++) {
        float ari = calc_ari(p->grade, mean);
        ari_sum += ari;

        if (p->grade > high->grade) high = p;
        if (p->grade < low->grade) low = p;
        if (ari > max_ari) {
            max_ari = ari;
            worst_risk = p;
        }

        if (p->grade >= PASS_MARK) passed++;
        else failed++;

        if (ari >= 15.0f) flagged++;
    }

    printf("\nSummary Report\n");
    printf("------------------------------\n");
    printf("Student ID              : %s\n", STUDENT_ID);
    printf("Total Student Records   : %d\n", *count);
    printf("Average Grade           : %.2f\n", mean);
    printf("Highest Grade           : %.2f (%s, ID %d)\n", high->grade, high->name, high->id);
    printf("Lowest Grade            : %.2f (%s, ID %d)\n", low->grade, low->name, low->id);
    printf("Meeting Pass Mark (>=50): %d\n", passed);
    printf("Below Pass Mark (<50)   : %d\n", failed);
    printf("Mean Risk Score (ARI)   : %.2f\n", ari_sum / (float)(*count));
    printf("Students Needing Support: %d (ARI >= 15.0)\n", flagged);
    printf("Highest-Risk Student    : %s (ID %d, Grade %.2f, ARI %.2f)\n",
           worst_risk->name, worst_risk->id, worst_risk->grade, max_ari);
}

int main(void) {
    // jump table mapping menu options 1..9 directly to handler functions
    MenuOp menu_ops[9] = {
        add_student,
        display_students,
        sort_students,
        calculate_average,
        find_top_student,
        search_student,
        remove_student,
        custom_analysis,
        generate_summary_report
    };

    int count = 0;
    struct Student *records = NULL;
    int choice;
    int status;

    printf("Student ID: %s\n", STUDENT_ID);
    printf("Project: Dynamic Academic Performance and Risk Analysis Engine\n");
    printf("Custom Analysis: Academic Risk Index\n\n");

    records = load_initial_students(&count);
    if (records == NULL) {
        return EXIT_FAILURE;
    }
    printf("Loaded %d initial student records (%lu bytes on heap).\n",
           count, (unsigned long)((size_t)count * sizeof(struct Student)));

    while (1) {
        printf("\nMenu\n");
        printf("1. Add a new student record\n");
        printf("2. Display all student records\n");
        printf("3. Sort students (grade, name, or ID)\n");
        printf("4. Calculate average grade\n");
        printf("5. Identify top-performing student\n");
        printf("6. Search for a student (ID or name)\n");
        printf("7. Remove a student record\n");
        printf("8. Run custom academic analysis\n");
        printf("9. Display summary report\n");
        printf("10. Exit\n");

        status = read_int_checked("Choice (1-10): ", &choice);
        if (status == 0) {
            break;
        }
        if (status < 0 || choice < 1 || choice > 10) {
            printf("Invalid choice. Enter a number between 1 and 10.\n");
            continue;
        }
        if (choice == 10) {
            break;
        }

        menu_ops[choice - 1](&records, &count);
    }

    free(records);
    records = NULL;
    printf("\nFreed student records and exiting.\n");
    return EXIT_SUCCESS;
}
```

### 2. Sample Output (Adding, Removing, Sorting, Searching & Risk Analysis)

```text
Student ID: 1376251039
Project: Dynamic Academic Performance and Risk Analysis Engine
Custom Analysis: Academic Risk Index

Loaded 12 initial student records (1632 bytes on heap).

Menu
1. Add a new student record
2. Display all student records
3. Sort students (grade, name, or ID)
4. Calculate average grade
5. Identify top-performing student
6. Search for a student (ID or name)
7. Remove a student record
8. Run custom academic analysis
9. Display summary report
10. Exit
Choice (1-10): 2

ID      Full Name               Course                      Grade  Status  
---------------------------------------------------------------------------
1001    Amina Uwimana           Low-Level C Programming     88.50  Pass    
1002    Chinedu Okafor          Embedded Systems            74.00  Pass    
1003    Grace Mensah            Data Structures             94.00  Pass    
1004    Tariq El-Amin           Discrete Mathematics        43.50  Below 50
1005    Kemi Adeyemi            Low-Level C Programming     67.00  Pass    
1006    Jean-Paul Habimana      Computer Architecture       36.00  Below 50
1007    Zainab Bello            Embedded Systems            81.50  Pass    
1008    Samuel Boateng          Data Structures             52.00  Pass    
1009    Nadia Kamau             Discrete Mathematics        91.00  Pass    
1010    David Ndlovu            Computer Architecture       48.00  Below 50
1011    Fatima Diallo           Low-Level C Programming     76.50  Pass    
1012    Brian Mutua             Embedded Systems            61.00  Pass    
Total students: 12

Menu
...
Choice (1-10): 1

Add New Student
Student ID: 1001
Duplicate ID 1001 rejected. Student already exists.

Menu
...
Choice (1-10): 1

Add New Student
Student ID: 1013
Full Name: Kwame Mensah-Bonsu
Course Name: Operating Systems
Grade (0 - 100): 112
Invalid grade. Enter a number from 0 to 100.

Menu
...
Choice (1-10): 1

Add New Student
Student ID: 1013
Full Name: Kwame Mensah-Bonsu
Course Name: Operating Systems
Grade (0 - 100): 84.5
Added Kwame Mensah-Bonsu (ID 1013). Active records: 13 (1768 bytes allocated).

Menu
...
Choice (1-10): 3

Sort Options:
1. By grade (descending)
2. By name (alphabetical)
3. By student ID (ascending)
Sort by (1-3): 1
Sorted 13 records by grade (highest first).

ID      Full Name               Course                      Grade  Status  
---------------------------------------------------------------------------
1003    Grace Mensah            Data Structures             94.00  Pass    
1009    Nadia Kamau             Discrete Mathematics        91.00  Pass    
1001    Amina Uwimana           Low-Level C Programming     88.50  Pass    
1013    Kwame Mensah-Bonsu      Operating Systems           84.50  Pass    
1007    Zainab Bello            Embedded Systems            81.50  Pass    
1011    Fatima Diallo           Low-Level C Programming     76.50  Pass    
1002    Chinedu Okafor          Embedded Systems            74.00  Pass    
1005    Kemi Adeyemi            Low-Level C Programming     67.00  Pass    
1012    Brian Mutua             Embedded Systems            61.00  Pass    
1008    Samuel Boateng          Data Structures             52.00  Pass    
1010    David Ndlovu            Computer Architecture       48.00  Below 50
1004    Tariq El-Amin           Discrete Mathematics        43.50  Below 50
1006    Jean-Paul Habimana      Computer Architecture       36.00  Below 50
Total students: 13

Menu
...
Choice (1-10): 3

Sort Options:
1. By grade (descending)
2. By name (alphabetical)
3. By student ID (ascending)
Sort by (1-3): 2
Sorted 13 records by name (A to Z).

ID      Full Name               Course                      Grade  Status  
---------------------------------------------------------------------------
1001    Amina Uwimana           Low-Level C Programming     88.50  Pass    
1012    Brian Mutua             Embedded Systems            61.00  Pass    
1002    Chinedu Okafor          Embedded Systems            74.00  Pass    
1010    David Ndlovu            Computer Architecture       48.00  Below 50
1011    Fatima Diallo           Low-Level C Programming     76.50  Pass    
1003    Grace Mensah            Data Structures             94.00  Pass    
1006    Jean-Paul Habimana      Computer Architecture       36.00  Below 50
1005    Kemi Adeyemi            Low-Level C Programming     67.00  Pass    
1013    Kwame Mensah-Bonsu      Operating Systems           84.50  Pass    
1009    Nadia Kamau             Discrete Mathematics        91.00  Pass    
1008    Samuel Boateng          Data Structures             52.00  Pass    
1004    Tariq El-Amin           Discrete Mathematics        43.50  Below 50
1007    Zainab Bello            Embedded Systems            81.50  Pass    
Total students: 13

Menu
...
Choice (1-10): 4

Class average across 13 students: 69.04

Menu
...
Choice (1-10): 5

Top-Performing Student:
ID: 1003 | Name: Grace Mensah | Course: Data Structures | Grade: 94.00

Menu
...
Choice (1-10): 6

Search Mode:
1. Search by ID
2. Search by Name
Option (1-2): 1
Enter Student ID: 1008
Found -> ID: 1008 | Name: Samuel Boateng | Course: Data Structures | Grade: 52.00

Menu
...
Choice (1-10): 6

Search Mode:
1. Search by ID
2. Search by Name
Option (1-2): 2
Enter Full Name: amina uwimana
Found -> ID: 1001 | Name: Amina Uwimana | Course: Low-Level C Programming | Grade: 88.50

Menu
...
Choice (1-10): 7

Enter Student ID to remove: 1004
Removed Tariq El-Amin (ID 1004). Active records: 12 (1632 bytes allocated).

Menu
...
Choice (1-10): 8

Academic Risk Index (ARI) Analysis
Cohort Mean: 71.17 | Pass Mark: 50.0
Formula: ARI = min(100, 1.2 * max(0, 50 - Grade) + 0.8 * max(0, Mean - Grade))

ID      Full Name                Grade       ARI  Risk Level     
-------------------------------------------------------------------
1001    Amina Uwimana            88.50      0.00  Safe           
1012    Brian Mutua              61.00      8.13  Watchlist      
1002    Chinedu Okafor           74.00      0.00  Safe           
1010    David Ndlovu             48.00     20.93  Moderate Risk  
1011    Fatima Diallo            76.50      0.00  Safe           
1003    Grace Mensah             94.00      0.00  Safe           
1006    Jean-Paul Habimana       36.00     44.93  Critical Risk  
1005    Kemi Adeyemi             67.00      3.33  Watchlist      
1013    Kwame Mensah-Bonsu       84.50      0.00  Safe           
1009    Nadia Kamau              91.00      0.00  Safe           
1008    Samuel Boateng           52.00     15.33  Moderate Risk  
1007    Zainab Bello             81.50      0.00  Safe           
-------------------------------------------------------------------
Standard Deviation: 17.79 | Mean ARI: 7.72
Counts -> Safe: 7, Watchlist: 2, Moderate Risk: 2, Critical Risk: 1

Menu
...
Choice (1-10): 9

Summary Report
------------------------------
Student ID              : 1376251039
Total Student Records   : 12
Average Grade           : 71.17
Highest Grade           : 94.00 (Grace Mensah, ID 1003)
Lowest Grade            : 36.00 (Jean-Paul Habimana, ID 1006)
Meeting Pass Mark (>=50): 10
Below Pass Mark (<50)   : 2
Mean Risk Score (ARI)   : 7.72
Students Needing Support: 3 (ARI >= 15.0)
Highest-Risk Student    : Jean-Paul Habimana (ID 1006, Grade 36.00, ARI 44.93)

Menu
...
Choice (1-10): 10

Freed student records and exiting.
```

### 3. Custom Analysis & Technical Explanation

- **Dynamic Heap Allocation vs. Fixed Arrays:** Declaring a fixed array like `struct Student records[500]` works like booking a 500-seat lecture hall before registration opens: if 12 students enroll, almost the whole block sits empty, and if student 501 shows up, the program runs out of space. Instead, `load_initial_students()` allocates exact space on the heap for the 12 starting students using `malloc()` (`12 * sizeof(struct Student) = 1632` bytes). Adding a student in `add_student()` expands the block with `realloc()` to `1768` bytes (13 records). I assign the result of `realloc()` to a temporary pointer (`tmp`) first before updating `*records`; if heap expansion ever fails and returns `NULL`, the original student pointer stays intact so existing records are not leaked. Removing a student in `remove_student()` shifts the remaining records one slot left, shrinks the allocation back to `1632` bytes via `realloc()`, and `free()` releases the block on exit.
- **Function Pointers, Pointer Traversal & String Handling:** Menu options 1 through 9 are dispatched through an array of function pointers (`MenuOp menu_ops[9]`) rather than a `switch` block, and `sort_students()` selects a comparator callback (`cmp_grade_desc`, `cmp_name_asc`, or `cmp_id_asc`) from `CompareFn comparators[3]`. Functions such as `display_students()`, `mean_grade_ptr()`, `find_top_student()`, and `find_id_ptr()` walk the student table via pointer arithmetic (`for (p = arr; p < arr + count; p++)`). For name sorting and searching, `cmp_str_nocase()` converts string copies to lowercase and compares them with `strcmp()`, which avoids ASCII case bugs while keeping `fgets()` buffer sizes bounded. Input checks reject duplicate IDs, integer overflow (`errno == ERANGE`), blank spaces, and invalid or `NaN` grades.
- **Custom Analysis Formula (Academic Risk Index):** A simple 50.0 pass cutoff misses students scraping by on 51 or 52 while the rest of their class averages above 70. Those borderline students often struggle in the next module if nobody catches the gap early. In `custom_analysis()`, I implemented an **Academic Risk Index (ARI)** that combines a student's deficit below the 50.0 pass mark with how far they trail the class mean:

```text
Pass Deficit : D = max(0.0, 50.0 - Grade)
Cohort Lag   : L = max(0.0, Mean - Grade)
Risk Score   : ARI = min(100.0, (1.2 * D) + (0.8 * L))
```

- **Weighting & Result Interpretation:** Failing below 50.0 gets a heavier weight (`1.2`) because failing a course has direct academic consequences, while trailing the cohort average gets `0.8` as an early warning signal. Scores fall into four bands: **Safe** (`0.00`), **Watchlist** (`0.01 - 14.99`), **Moderate Risk** (`15.00 - 34.99`), and **Critical Risk** (`35.00+`). After adding `Kwame Mensah-Bonsu` (`84.50`) and removing `Tariq El-Amin` (`43.50`), the 12-student cohort mean is `71.17`. Under a plain 50-point pass rule, `Samuel Boateng` (`52.00`) passes without warning. Because he trails the `71.17` mean by `19.17` points, ARI gives him `0.8 * 19.17 = 15.33` (**Moderate Risk**), flagging him for early tutoring. `Jean-Paul Habimana` (`36.00`) has a `14.00`-point pass deficit plus a `35.17`-point lag behind the mean, producing `1.2(14.00) + 0.8(35.17) = 44.93` (**Critical Risk**).

---

## Project 2: Dynamic Text Mining and Linguistic Pattern Analyzer

### 1. C Source Code (`Project2_Text_Mining/main.c`)

```c
#define __USE_MINGW_ANSI_STDIO 1
#define _CRT_SECURE_NO_WARNINGS

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>
#include <limits.h>

#define STUDENT_ID       "1376251039"
#define MAX_WORD_CHARS   39
#define WORD_BUF_SIZE    40
#define INIT_TEXT_BYTES  64
#define INIT_STAT_SLOTS  8

struct wordStat {
    char name[WORD_BUF_SIZE];
    int count;
};

struct TextState {
    char *text_buf;
    size_t text_len;
    size_t text_cap;

    struct wordStat *stats;
    int distinct_words;
    int stats_cap;
    int total_words;
    int truncated_count;

    char source_label[160];
};

typedef void (*TextAction)(struct TextState *st);

void count_words(struct TextState *st);
void longest_word(struct TextState *st);
void most_frequent(struct TextState *st);
void display_word_statistics(struct TextState *st);
void sort_word_statistics(struct TextState *st);
void search_word(struct TextState *st);
void generate_text_summary(struct TextState *st);
void custom_linguistic_analysis(struct TextState *st);
void inspect_memory_addresses(struct TextState *st);
void enter_custom_paragraph(struct TextState *st);

// 219-word passage from Charles Darwin, On the Origin of Species (1859), Chapter XIV
static const char *DEFAULT_SOURCE =
    "On the Origin of Species (Chapter XIV, pp. 489-490) by Charles Darwin (John Murray, 1859)";

static const char *DEFAULT_PASSAGE =
    "It is interesting to contemplate an entangled bank, clothed with many plants "
    "of many kinds, with birds singing on the bushes, with various insects flitting "
    "about, and with worms crawling through the damp earth, and to reflect that these "
    "elaborately constructed forms, so different from each other, and dependent on "
    "each other in so complex a manner, have all been produced by laws acting around "
    "us. These laws, taken in the largest sense, being Growth with Reproduction; "
    "Inheritance which is almost implied by reproduction; Variability from the "
    "indirect and direct action of the external conditions of life, and from use and "
    "disuse; a Ratio of Increase so high as to lead to a Struggle for Life, and as a "
    "consequence to Natural Selection, entailing Divergence of Character and the "
    "Extinction of less-improved forms. Thus, from the war of nature, from famine and "
    "death, the most exalted object which we are capable of conceiving, namely, the "
    "production of the higher animals, directly follows. There is grandeur in this "
    "view of life, with its several powers, having been originally breathed into a "
    "few forms or into one; and that, whilst this planet has gone cycling on "
    "according to the fixed law of gravity, from so simple a beginning endless forms "
    "most beautiful and most wonderful have been, and are being, evolved.";

static void trim_spaces(char *s) {
    char *start = s;
    char *end;
    size_t len;

    if (s == NULL || *s == '\0') return;
    while (*start != '\0' && isspace((unsigned char)*start)) {
        start++;
    }
    len = strlen(start);
    if (start != s) {
        memmove(s, start, len + 1);
    }
    if (len == 0) return;
    end = s + len - 1;
    while (end >= s && isspace((unsigned char)*end)) {
        *end = '\0';
        end--;
    }
}

static int read_line_clean(char *buf, size_t size) {
    size_t len;
    int ch;

    if (fgets(buf, (int)size, stdin) == NULL) {
        return 0;
    }
    len = strlen(buf);
    if (len > 0 && buf[len - 1] == '\n') {
        buf[len - 1] = '\0';
    } else {
        while ((ch = getchar()) != '\n' && ch != EOF) {
        }
    }
    trim_spaces(buf);
    return 1;
}

static int read_choice_int(const char *prompt, int *out) {
    char line[128];
    char *endptr = NULL;
    long val;

    printf("%s", prompt);
    if (!read_line_clean(line, sizeof(line))) {
        return 0;
    }
    if (line[0] == '\0') {
        return -1;
    }

    errno = 0;
    val = strtol(line, &endptr, 10);
    if (errno == ERANGE || endptr == line || (endptr != NULL && *endptr != '\0') ||
        val < (long)INT_MIN || val > (long)INT_MAX) {
        return -1;
    }

    *out = (int)val;
    return 1;
}

// start at 64 bytes and double via realloc so we never hardcode a max text size
static char *copy_into_growing_buffer(const char *src, size_t *out_len, size_t *out_cap) {
    size_t cap = INIT_TEXT_BYTES;
    size_t len = 0;
    char *buf = (char *)malloc(cap);
    const char *p = src;

    if (buf == NULL) return NULL;

    while (*p != '\0') {
        if (len + 1 >= cap) {
            size_t next_cap = cap * 2;
            char *tmp = (char *)realloc(buf, next_cap);
            if (tmp == NULL) {
                free(buf);
                return NULL;
            }
            buf = tmp;
            cap = next_cap;
        }
        *(buf + len) = *p;
        len++;
        p++;
    }

    *(buf + len) = '\0';
    *out_len = len;
    *out_cap = cap;
    return buf;
}

// reads arbitrary-length text from stdin until user hits Enter on an empty line
static char *read_growing_stdin_text(size_t *out_len, size_t *out_cap) {
    size_t cap = INIT_TEXT_BYTES;
    size_t len = 0;
    int ch;
    int prev_nl = 0;
    char *buf = (char *)malloc(cap);

    if (buf == NULL) return NULL;

    while ((ch = fgetc(stdin)) != EOF) {
        if (ch == '\r') continue;
        if (ch == '\n') {
            if (len == 0) continue;
            if (prev_nl) break;
            prev_nl = 1;
        } else {
            prev_nl = 0;
        }

        if (len + 1 >= cap) {
            size_t next_cap = cap * 2;
            char *tmp = (char *)realloc(buf, next_cap);
            if (tmp == NULL) {
                free(buf);
                return NULL;
            }
            buf = tmp;
            cap = next_cap;
        }
        *(buf + len) = (char)ch;
        len++;
    }

    while (len > 0 && isspace((unsigned char)*(buf + len - 1))) {
        len--;
    }
    *(buf + len) = '\0';
    *out_len = len;
    *out_cap = cap;
    return buf;
}

// keep '-' or '\'' only when letters/digits appear on both sides (like "don't" or "less-improved")
static int is_mid_word_connector(const char *p, const char *base) {
    if (*p != '\'' && *p != '-') return 0;
    if (p <= base) return 0;
    return isalnum((unsigned char)*(p - 1)) && isalnum((unsigned char)*(p + 1));
}

// shared pointer tokenizer used for both text parsing and search_word normalization
static int next_word_ptr(const char **cursor, const char *base, char *token, int *truncated) {
    const char *p = *cursor;
    char *out = token;
    size_t n = 0;
    int cut = 0;

    while (*p != '\0' && !isalnum((unsigned char)*p)) {
        p++;
    }
    if (*p == '\0') {
        *cursor = p;
        *token = '\0';
        if (truncated != NULL) *truncated = 0;
        return 0;
    }

    while (*p != '\0' && (isalnum((unsigned char)*p) || is_mid_word_connector(p, base))) {
        if (n < MAX_WORD_CHARS) {
            *out = (char)tolower((unsigned char)*p);
            out++;
            n++;
        } else {
            cut = 1;
        }
        p++;
    }

    // if a 39-char cut landed right after a hyphen/apostrophe, trim the dangling symbol
    while (out > token && !isalnum((unsigned char)*(out - 1))) {
        out--;
    }
    *out = '\0';

    *cursor = p;
    if (truncated != NULL) *truncated = cut;
    return (strlen(token) > 0) ? 1 : 0;
}

static int store_word(struct TextState *st, const char *word) {
    struct wordStat *p;
    struct wordStat *end = st->stats + st->distinct_words;

    for (p = st->stats; p < end; p++) {
        if (strcmp(p->name, word) == 0) {
            p->count++;
            st->total_words++;
            return 1;
        }
    }

    if (st->distinct_words >= st->stats_cap) {
        int next_cap = (st->stats_cap == 0) ? INIT_STAT_SLOTS : (st->stats_cap * 2);
        struct wordStat *tmp = (struct wordStat *)realloc(
            st->stats, (size_t)next_cap * sizeof(struct wordStat)
        );
        if (tmp == NULL) {
            fprintf(stderr, "Error: realloc failed while growing wordStat array.\n");
            return 0;
        }
        st->stats = tmp;
        st->stats_cap = next_cap;
    }

    p = st->stats + st->distinct_words;
    strcpy(p->name, word);
    p->count = 1;
    st->distinct_words++;
    st->total_words++;
    return 1;
}

static int tokenize_buffer(struct TextState *st) {
    const char *base;
    const char *p;
    char word[WORD_BUF_SIZE];
    int was_cut = 0;

    free(st->stats);
    st->stats = (struct wordStat *)calloc(INIT_STAT_SLOTS, sizeof(struct wordStat));
    if (st->stats == NULL) {
        fprintf(stderr, "Error: calloc failed for wordStat table.\n");
        st->stats_cap = 0;
        return 0;
    }

    st->stats_cap = INIT_STAT_SLOTS;
    st->distinct_words = 0;
    st->total_words = 0;
    st->truncated_count = 0;

    if (st->text_buf == NULL || *(st->text_buf) == '\0') {
        return 1;
    }

    base = st->text_buf;
    p = base;
    while (next_word_ptr(&p, base, word, &was_cut)) {
        if (was_cut) {
            st->truncated_count++;
            printf("Note: word longer than 39 chars truncated to '%s'\n", word);
        }
        if (!store_word(st, word)) {
            return 0;
        }
    }
    return 1;
}

void count_words(struct TextState *st) {
    printf("\nWord Count\n");
    printf("Total words   : %d\n", st->total_words);
    printf("Distinct words: %d\n", st->distinct_words);
    printf("Buffer size   : %lu chars stored in %lu-byte heap block\n",
           (unsigned long)st->text_len, (unsigned long)st->text_cap);
}

void longest_word(struct TextState *st) {
    const struct wordStat *p;
    const struct wordStat *end;
    const struct wordStat *longest;
    size_t best_len;

    if (st->distinct_words <= 0 || st->stats == NULL) {
        printf("\nNo words analyzed.\n");
        return;
    }

    longest = st->stats;
    best_len = strlen(longest->name);
    end = st->stats + st->distinct_words;

    for (p = st->stats + 1; p < end; p++) {
        size_t len = strlen(p->name);
        if (len > best_len) {
            best_len = len;
            longest = p;
        }
    }

    printf("\nLongest word: '%s' (length: %lu, count: %d)\n",
           longest->name, (unsigned long)best_len, longest->count);
    for (p = st->stats; p < end; p++) {
        if (p != longest && strlen(p->name) == best_len) {
            printf("Tied longest: '%s' (length: %lu, count: %d)\n",
                   p->name, (unsigned long)best_len, p->count);
        }
    }
}

void most_frequent(struct TextState *st) {
    const struct wordStat *p;
    const struct wordStat *end;
    const struct wordStat *top;

    if (st->distinct_words <= 0 || st->stats == NULL) {
        printf("\nNo words analyzed.\n");
        return;
    }

    top = st->stats;
    end = st->stats + st->distinct_words;
    for (p = st->stats + 1; p < end; p++) {
        if (p->count > top->count) {
            top = p;
        }
    }

    printf("\nMost frequent word(s):\n");
    for (p = st->stats; p < end; p++) {
        if (p->count == top->count) {
            printf("'%s' -> %d occurrences (%.2f%% of text)\n",
                   p->name, p->count,
                   (100.0 * (double)p->count) / (double)st->total_words);
        }
    }
}

void display_word_statistics(struct TextState *st) {
    const struct wordStat *p;
    const struct wordStat *end;
    int idx = 0;

    if (st->distinct_words <= 0 || st->stats == NULL) {
        printf("\nWord table is empty.\n");
        return;
    }

    end = st->stats + st->distinct_words;
    printf("\n%-5s  %-40s  %6s  %6s\n", "Idx", "Word", "Length", "Count");
    printf("---------------------------------------------------------------\n");
    for (p = st->stats; p < end; p++, idx++) {
        printf("%-5d  %-40s  %6lu  %6d\n",
               idx, p->name, (unsigned long)strlen(p->name), p->count);
    }
    printf("Distinct: %d | Total words: %d | Allocated slots: %d\n",
           st->distinct_words, st->total_words, st->stats_cap);
}

void sort_word_statistics(struct TextState *st) {
    int mode;
    struct wordStat *i;
    struct wordStat *j;
    struct wordStat *end;

    if (st->distinct_words <= 1 || st->stats == NULL) {
        printf("\nNot enough words to sort.\n");
        return;
    }

    printf("\nSort Word Statistics:\n");
    printf("1. Alphabetically (A to Z)\n");
    printf("2. By frequency (highest first)\n");

    if (read_choice_int("Sort order (1-2): ", &mode) <= 0 || (mode != 1 && mode != 2)) {
        printf("Invalid option.\n");
        return;
    }

    end = st->stats + st->distinct_words;
    for (i = st->stats; i < end - 1; i++) {
        struct wordStat *best = i;
        for (j = i + 1; j < end; j++) {
            int take = 0;
            if (mode == 1) {
                take = (strcmp(j->name, best->name) < 0);
            } else {
                if (j->count > best->count) take = 1;
                else if (j->count == best->count && strcmp(j->name, best->name) < 0) take = 1;
            }
            if (take) best = j;
        }
        if (best != i) {
            struct wordStat swap = *i;
            *i = *best;
            *best = swap;
        }
    }

    printf("Sorted %d words %s.\n",
           st->distinct_words, (mode == 1) ? "alphabetically" : "by frequency");
}

void search_word(struct TextState *st) {
    char raw[128];
    char query[WORD_BUF_SIZE];
    const char *cursor;
    const struct wordStat *p;
    const struct wordStat *end;

    if (st->distinct_words <= 0 || st->stats == NULL) {
        printf("\nNo words available to search.\n");
        return;
    }

    printf("\nWord to search: ");
    if (!read_line_clean(raw, sizeof(raw)) || strlen(raw) == 0) {
        printf("Empty search term.\n");
        return;
    }

    cursor = raw;
    if (!next_word_ptr(&cursor, raw, query, NULL)) {
        printf("Query contained no valid letters or digits.\n");
        return;
    }

    end = st->stats + st->distinct_words;
    for (p = st->stats; p < end; p++) {
        if (strcmp(p->name, query) == 0) {
            printf("Found '%s' -> %d occurrence(s) at entry %p\n",
                   p->name, p->count, (void *)p);
            return;
        }
    }
    printf("'%s' does not appear in the text (0 occurrences).\n", query);
}

static void calc_diversity(const struct TextState *st,
                           double *ttr,
                           int *hapax,
                           double *avg_len,
                           double *lds) {
    const struct wordStat *p;
    const struct wordStat *end = st->stats + st->distinct_words;
    size_t chars = 0;
    int single = 0;
    double hr;

    if (st->total_words <= 0 || st->distinct_words <= 0 || st->stats == NULL) {
        *ttr = 0.0;
        *hapax = 0;
        *avg_len = 0.0;
        *lds = 0.0;
        return;
    }

    for (p = st->stats; p < end; p++) {
        chars += strlen(p->name) * (size_t)p->count;
        if (p->count == 1) single++;
    }

    *ttr = (double)st->distinct_words / (double)st->total_words;
    *hapax = single;
    *avg_len = (double)chars / (double)st->total_words;
    hr = (double)single / (double)st->distinct_words;
    *lds = 100.0 * ((0.65 * (*ttr)) + (0.35 * hr));
}

static const char *diversity_label(double ttr) {
    if (ttr >= 0.70) return "High lexical diversity";
    if (ttr >= 0.50) return "Moderate-high diversity";
    if (ttr >= 0.35) return "Moderate diversity";
    return "Low diversity (high repetition)";
}

void custom_linguistic_analysis(struct TextState *st) {
    double ttr, avg_len, lds;
    int hapax;

    if (st->total_words <= 0 || st->stats == NULL) {
        printf("\nNo text loaded.\n");
        return;
    }

    calc_diversity(st, &ttr, &hapax, &avg_len, &lds);
    printf("\nLexical Diversity Analysis\n");
    printf("--------------------------\n");
    printf("Formula: LDS = 100 * (0.65 * (V / N) + 0.35 * (H1 / V))\n");
    printf("Total words (N)         : %d\n", st->total_words);
    printf("Distinct words (V)      : %d\n", st->distinct_words);
    printf("Single-use words (H1)   : %d (%.2f%% of vocabulary)\n",
           hapax, (100.0 * (double)hapax) / (double)st->distinct_words);
    printf("Type-Token Ratio (V / N): %.4f (%.2f%%)\n", ttr, ttr * 100.0);
    printf("Lexical Diversity Score : %.2f / 100.00 (%s)\n", lds, diversity_label(ttr));
}

void generate_text_summary(struct TextState *st) {
    const struct wordStat *p;
    const struct wordStat *end;
    const struct wordStat *longest;
    const struct wordStat *freq;
    double ttr, avg_len, lds;
    int hapax;

    if (st->total_words <= 0 || st->distinct_words <= 0 || st->stats == NULL) {
        printf("\nNo text loaded.\n");
        return;
    }

    calc_diversity(st, &ttr, &hapax, &avg_len, &lds);
    longest = st->stats;
    freq = st->stats;
    end = st->stats + st->distinct_words;

    for (p = st->stats + 1; p < end; p++) {
        if (strlen(p->name) > strlen(longest->name)) longest = p;
        if (p->count > freq->count) freq = p;
    }

    printf("\nText Summary\n");
    printf("--------------------------\n");
    printf("Student ID              : %s\n", STUDENT_ID);
    printf("Source                  : %s\n", st->source_label);
    printf("Total words             : %d\n", st->total_words);
    printf("Distinct words          : %d\n", st->distinct_words);
    printf("Average word length     : %.2f characters\n", avg_len);
    printf("Longest word            : '%s' (%lu characters)\n",
           longest->name, (unsigned long)strlen(longest->name));
    printf("Most frequent word      : '%s' (%d occurrences)\n", freq->name, freq->count);
    if (st->truncated_count > 0) {
        printf("Truncated (>39 chars)   : %d word(s)\n", st->truncated_count);
    }
    printf("Lexical Diversity Score : %.2f / 100.00 (TTR: %.2f%%, H1: %d -> %s)\n",
           lds, ttr * 100.0, hapax, diversity_label(ttr));
}

void inspect_memory_addresses(struct TextState *st) {
    int idx = 0;
    const struct wordStat *entry = NULL;

    if (st->distinct_words > 0 && st->stats != NULL) {
        char prompt[96];
        int req;
        snprintf(prompt, sizeof(prompt),
                 "Select wordStat index (0 to %d, Enter for 0): ",
                 st->distinct_words - 1);
        if (read_choice_int(prompt, &req) > 0 && req >= 0 && req < st->distinct_words) {
            idx = req;
        }
        entry = st->stats + idx;
    }

    printf("\nMemory Inspection\n");
    printf("--------------------------\n");
    printf("Text buffer address   : %p\n", (void *)st->text_buf);
    printf("Word statistics array : %p\n", (void *)st->stats);
    if (entry != NULL) {
        size_t offset = (size_t)((const char *)entry - (const char *)st->stats);
        printf("Selected word-stat    : %p (index %d -> '%s', count=%d)\n\n",
               (void *)entry, idx, entry->name, entry->count);
        printf("What these addresses represent:\n");
        printf("1. %p is the heap block holding the raw null-terminated text (%lu/%lu bytes).\n",
               (void *)st->text_buf, (unsigned long)(st->text_len + 1), (unsigned long)st->text_cap);
        printf("2. %p is the start of the dynamic struct wordStat array (%d slots, %lu bytes each).\n",
               (void *)st->stats, st->stats_cap, (unsigned long)sizeof(struct wordStat));
        printf("3. %p is stats + %d, sitting %lu bytes past the start of the wordStat array.\n",
               (void *)entry, idx, (unsigned long)offset);
    } else {
        printf("Selected word-stat    : %p\n", (void *)entry);
    }
}

void enter_custom_paragraph(struct TextState *st) {
    char src_line[160];
    size_t len = 0, cap = 0;
    char *raw;

    printf("\nSource title/author (press Enter for 'Custom User Input'): ");
    if (!read_line_clean(src_line, sizeof(src_line))) {
        return;
    }

    printf("Paste or type paragraph below (press Enter twice to finish):\n");
    raw = read_growing_stdin_text(&len, &cap);
    if (raw == NULL) {
        printf("Memory allocation failed while reading text.\n");
        return;
    }
    if (len == 0) {
        free(raw);
        printf("Input was empty. Keeping previous text.\n");
        return;
    }

    free(st->text_buf);
    st->text_buf = raw;
    st->text_len = len;
    st->text_cap = cap;

    if (strlen(src_line) > 0) {
        strncpy(st->source_label, src_line, sizeof(st->source_label) - 1);
        st->source_label[sizeof(st->source_label) - 1] = '\0';
    } else {
        strcpy(st->source_label, "Custom User Input");
    }

    if (tokenize_buffer(st)) {
        printf("Grew text buffer from %d to %lu bytes (%lu chars). Extracted %d words (%d distinct).\n",
               INIT_TEXT_BYTES, (unsigned long)st->text_cap, (unsigned long)st->text_len,
               st->total_words, st->distinct_words);
    }
}

static void cleanup_state(struct TextState *st) {
    free(st->text_buf);
    st->text_buf = NULL;
    free(st->stats);
    st->stats = NULL;
}

int main(void) {
    TextAction actions[10] = {
        count_words,
        longest_word,
        most_frequent,
        display_word_statistics,
        sort_word_statistics,
        search_word,
        generate_text_summary,
        custom_linguistic_analysis,
        inspect_memory_addresses,
        enter_custom_paragraph
    };

    struct TextState state;
    int start_mode;
    int choice;
    int status;

    memset(&state, 0, sizeof(state));
    strncpy(state.source_label, DEFAULT_SOURCE, sizeof(state.source_label) - 1);

    printf("Student ID: %s\n", STUDENT_ID);
    printf("Project: Dynamic Text Mining and Linguistic Pattern Analyzer\n");
    printf("Source: %s\n", state.source_label);
    printf("Custom Analysis: Lexical Diversity Score\n\n");

    printf("Initial Text Source:\n");
    printf("1. Load 219-word published passage (Charles Darwin, 1859)\n");
    printf("2. Paste or type a paragraph now\n");

    status = read_choice_int("Select (1-2, Enter for 1): ", &start_mode);
    if (status > 0 && start_mode == 2) {
        enter_custom_paragraph(&state);
    }

    if (state.text_buf == NULL) {
        state.text_buf = copy_into_growing_buffer(
            DEFAULT_PASSAGE, &state.text_len, &state.text_cap
        );
        if (state.text_buf == NULL || !tokenize_buffer(&state)) {
            cleanup_state(&state);
            return EXIT_FAILURE;
        }
        printf("Loaded passage (%lu chars in %lu-byte heap buffer): %d words, %d distinct.\n",
               (unsigned long)state.text_len, (unsigned long)state.text_cap,
               state.total_words, state.distinct_words);
    }

    while (1) {
        printf("\nMenu\n");
        printf("1. Count words\n");
        printf("2. Longest word\n");
        printf("3. Most frequent word\n");
        printf("4. Display word statistics\n");
        printf("5. Sort word statistics\n");
        printf("6. Search for a word\n");
        printf("7. Generate text summary\n");
        printf("8. Run custom linguistic analysis\n");
        printf("9. Memory address inspection\n");
        printf("10. Enter or paste a new paragraph\n");
        printf("11. Exit\n");

        status = read_choice_int("Choice (1-11): ", &choice);
        if (status == 0) break;
        if (status < 0 || choice < 1 || choice > 11) {
            printf("Invalid choice. Pick 1 to 11.\n");
            continue;
        }
        if (choice == 11) break;

        actions[choice - 1](&state);
    }

    cleanup_state(&state);
    printf("\nFreed text buffer and word statistics array.\n");
    return EXIT_SUCCESS;
}
```

### 2. Selected Paragraph and Source Details

**Source:** Charles Darwin, *On the Origin of Species by Means of Natural Selection*, John Murray, London, 1859, Chapter XIV, pp. 489-490 (219 total words, 135 distinct words).

> It is interesting to contemplate an entangled bank, clothed with many plants of many kinds, with birds singing on the bushes, with various insects flitting about, and with worms crawling through the damp earth, and to reflect that these elaborately constructed forms, so different from each other, and dependent on each other in so complex a manner, have all been produced by laws acting around us. These laws, taken in the largest sense, being Growth with Reproduction; Inheritance which is almost implied by reproduction; Variability from the indirect and direct action of the external conditions of life, and from use and disuse; a Ratio of Increase so high as to lead to a Struggle for Life, and as a consequence to Natural Selection, entailing Divergence of Character and the Extinction of less-improved forms. Thus, from the war of nature, from famine and death, the most exalted object which we are capable of conceiving, namely, the production of the higher animals, directly follows. There is grandeur in this view of life, with its several powers, having been originally breathed into a few forms or into one; and that, whilst this planet has gone cycling on according to the fixed law of gravity, from so simple a beginning endless forms most beautiful and most wonderful have been, and are being, evolved.

### 3. Sample Output (Analysis Operations, Memory Addresses & Growing Input)

```text
Student ID: 1376251039
Project: Dynamic Text Mining and Linguistic Pattern Analyzer
Source: On the Origin of Species (Chapter XIV, pp. 489-490) by Charles Darwin (John Murray, 1859)
Custom Analysis: Lexical Diversity Score

Initial Text Source:
1. Load 219-word published passage (Charles Darwin, 1859)
2. Paste or type a paragraph now
Select (1-2, Enter for 1): 1
Loaded passage (1317 chars in 2048-byte heap buffer): 219 words, 135 distinct.

Menu
1. Count words
2. Longest word
3. Most frequent word
4. Display word statistics
5. Sort word statistics
6. Search for a word
7. Generate text summary
8. Run custom linguistic analysis
9. Memory address inspection
10. Enter or paste a new paragraph
11. Exit
Choice (1-11): 1

Word Count
Total words   : 219
Distinct words: 135
Buffer size   : 1317 chars stored in 2048-byte heap block

Menu
...
Choice (1-11): 2

Longest word: 'less-improved' (length: 13, count: 1)

Menu
...
Choice (1-11): 3

Most frequent word(s):
'and' -> 12 occurrences (5.48% of text)

Menu
...
Choice (1-11): 5

Sort Word Statistics:
1. Alphabetically (A to Z)
2. By frequency (highest first)
Sort order (1-2): 2
Sorted 135 words by frequency.

Menu
...
Choice (1-11): 6

Word to search: 'life'
Found 'life' -> 3 occurrence(s) at entry 00000240C61580A0

Menu
...
Choice (1-11): 6

Word to search: less-improved
Found 'less-improved' -> 1 occurrence(s) at entry 00000240C6158F94

Menu
...
Choice (1-11): 8

Lexical Diversity Analysis
--------------------------
Formula: LDS = 100 * (0.65 * (V / N) + 0.35 * (H1 / V))
Total words (N)         : 219
Distinct words (V)      : 135
Single-use words (H1)   : 105 (77.78% of vocabulary)
Type-Token Ratio (V / N): 0.6164 (61.64%)
Lexical Diversity Score : 67.29 / 100.00 (Moderate-high diversity)

Menu
...
Choice (1-11): 7

Text Summary
--------------------------
Student ID              : 1376251039
Source                  : On the Origin of Species (Chapter XIV, pp. 489-490) by Charles Darwin (John Murray, 1859)
Total words             : 219
Distinct words          : 135
Average word length     : 4.87 characters
Longest word            : 'less-improved' (13 characters)
Most frequent word      : 'and' (12 occurrences)
Lexical Diversity Score : 67.29 / 100.00 (TTR: 61.64%, H1: 105 -> Moderate-high diversity)

Menu
...
Choice (1-11): 9
Select wordStat index (0 to 134, Enter for 0): 3

Memory Inspection
--------------------------
Text buffer address   : 00000240C6154FD0
Word statistics array : 00000240C6157E90
Selected word-stat    : 00000240C6157F14 (index 3 -> 'a', count=6)

What these addresses represent:
1. 00000240C6154FD0 is the heap block holding the raw null-terminated text (1318/2048 bytes).
2. 00000240C6157E90 is the start of the dynamic struct wordStat array (256 slots, 44 bytes each).
3. 00000240C6157F14 is stats + 3, sitting 132 bytes past the start of the wordStat array.

Menu
...
Choice (1-11): 10

Source title/author (press Enter for 'Custom User Input'): Embedded Lab Field Notes
Paste or type paragraph below (press Enter twice to finish):
Sensor nodes don't allocate fixed buffers; each sensor reads real-time data, filters noisy sensor spikes, and logs analog-to-digital-temperature-calibration-routine packets cleanly!
If a node isn't calibrated, low-level pointer checks catch bad frames before memory fills up.

Note: word longer than 39 chars truncated to 'analog-to-digital-temperature-calibrati'
Grew text buffer from 64 to 512 bytes (275 chars). Extracted 35 words (33 distinct).

Menu
...
Choice (1-11): 4

Idx    Word                                      Length   Count
---------------------------------------------------------------
0      sensor                                         6       3
1      nodes                                          5       1
2      don't                                          5       1
3      allocate                                       8       1
4      fixed                                          5       1
5      buffers                                        7       1
6      each                                           4       1
7      reads                                          5       1
8      real-time                                      9       1
9      data                                           4       1
10     filters                                        7       1
11     noisy                                          5       1
12     spikes                                         6       1
13     and                                            3       1
14     logs                                           4       1
15     analog-to-digital-temperature-calibrati       39       1
16     packets                                        7       1
17     cleanly                                        7       1
18     if                                             2       1
19     a                                              1       1
20     node                                           4       1
21     isn't                                          5       1
22     calibrated                                    10       1
23     low-level                                      9       1
24     pointer                                        7       1
25     checks                                         6       1
26     catch                                          5       1
27     bad                                            3       1
28     frames                                         6       1
29     before                                         6       1
30     memory                                         6       1
31     fills                                          5       1
32     up                                             2       1
Distinct: 33 | Total words: 35 | Allocated slots: 64

Menu
...
Choice (1-11): 7

Text Summary
--------------------------
Student ID              : 1376251039
Source                  : Embedded Lab Field Notes
Total words             : 35
Distinct words          : 33
Average word length     : 6.43 characters
Longest word            : 'analog-to-digital-temperature-calibrati' (39 characters)
Most frequent word      : 'sensor' (3 occurrences)
Truncated (>39 chars)   : 1 word(s)
Lexical Diversity Score : 95.23 / 100.00 (TTR: 94.29%, H1: 32 -> High lexical diversity)

Menu
...
Choice (1-11): 11

Freed text buffer and word statistics array.
```

### 4. Text Processing Rules & Custom Analysis Explanation

- **Dynamic Text Buffer & Word-Statistics Resizing:** Reading pasted text in C is like packing boxes when you do not know ahead of time whether someone is bringing two books or an entire shelf: a fixed `char text[256]` clips long paragraphs, while a huge static buffer wastes RAM on short inputs. In `read_growing_stdin_text()`, the heap buffer starts at 64 bytes with `malloc()` and doubles via `realloc()` (`64 -> 128 -> 256 -> 512 ...`) whenever incoming characters fill it. In Option 10 above, pasting a 275-character paragraph grew the text buffer from 64 bytes to 512 bytes automatically. Distinct words are stored in a dynamic `struct wordStat` array starting at 8 slots and doubling as new vocabulary appears, and menu options 1 through 10 are dispatched via the `TextAction actions[10]` function pointer table.
- **Pointer Tokenization & Normalization Rules:** `next_word_ptr()` walks the raw text buffer with a `const char *` cursor instead of array subscripts and handles edge cases with four rules:
  1. **Case Differences:** Every letter is converted to lowercase with `tolower()`, so `"Sensor"` and `"sensor"` or `"Reproduction"` and `"reproduction"` merge into a single count via `strcmp()`.
  2. **Punctuation & Repeated Whitespace:** Spaces, newlines, commas, semicolons, periods, exclamation marks, and outer quotes act as word boundaries. Consecutive spaces or punctuation marks are skipped by advancing the pointer until the next alphanumeric character.
  3. **Apostrophes & Hyphens:** `is_mid_word_connector()` keeps `'` or `-` only when both adjacent characters (`*(p - 1)` and `*(p + 1)`) are alphanumeric. Contractions like `"don't"` and `"isn't"` and hyphenated compounds like `"less-improved"` and `"real-time"` stay intact as single words, whereas outer quotes like `'life'` are stripped. Because `search_word()` passes queries through `next_word_ptr()` too, searching `'life'` normalizes to `life` and finds all 3 occurrences in Darwin's paragraph.
  4. **39-Character Storage Limit (`char name[40]`):** Words exceeding 39 characters are truncated safely at 39 characters (with any trailing `-` or `'` trimmed off the cut edge) and null-terminated before `strcpy()` copies them into `struct wordStat`, as shown by `analog-to-digital-temperature-calibrati` in Option 10.
- **Memory Address Inspection (`%p`):** `inspect_memory_addresses()` casts pointers to `(void *)` and prints three live heap addresses: (1) `st->text_buf`, the base of the character buffer holding the null-terminated text; (2) `st->stats`, the base of the dynamic `struct wordStat` array; and (3) `st->stats + 3`, the address of the fourth `wordStat` element. Because `sizeof(struct wordStat)` is 44 bytes (`char name[40]` plus a 4-byte `int count`), index 3 sits `3 * 44 = 132` bytes (`0x84`) past the start of the `wordStat` array.
- **Custom Linguistic Analysis (Lexical Diversity Score):** Raw Type-Token Ratio (`V / N`, distinct words divided by total words) naturally drops on longer passages because grammar words (`"and"`, `"of"`, `"the"`, `"with"`) repeat in every sentence. In `custom_linguistic_analysis()`, I paired Type-Token Ratio with the Hapax Ratio (`H1 / V`, the fraction of distinct words used only once):

```text
Type-Token Ratio : TTR = V / N
Hapax Ratio      : HR  = H1 / V
Diversity Score  : LDS = 100.0 * ((0.65 * TTR) + (0.35 * HR))
```

  `TTR` carries 65% of the weight for overall vocabulary spread, while `HR` carries 35% to reward one-off descriptive words. On Darwin's 219-word passage (`V = 135` distinct words, `H1 = 105` single-use words), `TTR = 135 / 219 = 0.6164` (`61.64%`) and `HR = 105 / 135 = 0.7778` (`77.78%`), yielding `LDS = 67.29 / 100.00` (**Moderate-high diversity**). That fits Darwin's style: deliberate repetition of structural connectors (`"and"` 12 times, `"of"` 11 times) balanced against vivid single-use nouns and verbs (`"entangled"`, `"flitting"`, `"grandeur"`).

---

## Project 3: Dynamic IoT Event Monitoring and Callback Engine

### 1. C Source Code (`Project3_IoT_Monitoring/main.c`)

```c
#define __USE_MINGW_ANSI_STDIO 1
#define _CRT_SECURE_NO_WARNINGS

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <time.h>
#include <math.h>

#define STUDENT_ID      "1376251039"
#define DEV_NAME_LEN    40
#define INITIAL_DEVICES 5
#define DEFAULT_BATCH   12

enum DeviceType {
    TYPE_TEMP     = 0,
    TYPE_PRESSURE = 1,
    TYPE_BATTERY  = 2
};

enum DeviceStatus {
    STATUS_IDLE   = 0,
    STATUS_NORMAL = 1,
    STATUS_ALERT  = 2
};

// safe operating ranges
#define TEMP_MIN_SAFE   0.0f
#define TEMP_MAX_SAFE   45.0f
#define PRESS_MIN_SAFE  95
#define PRESS_MAX_SAFE  125
#define BATT_MIN_SAFE   3.30f
#define BATT_MAX_SAFE   4.20f

// simulation bounds (wider than safe limits so both normal and alert readings occur)
#define TEMP_SIM_LOW   -15.0f
#define TEMP_SIM_HIGH   68.0f
#define PRESS_SIM_LOW   82
#define PRESS_SIM_HIGH  142
#define BATT_SIM_LOW    2.85f
#define BATT_SIM_HIGH   4.42f

// max consecutive step change before sensor_drift_detector flags a jump
#define TEMP_DRIFT_LIMIT  18.0f
#define PRESS_DRIFT_LIMIT 22
#define BATT_DRIFT_LIMIT  0.65f

struct Device {
    int id;
    char name[DEV_NAME_LEN];
    int type;
    union {
        float temperature;
        int pressure;
        float voltage;
    } readings;
    int status;

    // previous reading kept in a matching union for drift checks
    int has_prev;
    union {
        float temperature;
        int pressure;
        float voltage;
    } prev_readings;
    int samples_seen;
};

struct QueuedReading {
    int device_id;
    int type;
    union {
        float temperature;
        int pressure;
        float voltage;
    } val;
};

struct AlertEntry {
    int device_id;
    char device_name[DEV_NAME_LEN];
    int device_type;
    int is_drift;
    char value_str[32];
    char limit_str[48];
    char reason[96];
    char callback_fn[40];
};

struct MonitorHub {
    struct Device *devices;
    int device_count;

    struct QueuedReading *queue;
    int queue_count;
    int queue_cap;

    struct AlertEntry *alerts;
    int alert_count;
    int alert_cap;

    int processed_total;
    int normal_total;
    int abnormal_total;
    int range_alerts[3];
    int drift_alerts[3];

    int drift_checks;
    int drift_flags;
    float max_dt;
    int max_dp;
    float max_dv;
};

typedef void (*DeviceCallback)(struct Device *dev);
typedef void (*MenuAction)(struct MonitorHub *hub);

void process_device(struct Device *device, void (*callback)(struct Device *));
void temperature_monitor(struct Device *device);
void pressure_monitor(struct Device *device);
void battery_monitor(struct Device *device);
void sensor_drift_detector(struct Device *device);

void register_device(struct MonitorHub *hub);
void display_devices(struct MonitorHub *hub);
void remove_device(struct MonitorHub *hub);
void simulate_readings(struct MonitorHub *hub);
void process_readings(struct MonitorHub *hub);
void display_alerts(struct MonitorHub *hub);
void monitoring_summary(struct MonitorHub *hub);

// active hub used inside void (*callback)(struct Device *) to record alert details
static struct MonitorHub *g_hub = NULL;

static const char *type_name(int t) {
    if (t == TYPE_TEMP)     return "Temperature";
    if (t == TYPE_PRESSURE) return "Pressure";
    if (t == TYPE_BATTERY)  return "Battery Voltage";
    return "Unknown";
}

static const char *status_name(int s) {
    if (s == STATUS_NORMAL) return "Normal";
    if (s == STATUS_ALERT)  return "Alert";
    return "Unprocessed";
}

static void trim_spaces(char *s) {
    char *start = s;
    char *end;
    size_t len;

    if (s == NULL || *s == '\0') return;
    while (*start != '\0' && isspace((unsigned char)*start)) start++;
    len = strlen(start);
    if (start != s) memmove(s, start, len + 1);
    if (len == 0) return;
    end = s + len - 1;
    while (end >= s && isspace((unsigned char)*end)) {
        *end = '\0';
        end--;
    }
}

static int read_line_clean(char *buf, size_t size) {
    size_t len;
    int ch;

    if (fgets(buf, (int)size, stdin) == NULL) return 0;
    len = strlen(buf);
    if (len > 0 && buf[len - 1] == '\n') {
        buf[len - 1] = '\0';
    } else {
        while ((ch = getchar()) != '\n' && ch != EOF) {
        }
    }
    trim_spaces(buf);
    return 1;
}

static int read_int_checked(const char *prompt, int *out) {
    char line[128];
    char *endptr = NULL;
    long val;

    printf("%s", prompt);
    if (!read_line_clean(line, sizeof(line))) return 0;
    if (line[0] == '\0') return -1;

    errno = 0;
    val = strtol(line, &endptr, 10);
    if (errno == ERANGE || endptr == line || (endptr != NULL && *endptr != '\0') ||
        val < (long)INT_MIN || val > (long)INT_MAX) {
        return -1;
    }
    *out = (int)val;
    return 1;
}

static struct Device *find_device_ptr(struct Device *arr, int count, int id) {
    struct Device *p;
    struct Device *end = arr + count;

    for (p = arr; p < end; p++) {
        if (p->id == id) return p;
    }
    return NULL;
}

// only read the union field that matches dev->type
static void format_device_value(const struct Device *dev, char *buf, size_t size) {
    if (dev->samples_seen == 0) {
        snprintf(buf, size, "N/A");
        return;
    }
    if (dev->type == TYPE_TEMP) {
        snprintf(buf, size, "%.2f C", dev->readings.temperature);
    } else if (dev->type == TYPE_PRESSURE) {
        snprintf(buf, size, "%d kPa", dev->readings.pressure);
    } else if (dev->type == TYPE_BATTERY) {
        snprintf(buf, size, "%.2f V", dev->readings.voltage);
    } else {
        snprintf(buf, size, "Invalid");
    }
}

static void format_queued_value(const struct QueuedReading *q, char *buf, size_t size) {
    if (q->type == TYPE_TEMP) {
        snprintf(buf, size, "%.2f C", q->val.temperature);
    } else if (q->type == TYPE_PRESSURE) {
        snprintf(buf, size, "%d kPa", q->val.pressure);
    } else if (q->type == TYPE_BATTERY) {
        snprintf(buf, size, "%.2f V", q->val.voltage);
    } else {
        snprintf(buf, size, "Invalid");
    }
}

static void push_alert(struct MonitorHub *hub,
                       const struct Device *dev,
                       int is_drift,
                       const char *val_str,
                       const char *limit_str,
                       const char *reason,
                       const char *cb_name) {
    struct AlertEntry *slot;

    if (hub == NULL) return;

    if (hub->alert_count >= hub->alert_cap) {
        int next_cap = (hub->alert_cap == 0) ? 8 : (hub->alert_cap * 2);
        struct AlertEntry *tmp = (struct AlertEntry *)realloc(
            hub->alerts, (size_t)next_cap * sizeof(struct AlertEntry)
        );
        if (tmp == NULL) {
            fprintf(stderr, "Error: realloc failed on alert log.\n");
            return;
        }
        hub->alerts = tmp;
        hub->alert_cap = next_cap;
    }

    slot = hub->alerts + hub->alert_count;
    slot->device_id = dev->id;
    strncpy(slot->device_name, dev->name, DEV_NAME_LEN - 1);
    slot->device_name[DEV_NAME_LEN - 1] = '\0';
    slot->device_type = dev->type;
    slot->is_drift = is_drift;

    strncpy(slot->value_str, val_str, sizeof(slot->value_str) - 1);
    slot->value_str[sizeof(slot->value_str) - 1] = '\0';
    strncpy(slot->limit_str, limit_str, sizeof(slot->limit_str) - 1);
    slot->limit_str[sizeof(slot->limit_str) - 1] = '\0';
    strncpy(slot->reason, reason, sizeof(slot->reason) - 1);
    slot->reason[sizeof(slot->reason) - 1] = '\0';
    strncpy(slot->callback_fn, cb_name, sizeof(slot->callback_fn) - 1);
    slot->callback_fn[sizeof(slot->callback_fn) - 1] = '\0';

    hub->alert_count++;
    if (dev->type >= 0 && dev->type < 3) {
        if (is_drift) hub->drift_alerts[dev->type]++;
        else hub->range_alerts[dev->type]++;
    }
}

void process_device(struct Device *device, void (*callback)(struct Device *)) {
    if (device == NULL || callback == NULL) {
        return;
    }
    callback(device);
}

void temperature_monitor(struct Device *device) {
    float t;
    char val[32], lim[48];

    if (device == NULL || device->type != TYPE_TEMP) return;

    t = device->readings.temperature;
    snprintf(val, sizeof(val), "%.2f C", t);
    snprintf(lim, sizeof(lim), "%.1f C to %.1f C", TEMP_MIN_SAFE, TEMP_MAX_SAFE);

    if (t < TEMP_MIN_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Temperature dropped below minimum safe limit", "temperature_monitor");
    } else if (t > TEMP_MAX_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Temperature exceeded maximum safe limit", "temperature_monitor");
    } else {
        device->status = STATUS_NORMAL;
    }
}

void pressure_monitor(struct Device *device) {
    int p;
    char val[32], lim[48];

    if (device == NULL || device->type != TYPE_PRESSURE) return;

    p = device->readings.pressure;
    snprintf(val, sizeof(val), "%d kPa", p);
    snprintf(lim, sizeof(lim), "%d kPa to %d kPa", PRESS_MIN_SAFE, PRESS_MAX_SAFE);

    if (p < PRESS_MIN_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Pressure below minimum operating threshold", "pressure_monitor");
    } else if (p > PRESS_MAX_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Pressure above maximum operating threshold", "pressure_monitor");
    } else {
        device->status = STATUS_NORMAL;
    }
}

void battery_monitor(struct Device *device) {
    float v;
    char val[32], lim[48];

    if (device == NULL || device->type != TYPE_BATTERY) return;

    v = device->readings.voltage;
    snprintf(val, sizeof(val), "%.2f V", v);
    snprintf(lim, sizeof(lim), "%.2f V to %.2f V", BATT_MIN_SAFE, BATT_MAX_SAFE);

    if (v < BATT_MIN_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Battery voltage critically low", "battery_monitor");
    } else if (v > BATT_MAX_SAFE) {
        device->status = STATUS_ALERT;
        push_alert(g_hub, device, 0, val, lim,
                   "Battery voltage above safe charge ceiling", "battery_monitor");
    } else {
        device->status = STATUS_NORMAL;
    }
}

// custom callback: checks step delta against previous reading for the same sensor
void sensor_drift_detector(struct Device *device) {
    char val[32], lim[48], why[96];

    if (device == NULL || !device->has_prev) return;
    if (g_hub != NULL) g_hub->drift_checks++;

    if (device->type == TYPE_TEMP) {
        float dt = fabsf(device->readings.temperature - device->prev_readings.temperature);
        if (g_hub != NULL && dt > g_hub->max_dt) g_hub->max_dt = dt;
        if (dt > TEMP_DRIFT_LIMIT) {
            device->status = STATUS_ALERT;
            snprintf(val, sizeof(val), "%.2f C (delta %.2f)", device->readings.temperature, dt);
            snprintf(lim, sizeof(lim), "Step change <= %.1f C", TEMP_DRIFT_LIMIT);
            snprintf(why, sizeof(why), "Rapid temperature jump from %.2f C to %.2f C",
                     device->prev_readings.temperature, device->readings.temperature);
            push_alert(g_hub, device, 1, val, lim, why, "sensor_drift_detector");
            if (g_hub != NULL) g_hub->drift_flags++;
        }
    } else if (device->type == TYPE_PRESSURE) {
        int dp = abs(device->readings.pressure - device->prev_readings.pressure);
        if (g_hub != NULL && dp > g_hub->max_dp) g_hub->max_dp = dp;
        if (dp > PRESS_DRIFT_LIMIT) {
            device->status = STATUS_ALERT;
            snprintf(val, sizeof(val), "%d kPa (delta %d)", device->readings.pressure, dp);
            snprintf(lim, sizeof(lim), "Step change <= %d kPa", PRESS_DRIFT_LIMIT);
            snprintf(why, sizeof(why), "Sudden pressure shift from %d kPa to %d kPa",
                     device->prev_readings.pressure, device->readings.pressure);
            push_alert(g_hub, device, 1, val, lim, why, "sensor_drift_detector");
            if (g_hub != NULL) g_hub->drift_flags++;
        }
    } else if (device->type == TYPE_BATTERY) {
        float dv = fabsf(device->readings.voltage - device->prev_readings.voltage);
        if (g_hub != NULL && dv > g_hub->max_dv) g_hub->max_dv = dv;
        if (dv > BATT_DRIFT_LIMIT) {
            device->status = STATUS_ALERT;
            snprintf(val, sizeof(val), "%.2f V (delta %.2f)", device->readings.voltage, dv);
            snprintf(lim, sizeof(lim), "Step change <= %.2f V", BATT_DRIFT_LIMIT);
            snprintf(why, sizeof(why), "Abrupt voltage swing from %.2f V to %.2f V",
                     device->prev_readings.voltage, device->readings.voltage);
            push_alert(g_hub, device, 1, val, lim, why, "sensor_drift_detector");
            if (g_hub != NULL) g_hub->drift_flags++;
        }
    }
}

static int init_default_fleet(struct MonitorHub *hub) {
    struct Preset {
        int id;
        const char *name;
        int type;
    };
    static const struct Preset defaults[INITIAL_DEVICES] = {
        {201, "ServerRoom-Temp-A1",   TYPE_TEMP},
        {202, "CoolantPipe-Press-B1", TYPE_PRESSURE},
        {203, "SolarNode-Batt-C1",    TYPE_BATTERY},
        {204, "TurbineBay-Temp-A2",   TYPE_TEMP},
        {205, "BackupUPS-Batt-C2",    TYPE_BATTERY}
    };
    int i;

    hub->devices = (struct Device *)calloc(INITIAL_DEVICES, sizeof(struct Device));
    if (hub->devices == NULL) return 0;

    for (i = 0; i < INITIAL_DEVICES; i++) {
        struct Device *d = hub->devices + i;
        d->id = defaults[i].id;
        strncpy(d->name, defaults[i].name, DEV_NAME_LEN - 1);
        d->name[DEV_NAME_LEN - 1] = '\0';
        d->type = defaults[i].type;
        d->status = STATUS_IDLE;
    }
    hub->device_count = INITIAL_DEVICES;
    return 1;
}

void register_device(struct MonitorHub *hub) {
    int id, t_choice;
    char name[DEV_NAME_LEN];
    struct Device *tmp;
    struct Device *slot;

    printf("\nRegister New Device\n");
    if (read_int_checked("Device ID: ", &id) <= 0 || id <= 0) {
        printf("Invalid ID. Must be a positive integer.\n");
        return;
    }
    if (find_device_ptr(hub->devices, hub->device_count, id) != NULL) {
        printf("Duplicate ID %d rejected. Device already registered.\n", id);
        return;
    }

    printf("Device Name: ");
    if (!read_line_clean(name, sizeof(name)) || strlen(name) == 0) {
        printf("Device name cannot be empty.\n");
        return;
    }

    printf("Sensor Type (1 = Temperature, 2 = Pressure, 3 = Battery Voltage): ");
    if (read_int_checked("", &t_choice) <= 0 || t_choice < 1 || t_choice > 3) {
        printf("Invalid sensor type.\n");
        return;
    }

    tmp = (struct Device *)realloc(
        hub->devices, (size_t)(hub->device_count + 1) * sizeof(struct Device)
    );
    if (tmp == NULL) {
        printf("realloc failed. Existing device array preserved.\n");
        return;
    }

    hub->devices = tmp;
    slot = hub->devices + hub->device_count;
    memset(slot, 0, sizeof(struct Device));
    slot->id = id;
    strncpy(slot->name, name, DEV_NAME_LEN - 1);
    slot->name[DEV_NAME_LEN - 1] = '\0';
    slot->type = t_choice - 1;
    slot->status = STATUS_IDLE;

    hub->device_count++;
    printf("Registered %s (ID %d, %s). Active devices: %d (%lu bytes).\n",
           slot->name, slot->id, type_name(slot->type),
           hub->device_count,
           (unsigned long)((size_t)hub->device_count * sizeof(struct Device)));
}

void display_devices(struct MonitorHub *hub) {
    const struct Device *p;
    const struct Device *end;

    if (hub->device_count <= 0 || hub->devices == NULL) {
        printf("\nNo devices registered.\n");
        return;
    }

    end = hub->devices + hub->device_count;
    printf("\n%-5s  %-24s  %-16s  %-12s  %-11s\n",
           "ID", "Device Name", "Type", "Last Value", "Status");
    printf("--------------------------------------------------------------------------\n");
    for (p = hub->devices; p < end; p++) {
        char val[32];
        format_device_value(p, val, sizeof(val));
        printf("%-5d  %-24.24s  %-16s  %-12s  %-11s\n",
               p->id, p->name, type_name(p->type), val, status_name(p->status));
    }
    printf("Registered devices: %d | Unprocessed readings in queue: %d\n",
           hub->device_count, hub->queue_count);
}

void remove_device(struct MonitorHub *hub) {
    int id;
    struct Device *target;
    struct Device *p;
    struct Device *end;
    char removed[DEV_NAME_LEN];

    if (hub->device_count <= 0 || hub->devices == NULL) {
        printf("\nNo devices to remove.\n");
        return;
    }
    if (read_int_checked("\nDevice ID to remove: ", &id) <= 0 || id <= 0) {
        printf("Invalid ID.\n");
        return;
    }

    target = find_device_ptr(hub->devices, hub->device_count, id);
    if (target == NULL) {
        printf("Device ID %d not found.\n", id);
        return;
    }

    strncpy(removed, target->name, DEV_NAME_LEN - 1);
    removed[DEV_NAME_LEN - 1] = '\0';

    end = hub->devices + hub->device_count;
    for (p = target; p < end - 1; p++) {
        *p = *(p + 1);
    }
    hub->device_count--;

    if (hub->device_count == 0) {
        free(hub->devices);
        hub->devices = NULL;
        printf("Removed %s (ID %d). Registry is now empty.\n", removed, id);
    } else {
        struct Device *shrunk = (struct Device *)realloc(
            hub->devices, (size_t)hub->device_count * sizeof(struct Device)
        );
        if (shrunk != NULL) hub->devices = shrunk;
        printf("Removed %s (ID %d). Active devices: %d (%lu bytes).\n",
               removed, id, hub->device_count,
               (unsigned long)((size_t)hub->device_count * sizeof(struct Device)));
    }
}

static float rand_float(float lo, float hi) {
    return lo + ((float)rand() / (float)RAND_MAX) * (hi - lo);
}

static int queue_batch(struct MonitorHub *hub, int n, int show_rows) {
    int i;

    if (show_rows) {
        printf("\n%-4s  %-5s  %-22s  %-16s  %-12s  %-14s\n",
               "No.", "ID", "Device Name", "Type", "Generated", "State");
        printf("--------------------------------------------------------------------------------\n");
    }

    for (i = 0; i < n; i++) {
        // cover every registered sensor first, then pick randomly
        int idx = (i < hub->device_count) ? i : (rand() % hub->device_count);
        const struct Device *dev = hub->devices + idx;
        struct QueuedReading *slot;
        char val[32];

        if (hub->queue_count >= hub->queue_cap) {
            int next_cap = (hub->queue_cap == 0) ? 16 : (hub->queue_cap * 2);
            struct QueuedReading *tmp = (struct QueuedReading *)realloc(
                hub->queue, (size_t)next_cap * sizeof(struct QueuedReading)
            );
            if (tmp == NULL) {
                fprintf(stderr, "Error: realloc failed on reading queue.\n");
                return 0;
            }
            hub->queue = tmp;
            hub->queue_cap = next_cap;
        }

        slot = hub->queue + hub->queue_count;
        slot->device_id = dev->id;
        slot->type = dev->type;

        if (dev->type == TYPE_TEMP) {
            slot->val.temperature = rand_float(TEMP_SIM_LOW, TEMP_SIM_HIGH);
        } else if (dev->type == TYPE_PRESSURE) {
            slot->val.pressure = PRESS_SIM_LOW + (rand() % (PRESS_SIM_HIGH - PRESS_SIM_LOW + 1));
        } else if (dev->type == TYPE_BATTERY) {
            slot->val.voltage = rand_float(BATT_SIM_LOW, BATT_SIM_HIGH);
        }

        hub->queue_count++;
        if (show_rows) {
            format_queued_value(slot, val, sizeof(val));
            printf("%-4d  %-5d  %-22.22s  %-16s  %-12s  %-14s\n",
                   i + 1, dev->id, dev->name, type_name(dev->type), val, "Queued");
        }
    }

    if (show_rows) {
        printf("Generated %d readings (%d queued for Option 5 callback processing).\n",
               n, hub->queue_count);
    }
    return 1;
}

void simulate_readings(struct MonitorHub *hub) {
    int count = DEFAULT_BATCH;
    int req;

    if (hub->device_count <= 0 || hub->devices == NULL) {
        printf("\nRegister at least one device first.\n");
        return;
    }

    printf("\nSimulation Ranges:\n");
    printf("  Temperature: %.1f C .. %.1f C (safe %.1f .. %.1f C)\n",
           TEMP_SIM_LOW, TEMP_SIM_HIGH, TEMP_MIN_SAFE, TEMP_MAX_SAFE);
    printf("  Pressure   : %d kPa .. %d kPa (safe %d .. %d kPa)\n",
           PRESS_SIM_LOW, PRESS_SIM_HIGH, PRESS_MIN_SAFE, PRESS_MAX_SAFE);
    printf("  Battery    : %.2f V .. %.2f V (safe %.2f .. %.2f V)\n",
           BATT_SIM_LOW, BATT_SIM_HIGH, BATT_MIN_SAFE, BATT_MAX_SAFE);

    if (read_int_checked("Readings to generate (10-200, Enter for 12): ", &req) > 0 &&
        req >= 10 && req <= 200) {
        count = req;
    }

    queue_batch(hub, count, 1);
}

void process_readings(struct MonitorHub *hub) {
    static const DeviceCallback monitors[3] = {
        temperature_monitor,
        pressure_monitor,
        battery_monitor
    };
    static const char *cb_names[3] = {
        "temperature_monitor",
        "pressure_monitor",
        "battery_monitor"
    };

    struct QueuedReading *q;
    struct QueuedReading *q_end;
    int step = 0;

    if (hub->device_count <= 0 || hub->devices == NULL) {
        printf("\nNo registered devices to process.\n");
        return;
    }

    if (hub->queue_count == 0 && hub->processed_total == 0) {
        printf("\nNo readings queued yet; generating %d readings first.\n", DEFAULT_BATCH);
        if (!queue_batch(hub, DEFAULT_BATCH, 0)) return;
    } else if (hub->queue_count == 0) {
        printf("\nAll queued readings have already been processed.\n");
        display_devices(hub);
        return;
    }

    g_hub = hub;
    q_end = hub->queue + hub->queue_count;

    printf("\nProcessing %d Readings via Callbacks\n", hub->queue_count);
    printf("%-4s  %-5s  %-22s  %-16s  %-10s  %-20s  %-18s\n",
           "No.", "ID", "Device Name", "Type", "Value", "Callback", "Result");
    printf("-------------------------------------------------------------------------------------------------------\n");

    for (q = hub->queue; q < q_end; q++) {
        struct Device *dev = find_device_ptr(hub->devices, hub->device_count, q->device_id);
        char val[32];
        int a0, a1, a2;
        const char *res;

        step++;
        if (dev == NULL) {
            printf("%-4d  %-5d  %-22s  %-16s  %-10s  %-20s  %-18s\n",
                   step, q->device_id, "(Removed)", type_name(q->type), "N/A", "-", "Skipped");
            continue;
        }

        // save old reading into prev_readings union before overwriting
        if (dev->samples_seen > 0) {
            if (dev->type == TYPE_TEMP) dev->prev_readings.temperature = dev->readings.temperature;
            else if (dev->type == TYPE_PRESSURE) dev->prev_readings.pressure = dev->readings.pressure;
            else if (dev->type == TYPE_BATTERY) dev->prev_readings.voltage = dev->readings.voltage;
            dev->has_prev = 1;
        }

        if (dev->type == TYPE_TEMP) dev->readings.temperature = q->val.temperature;
        else if (dev->type == TYPE_PRESSURE) dev->readings.pressure = q->val.pressure;
        else if (dev->type == TYPE_BATTERY) dev->readings.voltage = q->val.voltage;
        dev->samples_seen++;

        format_device_value(dev, val, sizeof(val));

        a0 = hub->alert_count;
        process_device(dev, monitors[dev->type]);
        a1 = hub->alert_count;
        process_device(dev, sensor_drift_detector);
        a2 = hub->alert_count;

        hub->processed_total++;
        if (a1 > a0 && a2 > a1) {
            hub->abnormal_total++;
            res = "Range + Drift Alert";
        } else if (a1 > a0) {
            hub->abnormal_total++;
            res = "Range Alert";
        } else if (a2 > a1) {
            hub->abnormal_total++;
            res = "Drift Alert";
        } else {
            hub->normal_total++;
            res = "Normal";
        }

        printf("%-4d  %-5d  %-22.22s  %-16s  %-10s  %-20s  %-18s\n",
               step, dev->id, dev->name, type_name(dev->type),
               val, cb_names[dev->type], res);
    }

    g_hub = NULL;
    free(hub->queue);
    hub->queue = NULL;
    hub->queue_count = 0;
    hub->queue_cap = 0;
}

void display_alerts(struct MonitorHub *hub) {
    const struct AlertEntry *p;
    const struct AlertEntry *end;
    int idx = 1;

    printf("\nDetected Alerts\n");
    printf("--------------------------\n");
    if (hub->queue_count > 0) {
        printf("Note: %d reading(s) still queued; run Option 5 to evaluate them.\n",
               hub->queue_count);
    }
    if (hub->alert_count <= 0 || hub->alerts == NULL) {
        printf("No alerts logged.\n");
        return;
    }

    end = hub->alerts + hub->alert_count;
    for (p = hub->alerts; p < end; p++, idx++) {
        printf("Alert %d: Device %d (%s - %s)\n",
               idx, p->device_id, p->device_name, type_name(p->device_type));
        printf("  Reading  : %s (Expected: %s)\n", p->value_str, p->limit_str);
        printf("  Reason   : %s\n", p->reason);
        printf("  Callback : %s()\n", p->callback_fn);
    }
    printf("Total alert events logged: %d\n", hub->alert_count);
}

void monitoring_summary(struct MonitorHub *hub) {
    int t_tot = hub->range_alerts[TYPE_TEMP] + hub->drift_alerts[TYPE_TEMP];
    int p_tot = hub->range_alerts[TYPE_PRESSURE] + hub->drift_alerts[TYPE_PRESSURE];
    int b_tot = hub->range_alerts[TYPE_BATTERY] + hub->drift_alerts[TYPE_BATTERY];

    printf("\nMonitoring Summary\n");
    printf("--------------------------\n");
    printf("Student ID                : %s\n", STUDENT_ID);
    printf("Registered devices        : %d\n", hub->device_count);
    printf("Total readings processed  : %d\n", hub->processed_total);
    printf("  Normal readings         : %d\n", hub->normal_total);
    printf("  Abnormal readings       : %d (Normal + Abnormal = %d)\n",
           hub->abnormal_total, hub->normal_total + hub->abnormal_total);
    printf("\nAlerts by Device Type (%d total events; one reading can trigger range + drift):\n",
           hub->alert_count);
    printf("  Temperature alerts      : %d (Range: %d, Drift: %d)\n",
           t_tot, hub->range_alerts[TYPE_TEMP], hub->drift_alerts[TYPE_TEMP]);
    printf("  Pressure alerts         : %d (Range: %d, Drift: %d)\n",
           p_tot, hub->range_alerts[TYPE_PRESSURE], hub->drift_alerts[TYPE_PRESSURE]);
    printf("  Battery Voltage alerts  : %d (Range: %d, Drift: %d)\n",
           b_tot, hub->range_alerts[TYPE_BATTERY], hub->drift_alerts[TYPE_BATTERY]);
    printf("\nCustom Callback (sensor_drift_detector):\n");
    printf("  Consecutive checks run  : %d\n", hub->drift_checks);
    printf("  Drift alerts flagged    : %d\n", hub->drift_flags);
    printf("  Max step deltas seen    : %.2f C | %d kPa | %.2f V\n",
           hub->max_dt, hub->max_dp, hub->max_dv);
}

static void free_hub(struct MonitorHub *hub) {
    free(hub->devices);
    hub->devices = NULL;
    free(hub->queue);
    hub->queue = NULL;
    free(hub->alerts);
    hub->alerts = NULL;
}

int main(void) {
    MenuAction menu_actions[7] = {
        register_device,
        display_devices,
        remove_device,
        simulate_readings,
        process_readings,
        display_alerts,
        monitoring_summary
    };

    struct MonitorHub hub;
    int choice;
    int status;

    memset(&hub, 0, sizeof(hub));
    srand((unsigned int)time(NULL));

    printf("Student ID: %s\n", STUDENT_ID);
    printf("Project: Dynamic IoT Event Monitoring and Callback Engine\n");
    printf("Custom Callback: sensor_drift_detector\n\n");

    if (!init_default_fleet(&hub)) {
        fprintf(stderr, "Error: initial device allocation failed.\n");
        return EXIT_FAILURE;
    }
    printf("Initialized %d devices on heap (%lu bytes).\n",
           hub.device_count,
           (unsigned long)((size_t)hub.device_count * sizeof(struct Device)));

    while (1) {
        printf("\nMenu\n");
        printf("1. Register a new device\n");
        printf("2. Display all registered devices\n");
        printf("3. Remove a device by ID\n");
        printf("4. Generate simulated readings\n");
        printf("5. Process device readings through callbacks\n");
        printf("6. Display detected alerts\n");
        printf("7. Generate monitoring summary\n");
        printf("8. Exit\n");

        status = read_int_checked("Choice (1-8): ", &choice);
        if (status == 0) break;
        if (status < 0 || choice < 1 || choice > 8) {
            printf("Invalid choice. Pick 1 to 8.\n");
            continue;
        }
        if (choice == 8) break;

        menu_actions[choice - 1](&hub);
    }

    free_hub(&hub);
    printf("\nFreed devices, queue, and alert records.\n");
    return EXIT_SUCCESS;
}
```

### 2. Sample Output (Device Resizing, 15 Simulated Readings & Callbacks)

```text
Student ID: 1376251039
Project: Dynamic IoT Event Monitoring and Callback Engine
Custom Callback: sensor_drift_detector

Initialized 5 devices on heap (340 bytes).

Menu
1. Register a new device
2. Display all registered devices
3. Remove a device by ID
4. Generate simulated readings
5. Process device readings through callbacks
6. Display detected alerts
7. Generate monitoring summary
8. Exit
Choice (1-8): 2

ID     Device Name               Type              Last Value    Status     
--------------------------------------------------------------------------
201    ServerRoom-Temp-A1        Temperature       N/A           Unprocessed
202    CoolantPipe-Press-B1      Pressure          N/A           Unprocessed
203    SolarNode-Batt-C1         Battery Voltage   N/A           Unprocessed
204    TurbineBay-Temp-A2        Temperature       N/A           Unprocessed
205    BackupUPS-Batt-C2         Battery Voltage   N/A           Unprocessed
Registered devices: 5 | Unprocessed readings in queue: 0

Menu
...
Choice (1-8): 1

Register New Device
Device ID: 201
Duplicate ID 201 rejected. Device already registered.

Menu
...
Choice (1-8): 1

Register New Device
Device ID: 206
Device Name: HydraulicPipe-Press-B2
Sensor Type (1 = Temperature, 2 = Pressure, 3 = Battery Voltage): 2
Registered HydraulicPipe-Press-B2 (ID 206, Pressure). Active devices: 6 (408 bytes).

Menu
...
Choice (1-8): 3

Device ID to remove: 205
Removed BackupUPS-Batt-C2 (ID 205). Active devices: 5 (340 bytes).

Menu
...
Choice (1-8): 4

Simulation Ranges:
  Temperature: -15.0 C .. 68.0 C (safe 0.0 .. 45.0 C)
  Pressure   : 82 kPa .. 142 kPa (safe 95 .. 125 kPa)
  Battery    : 2.85 V .. 4.42 V (safe 3.30 .. 4.20 V)
Readings to generate (10-200, Enter for 12): 15

No.   ID     Device Name             Type              Generated     State         
--------------------------------------------------------------------------------
1     201    ServerRoom-Temp-A1      Temperature       60.47 C       Queued        
2     202    CoolantPipe-Press-B1    Pressure          128 kPa       Queued        
3     203    SolarNode-Batt-C1       Battery Voltage   3.22 V        Queued        
4     204    TurbineBay-Temp-A2      Temperature       3.49 C        Queued        
5     206    HydraulicPipe-Press-B2  Pressure          111 kPa       Queued        
6     206    HydraulicPipe-Press-B2  Pressure          131 kPa       Queued        
7     203    SolarNode-Batt-C1       Battery Voltage   3.94 V        Queued        
8     201    ServerRoom-Temp-A1      Temperature       9.21 C        Queued        
9     206    HydraulicPipe-Press-B2  Pressure          132 kPa       Queued        
10    203    SolarNode-Batt-C1       Battery Voltage   4.34 V        Queued        
11    203    SolarNode-Batt-C1       Battery Voltage   3.08 V        Queued        
12    206    HydraulicPipe-Press-B2  Pressure          112 kPa       Queued        
13    202    CoolantPipe-Press-B1    Pressure          84 kPa        Queued        
14    204    TurbineBay-Temp-A2      Temperature       37.78 C       Queued        
15    203    SolarNode-Batt-C1       Battery Voltage   3.89 V        Queued        
Generated 15 readings (15 queued for Option 5 callback processing).

Menu
...
Choice (1-8): 5

Processing 15 Readings via Callbacks
No.   ID     Device Name             Type              Value       Callback              Result            
-------------------------------------------------------------------------------------------------------
1     201    ServerRoom-Temp-A1      Temperature       60.47 C     temperature_monitor   Range Alert       
2     202    CoolantPipe-Press-B1    Pressure          128 kPa     pressure_monitor      Range Alert       
3     203    SolarNode-Batt-C1       Battery Voltage   3.22 V      battery_monitor       Range Alert       
4     204    TurbineBay-Temp-A2      Temperature       3.49 C      temperature_monitor   Normal            
5     206    HydraulicPipe-Press-B2  Pressure          111 kPa     pressure_monitor      Normal            
6     206    HydraulicPipe-Press-B2  Pressure          131 kPa     pressure_monitor      Range Alert       
7     203    SolarNode-Batt-C1       Battery Voltage   3.94 V      battery_monitor       Drift Alert       
8     201    ServerRoom-Temp-A1      Temperature       9.21 C      temperature_monitor   Drift Alert       
9     206    HydraulicPipe-Press-B2  Pressure          132 kPa     pressure_monitor      Range Alert       
10    203    SolarNode-Batt-C1       Battery Voltage   4.34 V      battery_monitor       Range Alert       
11    203    SolarNode-Batt-C1       Battery Voltage   3.08 V      battery_monitor       Range + Drift Alert
12    206    HydraulicPipe-Press-B2  Pressure          112 kPa     pressure_monitor      Normal            
13    202    CoolantPipe-Press-B1    Pressure          84 kPa      pressure_monitor      Range + Drift Alert
14    204    TurbineBay-Temp-A2      Temperature       37.78 C     temperature_monitor   Drift Alert       
15    203    SolarNode-Batt-C1       Battery Voltage   3.89 V      battery_monitor       Drift Alert       

Menu
...
Choice (1-8): 6

Detected Alerts
--------------------------
Alert 1: Device 201 (ServerRoom-Temp-A1 - Temperature)
  Reading  : 60.47 C (Expected: 0.0 C to 45.0 C)
  Reason   : Temperature exceeded maximum safe limit
  Callback : temperature_monitor()
Alert 2: Device 202 (CoolantPipe-Press-B1 - Pressure)
  Reading  : 128 kPa (Expected: 95 kPa to 125 kPa)
  Reason   : Pressure above maximum operating threshold
  Callback : pressure_monitor()
Alert 3: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 3.22 V (Expected: 3.30 V to 4.20 V)
  Reason   : Battery voltage critically low
  Callback : battery_monitor()
Alert 4: Device 206 (HydraulicPipe-Press-B2 - Pressure)
  Reading  : 131 kPa (Expected: 95 kPa to 125 kPa)
  Reason   : Pressure above maximum operating threshold
  Callback : pressure_monitor()
Alert 5: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 3.94 V (delta 0.72) (Expected: Step change <= 0.65 V)
  Reason   : Abrupt voltage swing from 3.22 V to 3.94 V
  Callback : sensor_drift_detector()
Alert 6: Device 201 (ServerRoom-Temp-A1 - Temperature)
  Reading  : 9.21 C (delta 51.26) (Expected: Step change <= 18.0 C)
  Reason   : Rapid temperature jump from 60.47 C to 9.21 C
  Callback : sensor_drift_detector()
Alert 7: Device 206 (HydraulicPipe-Press-B2 - Pressure)
  Reading  : 132 kPa (Expected: 95 kPa to 125 kPa)
  Reason   : Pressure above maximum operating threshold
  Callback : pressure_monitor()
Alert 8: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 4.34 V (Expected: 3.30 V to 4.20 V)
  Reason   : Battery voltage above safe charge ceiling
  Callback : battery_monitor()
Alert 9: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 3.08 V (Expected: 3.30 V to 4.20 V)
  Reason   : Battery voltage critically low
  Callback : battery_monitor()
Alert 10: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 3.08 V (delta 1.26) (Expected: Step change <= 0.65 V)
  Reason   : Abrupt voltage swing from 4.34 V to 3.08 V
  Callback : sensor_drift_detector()
Alert 11: Device 202 (CoolantPipe-Press-B1 - Pressure)
  Reading  : 84 kPa (Expected: 95 kPa to 125 kPa)
  Reason   : Pressure below minimum operating threshold
  Callback : pressure_monitor()
Alert 12: Device 202 (CoolantPipe-Press-B1 - Pressure)
  Reading  : 84 kPa (delta 44) (Expected: Step change <= 22 kPa)
  Reason   : Sudden pressure shift from 128 kPa to 84 kPa
  Callback : sensor_drift_detector()
Alert 13: Device 204 (TurbineBay-Temp-A2 - Temperature)
  Reading  : 37.78 C (delta 34.29) (Expected: Step change <= 18.0 C)
  Reason   : Rapid temperature jump from 3.49 C to 37.78 C
  Callback : sensor_drift_detector()
Alert 14: Device 203 (SolarNode-Batt-C1 - Battery Voltage)
  Reading  : 3.89 V (delta 0.81) (Expected: Step change <= 0.65 V)
  Reason   : Abrupt voltage swing from 3.08 V to 3.89 V
  Callback : sensor_drift_detector()
Total alert events logged: 14

Menu
...
Choice (1-8): 7

Monitoring Summary
--------------------------
Student ID                : 1376251039
Registered devices        : 5
Total readings processed  : 15
  Normal readings         : 3
  Abnormal readings       : 12 (Normal + Abnormal = 15)

Alerts by Device Type (14 total events; one reading can trigger range + drift):
  Temperature alerts      : 3 (Range: 1, Drift: 2)
  Pressure alerts         : 5 (Range: 4, Drift: 1)
  Battery Voltage alerts  : 6 (Range: 3, Drift: 3)

Custom Callback (sensor_drift_detector):
  Consecutive checks run  : 10
  Drift alerts flagged    : 6
  Max step deltas seen    : 51.26 C | 44 kPa | 1.26 V

Menu
...
Choice (1-8): 8

Freed devices, queue, and alert records.
```

### 3. Callback Architecture & Custom Rule Explanation

- **Tagged Union & Dynamic Device Management:** `struct Device` works like a universal wall socket on a plant floor that holds either a thermometer, a pipe pressure gauge, or a battery meter, never all three at the same time. Placing `float temperature`, `int pressure`, and `float voltage` inside `union readings` lets all three share a single 4-byte slot instead of wasting memory on two unused fields per sensor. Because `float` and `int` occupy the exact same 4 bytes, reading the wrong union member would reinterpret IEEE-754 float bits as a raw integer; every function checks `dev->type` first before touching `readings`. The device array starts with 5 devices on the heap (`340` bytes), grows to 6 devices (`408` bytes) via `realloc()` when `HydraulicPipe-Press-B2` (ID `206`) is registered, and shrinks back to 5 devices (`340` bytes) when `BackupUPS-Batt-C2` (ID `205`) is removed.
- **Simulation Queue & Callback Dispatch (`process_device`):**
  1. **Option 4 (`simulate_readings()`):** Seeds `rand()` once with `srand((unsigned int)time(NULL))` and pushes 10 or more random sensor readings (`15` in the run above) into a `realloc`-backed `struct QueuedReading` queue within each sensor's simulation window (`-15.0 to 68.0 C`, `82 to 142 kPa`, `2.85 to 4.42 V`).
  2. **Option 5 (`process_readings()`):** Walks the queue with pointers, looks up each target device via pointer traversal (`find_device_ptr()`), and invokes `process_device(dev, monitors[dev->type])`. Indexing the function pointer table `monitors[3] = {temperature_monitor, pressure_monitor, battery_monitor}` routes each reading to its own range handler (`0.0 to 45.0 C`, `95 to 125 kPa`, or `3.30 to 4.20 V`) without putting all sensor checks inside one large conditional block.
- **Custom Callback (`sensor_drift_detector`) & Triggering Conditions:** Fixed min/max thresholds only fire after a reading crosses a hard limit. On real hardware, a loose wire or failing cooling fan often shows up earlier as a sudden jump between two consecutive readings even while both values still sit inside the safe range. Before updating `dev->readings`, Option 5 saves the device's previous sample in `dev->prev_readings` (a matching union) and sets `dev->has_prev = 1`. It then calls `process_device(dev, sensor_drift_detector)`, which computes the step change between back-to-back readings for that sensor type:

```text
Temperature Drift : |T_curr - T_prev| > 18.0 C   -> Drift Alert
Pressure Drift    : |P_curr - P_prev| > 22 kPa   -> Drift Alert
Battery Drift     : |V_curr - V_prev| > 0.65 V   -> Drift Alert
```

  When a step change exceeds its limit, `sensor_drift_detector()` sets `dev->status = STATUS_ALERT`, increments `hub->drift_flags` and `hub->drift_alerts[dev->type]`, and appends an entry to the dynamic `hub->alerts` array recording the previous reading, new reading, step delta, threshold, and callback name. Reading 14 (Alert 13) in the sample output shows why this catches faults that range checks miss: `TurbineBay-Temp-A2` (Device `204`) jumped from `3.49 C` to `37.78 C`. Both numbers sit inside the `0.0 to 45.0 C` safe window so `temperature_monitor()` alone would pass it, whereas `sensor_drift_detector()` flags the `34.29 C` jump (`> 18.0 C`) as a **Drift Alert**. In `monitoring_summary()`, `Normal (3) + Abnormal (12) = 15` total readings, while range alerts and drift alerts are itemized separately per sensor type because one steep out-of-range swing (such as Reading 11 on Device `203` dropping from `4.34 V` to `3.08 V`) triggers both callbacks on the same sample.
