"""Issue certificates to students whose tasks are all approved. Safe to re-run."""
import datetime
import sqlite3
import sys

ELIGIBLE = """
SELECT e.enrollment_id, s.full_name
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
WHERE e.status <> 'dropped'
  AND NOT EXISTS (SELECT 1 FROM certificates c WHERE c.enrollment_id = e.enrollment_id)
  AND EXISTS (SELECT 1 FROM tasks t WHERE t.role_id = e.role_id)
  AND NOT EXISTS (
    SELECT 1 FROM tasks t WHERE t.role_id = e.role_id AND NOT EXISTS (
      SELECT 1 FROM submissions x WHERE x.enrollment_id = e.enrollment_id
        AND x.task_id = t.task_id AND x.status = 'approved'))
"""


def issue_certificates(conn):
    issued = []
    year = datetime.date.today().year
    with conn:  # all changes are saved together, or none
        for enrollment_id, name in conn.execute(ELIGIBLE).fetchall():
            code = f"CERT-{year}-{enrollment_id:04d}"
            conn.execute(
                "INSERT INTO certificates (enrollment_id, certificate_code) VALUES (?, ?)",
                (enrollment_id, code))
            conn.execute(
                "UPDATE enrollments SET status = 'completed' WHERE enrollment_id = ?",
                (enrollment_id,))
            issued.append((name, code))
    return issued


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python issue_certificates.py internship.db")
    issued = issue_certificates(sqlite3.connect(sys.argv[1]))
    for name, code in issued:
        print(f"issued {code} to {name}")
    print(f"certificates issued: {len(issued)}")
