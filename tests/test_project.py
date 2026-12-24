import pathlib
import sqlite3
import unittest

from issue_certificates import issue_certificates
from load import load_students

ROOT = pathlib.Path(__file__).resolve().parent.parent


class ProjectTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript((ROOT / "internship.sql").read_text())

    def tearDown(self):
        self.db.close()

    def count(self):
        return self.db.execute("SELECT COUNT(*) FROM students").fetchone()[0]

    def test_loader_is_rerunnable_and_rejects_bad_rows(self):
        for _ in range(2):
            loaded, rejected = load_students(self.db, ROOT / "data" / "students.csv")
            self.assertEqual((loaded, len(rejected)), (2, 1))
            self.assertEqual(self.count(), 4)

    def test_task_from_another_role_is_blocked(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO submissions (enrollment_id, task_id, role_id, link) "
                "VALUES (3, 1, 2, 'x')")

    def test_certificates_are_issued_once(self):
        issued = issue_certificates(self.db)
        self.assertEqual([name for name, _ in issued], ["Meera Iyer"])
        status = self.db.execute(
            "SELECT status FROM enrollments WHERE enrollment_id = 3").fetchone()[0]
        self.assertEqual(status, "completed")
        self.assertEqual(issue_certificates(self.db), [])

    def test_queries_run(self):
        self.db.executescript((ROOT / "queries.sql").read_text())


if __name__ == "__main__":
    unittest.main()
