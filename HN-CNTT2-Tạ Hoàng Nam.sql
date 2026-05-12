-- Tạo CSDL
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- 1. Bảng students
CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

-- 2. Bảng subjects
CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

-- 3. Bảng grades
CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),

    PRIMARY KEY (student_id, subject_id),

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

-- 4. Bảng grade_log
CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- cau 1 
DELIMITER $$

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END$$

DELIMITER ;

-- cau 2
START TRANSACTION;

-- Thêm sinh viên
INSERT INTO students(student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');

-- Cập nhật học phí nợ
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;

-- cau 3 
DELIMITER $$

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    INSERT INTO grade_log(
        student_id,
        old_score,
        new_score,
        change_date
    )
    VALUES(
        OLD.student_id,
        OLD.score,
        NEW.score,
        NOW()
    );
END$$

DELIMITER ;

-- cau 4
DELIMITER $$

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    START TRANSACTION;

    -- Trừ học phí
    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    -- Kiểm tra logic
    IF (
        SELECT total_debt
        FROM students
        WHERE student_id = 'SV01'
    ) < 0 THEN

        ROLLBACK;

    ELSE

        COMMIT;

    END IF;
END$$

DELIMITER ;

-- cau 5
DELIMITER $$

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sinh vien da qua mon, khong duoc phep sua diem!';
    END IF;
END$$

DELIMITER ;