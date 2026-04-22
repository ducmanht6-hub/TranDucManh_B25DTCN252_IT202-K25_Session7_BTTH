-- 1. Phân tích điều kiện 1
-- 👉 “Có học viên đông đảo” (so sánh với AVG toàn hệ thống)
-- ✔️ Bước tách nhỏ (Subquery tính trung bình)

-- Giả sử mỗi khóa học có cột student_count

SELECT AVG(total_students)
FROM (
    SELECT instructor_id, SUM(student_count) AS total_students
    FROM Courses
    GROUP BY instructor_id
) AS avg_table;

-- 👉 Ý nghĩa:

-- Tính tổng học viên mỗi giảng viên
-- Sau đó lấy trung bình toàn hệ thống
-- 🔹 2. Phân tích điều kiện 2
-- 👉 “Không có khóa học rating < 3” (Correlated Subquery)

-- NOT EXISTS (
--     SELECT 1
--     FROM Courses c2
--     WHERE c2.instructor_id = i.id
--       AND c2.rating < 3
-- );

-- 👉 Đây là Correlated Subquery

-- Chạy theo từng giảng viên i
-- Chỉ cần tồn tại 1 khóa < 3 sao → loại ngay ❌
-- 🔹 3. Ghép JOIN + GROUP BY (dữ liệu báo cáo)
SELECT 
    i.name AS instructor_name,
    COUNT(c.id) AS total_courses,
    SUM(c.price * c.student_count) AS total_revenue,
    SUM(c.student_count) AS total_students
FROM Instructors i
JOIN Courses c ON i.id = c.instructor_id
GROUP BY i.id, i.name;
-- 🔥 4. “Siêu câu lệnh” hoàn chỉnh
SELECT 
    i.name AS instructor_name,
    COUNT(c.id) AS total_courses,
    SUM(c.price * c.student_count) AS total_revenue
FROM Instructors i
JOIN Courses c 
    ON i.id = c.instructor_id
GROUP BY i.id, i.name

HAVING 
    -- Điều kiện 1: học viên > trung bình hệ thống
    SUM(c.student_count) > (
        SELECT AVG(total_students)
        FROM (
            SELECT instructor_id, SUM(student_count) AS total_students
            FROM Courses
            GROUP BY instructor_id
        ) AS avg_table
    )

    -- Điều kiện 2: không có khóa < 3 sao
    AND NOT EXISTS (
        SELECT 1
        FROM Courses c2
        WHERE c2.instructor_id = i.id
          AND c2.rating < 3
    );