-- 1. Completion rate by role
SELECT r.title,
       COUNT(e.enrollment_id) AS enrolled,
       ROUND(100.0 * SUM(e.status = 'completed') / NULLIF(COUNT(e.enrollment_id), 0), 1) AS completion_pct
FROM roles r LEFT JOIN enrollments e ON e.role_id = r.role_id
GROUP BY r.role_id;

-- 2. Submissions waiting for review
SELECT s.full_name, t.title, sub.attempt_no, sub.link
FROM submissions sub
JOIN enrollments e ON e.enrollment_id = sub.enrollment_id
JOIN students s ON s.student_id = e.student_id
JOIN tasks t ON t.task_id = sub.task_id
WHERE sub.status = 'pending';

-- 3. Students who have every task approved (eligible for a certificate)
SELECT s.full_name, r.title, c.certificate_code
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN roles r ON r.role_id = e.role_id
LEFT JOIN certificates c ON c.enrollment_id = e.enrollment_id
WHERE e.status <> 'dropped'
  AND EXISTS (SELECT 1 FROM tasks t WHERE t.role_id = e.role_id)
  AND NOT EXISTS (
    SELECT 1 FROM tasks t WHERE t.role_id = e.role_id AND NOT EXISTS (
      SELECT 1 FROM submissions x WHERE x.enrollment_id = e.enrollment_id
        AND x.task_id = t.task_id AND x.status = 'approved'));

-- 4. Average approved score (%) per task
SELECT t.title, ROUND(AVG(100.0 * sub.score / t.max_score), 1) AS avg_pct
FROM tasks t LEFT JOIN submissions sub ON sub.task_id = t.task_id AND sub.status = 'approved'
GROUP BY t.task_id;

-- 5. Attempts needed per student and task
SELECT s.full_name, t.title, COUNT(*) AS attempts
FROM submissions sub
JOIN enrollments e ON e.enrollment_id = sub.enrollment_id
JOIN students s ON s.student_id = e.student_id
JOIN tasks t ON t.task_id = sub.task_id
GROUP BY e.enrollment_id, t.task_id;
