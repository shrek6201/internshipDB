"""Load students from a CSV file. Safe to re-run: rows are matched on email."""
import csv
import sqlite3
import sys


def load_students(conn, path):
    loaded, rejected = 0, []
    with open(path, newline="", encoding="utf-8-sig") as f, conn:
        reader = csv.DictReader(f)
        missing = {"full_name", "email", "college"} - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f"missing columns: {', '.join(sorted(missing))}")
        for row in reader:
            name = (row["full_name"] or "").strip()
            email = (row["email"] or "").strip().lower()
            college = (row["college"] or "").strip() or None
            if not name or "@" not in email:
                rejected.append((reader.line_num, "missing name or invalid email"))
                continue
            conn.execute(
                """INSERT INTO students (full_name, email, college) VALUES (?, ?, ?)
                   ON CONFLICT(email) DO UPDATE SET
                     full_name = excluded.full_name, college = excluded.college""",
                (name, email, college),
            )
            loaded += 1
    return loaded, rejected


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: python load.py internship.db data/students.csv")
    conn = sqlite3.connect(sys.argv[1])
    loaded, rejected = load_students(conn, sys.argv[2])
    print(f"loaded or updated: {loaded}")
    for line, reason in rejected:
        print(f"rejected line {line}: {reason}")
