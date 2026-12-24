# Internship Platform Database

SQLite database tracking students, roles, tasks, submissions and certificates.

Built as part of a Data Engineering and MLOps internship at NexLevr.

## Features
- Relational schema with keys and constraints
- Re-runnable CSV loader with row validation
- Automatic certificate issuing
- Reporting queries and automated tests

## ER diagram
```mermaid
erDiagram
    STUDENTS ||--o{ ENROLLMENTS : joins
    ROLES ||--o{ ENROLLMENTS : has
    ROLES ||--o{ TASKS : contains
    ENROLLMENTS ||--o{ SUBMISSIONS : makes
    TASKS ||--o{ SUBMISSIONS : receives
    ENROLLMENTS ||--o| CERTIFICATES : earns

    STUDENTS {
        int student_id PK
        text full_name
        text email UK
        text college
    }
    ROLES {
        int role_id PK
        text title UK
        int duration_weeks
    }
    ENROLLMENTS {
        int enrollment_id PK
        int student_id FK
        int role_id FK
        date start_date
        text status
    }
    TASKS {
        int task_id PK
        int role_id FK
        text title
        int max_score
    }
    SUBMISSIONS {
        int submission_id PK
        int enrollment_id FK
        int task_id FK
        int role_id FK
        int attempt_no
        text link
        text status
        int score
    }
    CERTIFICATES {
        int certificate_id PK
        int enrollment_id FK,UK
        text certificate_code UK
        date issued_on
    }
```

## Screenshots
All data shown is made-up sample data.

### Completion rate by role
![Completion rate by role](screenshots/completion_rate_by_role.png)

### Submissions waiting for review
![Submissions waiting for review](screenshots/submissions_awaiting_review.png)

### Certificate eligibility
![Certificate eligibility](screenshots/certificate_eligibility.png)

### Average approved score per task
![Average approved score per task](screenshots/average_approved_score_per_task.png)

### Attempts per student and task
![Attempts per student and task](screenshots/attempts_per_student_and_task.png)

## Run it
Run once to create the database (needs the sqlite3 command line tool and Python 3):

    sqlite3 internship.db ".read internship.sql"
    python load.py internship.db data/students.csv
    sqlite3 -header -column internship.db ".read queries.sql"

Issue certificates: `python issue_certificates.py internship.db`

Tests: `python -m unittest discover -s tests -t .`

## Design decisions
- `enrollments` links students and roles (many-to-many).
- Composite foreign keys stop submissions for another role's task.
- `attempt_no` keeps the history of resubmissions.
- The CSV loader matches on email, so re-running it creates no duplicates.

## Limits
The database does not enforce score against `max_score`. Certificate eligibility is checked by `issue_certificates.py`, not by the database.
