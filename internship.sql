PRAGMA foreign_keys = ON;

CREATE TABLE students (
  student_id INTEGER PRIMARY KEY,
  full_name  TEXT NOT NULL,
  email      TEXT NOT NULL UNIQUE,
  college    TEXT
);

CREATE TABLE roles (
  role_id        INTEGER PRIMARY KEY,
  title          TEXT NOT NULL UNIQUE,
  duration_weeks INTEGER NOT NULL CHECK (duration_weeks > 0)
);

CREATE TABLE enrollments (
  enrollment_id INTEGER PRIMARY KEY,
  student_id    INTEGER NOT NULL REFERENCES students(student_id),
  role_id       INTEGER NOT NULL REFERENCES roles(role_id),
  start_date    TEXT NOT NULL,
  status        TEXT NOT NULL DEFAULT 'active'
                CHECK (status IN ('active','completed','dropped')),
  UNIQUE (student_id, role_id),
  UNIQUE (enrollment_id, role_id)
);

CREATE TABLE tasks (
  task_id   INTEGER PRIMARY KEY,
  role_id   INTEGER NOT NULL REFERENCES roles(role_id),
  title     TEXT NOT NULL,
  max_score INTEGER NOT NULL CHECK (max_score > 0),
  UNIQUE (task_id, role_id)
);

-- role_id appears here so a student can only submit tasks from their own role
CREATE TABLE submissions (
  submission_id INTEGER PRIMARY KEY,
  enrollment_id INTEGER NOT NULL,
  task_id       INTEGER NOT NULL,
  role_id       INTEGER NOT NULL,
  attempt_no    INTEGER NOT NULL DEFAULT 1,
  link          TEXT NOT NULL,
  status        TEXT NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending','approved','rejected')),
  score         INTEGER CHECK (score >= 0),
  UNIQUE (enrollment_id, task_id, attempt_no),
  FOREIGN KEY (enrollment_id, role_id) REFERENCES enrollments(enrollment_id, role_id),
  FOREIGN KEY (task_id, role_id) REFERENCES tasks(task_id, role_id)
);

CREATE TABLE certificates (
  certificate_id   INTEGER PRIMARY KEY,
  enrollment_id    INTEGER NOT NULL UNIQUE REFERENCES enrollments(enrollment_id),
  certificate_code TEXT NOT NULL UNIQUE,
  issued_on        TEXT NOT NULL DEFAULT CURRENT_DATE
);

INSERT INTO students VALUES
  (1,'Asha Patil','asha@example.com','Pune College'),
  (2,'Rahul Sharma','rahul@example.com','Mumbai Institute'),
  (3,'Meera Iyer','meera@example.com','Chennai College');

INSERT INTO roles VALUES (1,'Web Development',8), (2,'Data Analytics',6);

INSERT INTO enrollments VALUES
  (1,1,1,'2026-10-01','completed'),
  (2,2,1,'2026-11-01','active'),
  (3,3,2,'2026-11-15','active');

INSERT INTO tasks VALUES
  (1,1,'Build a portfolio page',100),
  (2,1,'Create a REST API',100),
  (3,2,'Clean a sales dataset',50);

INSERT INTO submissions VALUES
  (1,1,1,1,1,'https://example.com/asha/portfolio','approved',92),
  (2,1,2,1,1,'https://example.com/asha/api','approved',85),
  (3,2,1,1,1,'https://example.com/rahul/portfolio','rejected',35),
  (4,2,1,1,2,'https://example.com/rahul/portfolio-v2','pending',NULL),
  (5,3,3,2,1,'https://example.com/meera/sales','approved',44);

INSERT INTO certificates VALUES (1,1,'CERT-2026-0001','2026-12-01');
