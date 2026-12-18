-- ============================================================================
-- SMART CLASSROOM MANAGEMENT AND ACADEMIC MONITORING SYSTEM
-- Complete End-to-End Workbench Master Script (Phases 1–4)
-- Author: Sameer Chaudhary | Roll No.: 2510993646 | Section: G-16
-- Target RDBMS: MySQL 8.0.16+ / MySQL Workbench
-- ============================================================================

-- ============================================================================
-- PART 1: DATABASE & SCHEMA DEFINITION (14 BCNF RELATIONS)
-- ============================================================================

DROP DATABASE IF EXISTS Smart_Classroom_DB;
CREATE DATABASE IF NOT EXISTS Smart_Classroom_DB;
USE Smart_Classroom_DB;

CREATE TABLE Department (
    Department_ID   INT          PRIMARY KEY AUTO_INCREMENT,
    Department_Name VARCHAR(100) NOT NULL,
    Department_Code VARCHAR(20)  NOT NULL UNIQUE,
    Office_Location VARCHAR(100),
    Contact_Email   VARCHAR(150) UNIQUE
);

CREATE TABLE Student (
    Student_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    First_Name     VARCHAR(50)  NOT NULL,
    Last_Name      VARCHAR(50)  NOT NULL,
    Email          VARCHAR(150) NOT NULL UNIQUE,
    Phone          VARCHAR(15),
    Date_of_Birth  DATE,
    Admission_Date DATE         NOT NULL,
    Semester       INT          NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Section        VARCHAR(10),
    Student_Status ENUM('Active','Graduated','Suspended','Withdrawn') NOT NULL DEFAULT 'Active',
    Department_ID  INT          NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Faculty (
    Faculty_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    First_Name     VARCHAR(50)  NOT NULL,
    Last_Name      VARCHAR(50)  NOT NULL,
    Email          VARCHAR(150) NOT NULL UNIQUE,
    Phone          VARCHAR(15),
    Designation    VARCHAR(60),
    Joining_Date   DATE,
    Specialization VARCHAR(100),
    Faculty_Status ENUM('Active','On_Leave','Retired','Inactive') NOT NULL DEFAULT 'Active',
    Department_ID  INT          NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Course (
    Course_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    Course_Code   VARCHAR(20)  NOT NULL UNIQUE,
    Course_Name   VARCHAR(100) NOT NULL,
    Credits       INT          NOT NULL CHECK (Credits > 0),
    Semester      INT          NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Course_Type   VARCHAR(30),
    Course_Status ENUM('Active','Inactive','Completed') NOT NULL DEFAULT 'Active',
    Department_ID INT          NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Classroom (
    Classroom_ID  INT         PRIMARY KEY AUTO_INCREMENT,
    Room_Number   VARCHAR(20) NOT NULL,
    Building_Name VARCHAR(80) NOT NULL,
    Floor_Number  INT,
    Capacity      INT         NOT NULL CHECK (Capacity > 0),
    Room_Type     VARCHAR(30),
    Room_Status   ENUM('Available','Occupied','Maintenance','Inactive') NOT NULL DEFAULT 'Available',
    UNIQUE (Building_Name, Room_Number)
);

CREATE TABLE Enrollment (
    Enrollment_ID     INT        PRIMARY KEY AUTO_INCREMENT,
    Student_ID        INT        NOT NULL,
    Course_ID         INT        NOT NULL,
    Enrollment_Date   DATE       NOT NULL,
    Semester          INT        NOT NULL,
    Academic_Year     VARCHAR(9) NOT NULL,
    Enrollment_Status ENUM('Active','Completed','Dropped','Cancelled') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Course_ID)  REFERENCES Course(Course_ID),
    UNIQUE (Student_ID, Course_ID, Semester, Academic_Year)
);

CREATE TABLE Faculty_Course (
    Faculty_ID    INT        NOT NULL,
    Course_ID     INT        NOT NULL,
    Academic_Year VARCHAR(9) NOT NULL,
    Semester      INT        NOT NULL,
    PRIMARY KEY (Faculty_ID, Course_ID, Academic_Year, Semester),
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID),
    FOREIGN KEY (Course_ID)  REFERENCES Course(Course_ID)
);

CREATE TABLE Class_Schedule (
    Schedule_ID     INT         PRIMARY KEY AUTO_INCREMENT,
    Course_ID       INT         NOT NULL,
    Classroom_ID    INT         NOT NULL,
    Day             VARCHAR(10),
    Start_Time      TIME        NOT NULL,
    End_Time        TIME        NOT NULL,
    Class_Date      DATE,
    Schedule_Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (Course_ID)    REFERENCES Course(Course_ID),
    FOREIGN KEY (Classroom_ID) REFERENCES Classroom(Classroom_ID),
    CHECK (End_Time > Start_Time)
);

CREATE TABLE Attendance (
    Attendance_ID     INT  PRIMARY KEY AUTO_INCREMENT,
    Student_ID        INT  NOT NULL,
    Schedule_ID       INT  NOT NULL,
    Attendance_Date   DATE NOT NULL,
    Attendance_Status ENUM('Present','Absent','Late') NOT NULL,
    Recorded_Time     TIME,
    Remarks           VARCHAR(255),
    FOREIGN KEY (Student_ID)  REFERENCES Student(Student_ID),
    FOREIGN KEY (Schedule_ID) REFERENCES Class_Schedule(Schedule_ID),
    UNIQUE (Student_ID, Schedule_ID)
);

CREATE TABLE Assignment (
    Assignment_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    Faculty_ID        INT          NOT NULL,
    Assignment_Title  VARCHAR(150) NOT NULL,
    Description       TEXT,
    Assigned_Date     DATE         NOT NULL,
    Due_Date          DATE         NOT NULL,
    Maximum_Marks     DECIMAL(6,2) NOT NULL CHECK (Maximum_Marks > 0),
    Assignment_Status ENUM('Draft','Published','Closed','Cancelled') NOT NULL DEFAULT 'Draft',
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID),
    CHECK (Due_Date >= Assigned_Date)
);

CREATE TABLE Submission (
    Submission_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    Assignment_ID     INT          NOT NULL,
    Student_ID        INT          NOT NULL,
    Submission_Date   DATE,
    Submission_Time   TIME,
    File_Reference    VARCHAR(255),
    Obtained_Marks    DECIMAL(6,2),
    Submission_Status ENUM('Submitted','Late','Not_Submitted','Resubmission') NOT NULL DEFAULT 'Submitted',
    Faculty_Remarks   VARCHAR(255),
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID),
    FOREIGN KEY (Student_ID)    REFERENCES Student(Student_ID),
    CHECK (Obtained_Marks IS NULL OR Obtained_Marks >= 0),
    UNIQUE (Assignment_ID, Student_ID)
);

CREATE TABLE Examination (
    Exam_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    Course_ID     INT          NOT NULL,
    Exam_Name     VARCHAR(100) NOT NULL,
    Exam_Date     DATE         NOT NULL,
    Start_Time    TIME,
    End_Time      TIME,
    Maximum_Marks DECIMAL(6,2) NOT NULL CHECK (Maximum_Marks > 0),
    Exam_Type     VARCHAR(30),
    Exam_Status   ENUM('Scheduled','Completed','Cancelled','Postponed') NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID),
    CHECK (End_Time IS NULL OR Start_Time IS NULL OR End_Time > Start_Time)
);

CREATE TABLE Result (
    Result_ID      INT          PRIMARY KEY AUTO_INCREMENT,
    Student_ID     INT          NOT NULL,
    Exam_ID        INT          NOT NULL,
    Marks_Obtained DECIMAL(6,2),
    Grade          VARCHAR(5),
    Result_Status  ENUM('Pending','Published','Withheld') NOT NULL DEFAULT 'Pending',
    Published_Date DATE,
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Exam_ID)    REFERENCES Examination(Exam_ID),
    CHECK (Marks_Obtained IS NULL OR Marks_Obtained >= 0),
    UNIQUE (Student_ID, Exam_ID)
);

CREATE TABLE Learning_Resource (
    Resource_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    Faculty_ID      INT          NOT NULL,
    Course_ID       INT          NOT NULL,
    Resource_Title  VARCHAR(150) NOT NULL,
    Resource_Type   VARCHAR(40),
    Upload_Date     DATE         NOT NULL,
    Resource_Link   VARCHAR(255),
    Resource_Status ENUM('Available','Archived','Removed') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID),
    FOREIGN KEY (Course_ID)  REFERENCES Course(Course_ID)
);

-- ============================================================================
-- PART 2: SAMPLE INSERT STATEMENTS (PHASE 3 SEED DATA)
-- ============================================================================

INSERT INTO Department VALUES
(1,'Computer Science and Engineering','CSE','Block A','cse@example.edu');

INSERT INTO Student VALUES
(101,'Aarav','Sharma','aarav@example.edu','9876500101','2007-04-12','2025-08-01',3,'G-16','Active',1),
(102,'Riya','Verma','riya@example.edu','9876500102','2007-09-18','2025-08-01',3,'G-16','Active',1);

INSERT INTO Faculty VALUES
(201,'Neha','Kapoor','neha.kapoor@example.edu','9876500201','Assistant Professor','2021-07-15','DBMS','Active',1);

INSERT INTO Course VALUES
(301,'24CSE209','Database Management Systems',4,3,'Core','Active',1),
(302,'24CSE210','Operating Systems',4,3,'Core','Active',1);

INSERT INTO Classroom VALUES
(401,'A-204','Academic Block A',2,60,'Lecture Hall','Available');

INSERT INTO Enrollment VALUES
(501,101,301,'2026-08-01',3,'2026-2027','Active'),
(502,102,301,'2026-08-01',3,'2026-2027','Active'),
(503,101,302,'2026-08-02',3,'2026-2027','Active');

INSERT INTO Faculty_Course VALUES
(201,301,'2026-2027',3),
(201,302,'2026-2027',3);

INSERT INTO Class_Schedule VALUES
(601,301,401,'Monday','09:00:00','10:00:00','2026-11-23','Scheduled'),
(602,302,401,'Monday','10:15:00','11:15:00','2026-11-23','Scheduled');

INSERT INTO Attendance VALUES
(701,101,601,'2026-11-23','Present','09:02:00','On time'),
(702,102,601,'2026-11-23','Late','09:12:00','Arrived late'),
(703,101,602,'2026-11-23','Present','10:14:00','On time');

INSERT INTO Assignment VALUES
(801,201,'Normalization Worksheet','FD and normal-form practice','2026-11-01','2026-11-25',20.00,'Published');

INSERT INTO Submission VALUES
(901,801,101,'2026-11-20','18:20:00','files/aarav_norm.pdf',18.00,'Submitted','Good work'),
(902,801,102,'2026-11-21','17:10:00','files/riya_norm.pdf',16.50,'Submitted','Revise key analysis');

INSERT INTO Examination VALUES
(1001,301,'DBMS Midterm','2026-11-15','10:00:00','11:30:00',50.00,'Midterm','Completed');

INSERT INTO Result VALUES
(1101,101,1001,44.00,'A','Published','2026-11-18'),
(1102,102,1001,39.00,'B+','Published','2026-11-18');

INSERT INTO Learning_Resource VALUES
(1201,201,301,'Normalization Notes','PDF','2026-11-05','https://example.edu/dbms/normalization.pdf','Available'),
(1202,201,302,'Process Scheduling Slides','PPT','2026-11-06','https://example.edu/os/scheduling.pptx','Available');

-- ============================================================================
-- PART 3: PHASE 3 JOIN QUERIES & INTEGRITY CHECKS
-- ============================================================================

SELECT s.Student_ID, CONCAT(s.First_Name,' ',s.Last_Name) AS Student,
       d.Department_Name, c.Course_Name, e.Semester, e.Academic_Year
FROM Student s
JOIN Department d ON s.Department_ID=d.Department_ID
JOIN Enrollment e ON s.Student_ID=e.Student_ID
JOIN Course c ON e.Course_ID=c.Course_ID
ORDER BY s.Student_ID, c.Course_ID;

SELECT cs.Schedule_ID, c.Course_Name, cs.Day, cs.Start_Time, cs.End_Time,
       cl.Building_Name, cl.Room_Number
FROM Class_Schedule cs
JOIN Course c ON cs.Course_ID=c.Course_ID
JOIN Classroom cl ON cs.Classroom_ID=cl.Classroom_ID
ORDER BY cs.Schedule_ID;

SELECT a.Assignment_Title, s.First_Name, s.Last_Name, sub.Submission_Status,
       sub.Obtained_Marks, a.Maximum_Marks
FROM Submission sub
JOIN Assignment a ON sub.Assignment_ID=a.Assignment_ID
JOIN Student s ON sub.Student_ID=s.Student_ID
ORDER BY sub.Submission_ID;

SELECT s.Student_ID, s.First_Name, e.Exam_Name, r.Marks_Obtained, r.Grade, r.Result_Status
FROM Result r
JOIN Student s ON r.Student_ID=s.Student_ID
JOIN Examination e ON r.Exam_ID=e.Exam_ID
ORDER BY s.Student_ID;

SELECT f.First_Name, f.Last_Name, c.Course_Name, fc.Academic_Year, fc.Semester, lr.Resource_Title
FROM Faculty_Course fc
JOIN Faculty f ON fc.Faculty_ID=f.Faculty_ID
JOIN Course c ON fc.Course_ID=c.Course_ID
LEFT JOIN Learning_Resource lr ON lr.Faculty_ID=f.Faculty_ID AND lr.Course_ID=c.Course_ID
ORDER BY c.Course_ID;

SELECT COUNT(*) AS Orphan_Enrollments
FROM Enrollment e
LEFT JOIN Student s ON e.Student_ID=s.Student_ID
LEFT JOIN Course c ON e.Course_ID=c.Course_ID
WHERE s.Student_ID IS NULL OR c.Course_ID IS NULL;

SELECT sub.Submission_ID, sub.Obtained_Marks, a.Maximum_Marks
FROM Submission sub
JOIN Assignment a ON sub.Assignment_ID=a.Assignment_ID
WHERE sub.Obtained_Marks > a.Maximum_Marks;

-- ============================================================================
-- PART 4: PHASE 4 STORED PROGRAMS (2 CURSORS, 2 PROCEDURES, 2 FUNCTIONS, 2 TRIGGERS)
-- ============================================================================

-- Cursor 1: Student Attendance Report
DROP PROCEDURE IF EXISTS sp_student_attendance_report;
DELIMITER $$
CREATE PROCEDURE sp_student_attendance_report()
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Cursor_Open INT DEFAULT 0;
    DECLARE v_Student_ID INT;
    DECLARE v_Student_Name VARCHAR(101);
    DECLARE v_Total_Classes INT;
    DECLARE v_Attended INT;
    DECLARE v_Percentage DECIMAL(5,2);
    DECLARE v_Status VARCHAR(20);

    DECLARE attendance_cursor CURSOR FOR
        SELECT s.Student_ID,
               CONCAT(s.First_Name, ' ', s.Last_Name),
               COUNT(a.Attendance_ID),
               COALESCE(SUM(a.Attendance_Status IN ('Present','Late')), 0)
        FROM Student s
        LEFT JOIN Attendance a ON s.Student_ID = a.Student_ID
        WHERE s.Student_Status = 'Active'
        GROUP BY s.Student_ID, s.First_Name, s.Last_Name
        ORDER BY s.Student_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_Cursor_Open = 1 THEN CLOSE attendance_cursor; END IF;
        DROP TEMPORARY TABLE IF EXISTS Attendance_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Attendance_Report;
    CREATE TEMPORARY TABLE Attendance_Report (
        Student_ID INT, Student_Name VARCHAR(101),
        Total_Classes INT, Classes_Attended INT,
        Attendance_Percent DECIMAL(5,2), Attendance_Status VARCHAR(20)
    );

    OPEN attendance_cursor;
    SET v_Cursor_Open = 1;
    attendance_loop: LOOP
        FETCH attendance_cursor INTO v_Student_ID, v_Student_Name,
                                     v_Total_Classes, v_Attended;
        IF v_Done = 1 THEN LEAVE attendance_loop; END IF;

        IF v_Total_Classes = 0 THEN
            SET v_Percentage = NULL;
            SET v_Status = 'No Records';
        ELSE
            SET v_Percentage = (v_Attended * 100) / v_Total_Classes;
            IF v_Percentage < 75 THEN SET v_Status = 'Shortage';
            ELSE SET v_Status = 'Satisfactory';
            END IF;
        END IF;

        INSERT INTO Attendance_Report
        VALUES (v_Student_ID, v_Student_Name, v_Total_Classes,
                v_Attended, v_Percentage, v_Status);
    END LOOP;
    CLOSE attendance_cursor;
    SET v_Cursor_Open = 0;

    SELECT * FROM Attendance_Report;
    DROP TEMPORARY TABLE Attendance_Report;
END $$
DELIMITER ;

-- Cursor 2: Examination Result Summary
DROP PROCEDURE IF EXISTS sp_exam_result_summary;
DELIMITER $$
CREATE PROCEDURE sp_exam_result_summary()
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Cursor_Open INT DEFAULT 0;
    DECLARE v_Exam_ID INT;
    DECLARE v_Exam_Name VARCHAR(100);
    DECLARE v_Course_Name VARCHAR(100);
    DECLARE v_Max_Marks DECIMAL(6,2);
    DECLARE v_Result_Count INT;
    DECLARE v_Avg_Marks DECIMAL(6,2);
    DECLARE v_Highest DECIMAL(6,2);
    DECLARE v_Passed INT;
    DECLARE v_Pass_Percent DECIMAL(5,2);
    DECLARE v_Remark VARCHAR(20);

    DECLARE exam_cursor CURSOR FOR
        SELECT e.Exam_ID, e.Exam_Name, c.Course_Name, e.Maximum_Marks,
               COUNT(r.Marks_Obtained),
               COALESCE(ROUND(AVG(r.Marks_Obtained), 2), 0),
               COALESCE(MAX(r.Marks_Obtained), 0),
               COALESCE(SUM(r.Marks_Obtained >= e.Maximum_Marks * 0.40), 0)
        FROM Examination e
        JOIN Course c ON e.Course_ID = c.Course_ID
        LEFT JOIN Result r ON r.Exam_ID = e.Exam_ID
        GROUP BY e.Exam_ID, e.Exam_Name, c.Course_Name, e.Maximum_Marks
        ORDER BY e.Exam_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_Cursor_Open = 1 THEN CLOSE exam_cursor; END IF;
        DROP TEMPORARY TABLE IF EXISTS Exam_Summary_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Exam_Summary_Report;
    CREATE TEMPORARY TABLE Exam_Summary_Report (
        Exam_ID INT, Exam_Name VARCHAR(100), Course_Name VARCHAR(100),
        Maximum_Marks DECIMAL(6,2), Results_Entered INT,
        Average_Marks DECIMAL(6,2), Highest_Marks DECIMAL(6,2),
        Students_Passed INT, Pass_Percent DECIMAL(5,2), Remark VARCHAR(20)
    );

    OPEN exam_cursor;
    SET v_Cursor_Open = 1;
    exam_loop: LOOP
        FETCH exam_cursor INTO v_Exam_ID, v_Exam_Name, v_Course_Name,
                               v_Max_Marks, v_Result_Count, v_Avg_Marks,
                               v_Highest, v_Passed;
        IF v_Done = 1 THEN LEAVE exam_loop; END IF;

        IF v_Result_Count = 0 THEN
            SET v_Pass_Percent = 0;
            SET v_Remark = 'No Results';
        ELSE
            SET v_Pass_Percent = (v_Passed * 100) / v_Result_Count;
            IF v_Pass_Percent >= 75 THEN SET v_Remark = 'Good';
            ELSEIF v_Pass_Percent >= 50 THEN SET v_Remark = 'Average';
            ELSE SET v_Remark = 'Needs Attention';
            END IF;
        END IF;

        INSERT INTO Exam_Summary_Report
        VALUES (v_Exam_ID, v_Exam_Name, v_Course_Name, v_Max_Marks,
                v_Result_Count, v_Avg_Marks, v_Highest, v_Passed,
                v_Pass_Percent, v_Remark);
    END LOOP;
    CLOSE exam_cursor;
    SET v_Cursor_Open = 0;

    SELECT * FROM Exam_Summary_Report;
    DROP TEMPORARY TABLE Exam_Summary_Report;
END $$
DELIMITER ;

-- Stored Procedure 1: Enrol Student in Course
DROP PROCEDURE IF EXISTS sp_enroll_student;
DELIMITER $$
CREATE PROCEDURE sp_enroll_student(
    IN  p_Student_ID    INT,
    IN  p_Course_ID     INT,
    IN  p_Semester      INT,
    IN  p_Academic_Year VARCHAR(9),
    OUT p_Enrollment_ID INT
)
BEGIN
    DECLARE v_Student_Count INT DEFAULT 0;
    DECLARE v_Course_Count INT DEFAULT 0;
    DECLARE v_Existing INT DEFAULT 0;
    DECLARE v_Student_Status VARCHAR(20);
    DECLARE v_Course_Status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_Enrollment_ID = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_Student_Count FROM Student WHERE Student_ID = p_Student_ID;
    IF v_Student_Count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT Student_Status INTO v_Student_Status FROM Student WHERE Student_ID = p_Student_ID;
    IF v_Student_Status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only an Active student can be enrolled.';
    END IF;

    SELECT COUNT(*) INTO v_Course_Count FROM Course WHERE Course_ID = p_Course_ID;
    IF v_Course_Count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Course does not exist.';
    END IF;

    SELECT Course_Status INTO v_Course_Status FROM Course WHERE Course_ID = p_Course_ID;
    IF v_Course_Status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Course is not Active.';
    END IF;

    IF p_Semester IS NULL OR p_Semester NOT BETWEEN 1 AND 8 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Semester must be between 1 and 8.';
    END IF;

    IF p_Academic_Year IS NULL OR p_Academic_Year = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Academic year is required.';
    END IF;

    SELECT COUNT(*) INTO v_Existing
    FROM Enrollment
    WHERE Student_ID = p_Student_ID AND Course_ID = p_Course_ID
      AND Semester = p_Semester AND Academic_Year = p_Academic_Year;
    IF v_Existing > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student is already enrolled in this course.';
    END IF;

    INSERT INTO Enrollment (Student_ID, Course_ID, Enrollment_Date, Semester, Academic_Year, Enrollment_Status)
    VALUES (p_Student_ID, p_Course_ID, CURDATE(), p_Semester, p_Academic_Year, 'Active');

    SET p_Enrollment_ID = LAST_INSERT_ID();
    COMMIT;

    SELECT p_Enrollment_ID AS Enrollment_ID, p_Student_ID AS Student_ID,
           p_Course_ID AS Course_ID, CURDATE() AS Enrollment_Date,
           'Student enrolled successfully.' AS Message;
END $$
DELIMITER ;

-- Stored Procedure 2: Record Student Attendance
DROP PROCEDURE IF EXISTS sp_record_attendance;
DELIMITER $$
CREATE PROCEDURE sp_record_attendance(
    IN  p_Student_ID    INT,
    IN  p_Schedule_ID   INT,
    IN  p_Status        VARCHAR(10),
    IN  p_Remarks       VARCHAR(255),
    OUT p_Attendance_ID INT
)
BEGIN
    DECLARE v_Student_Count INT DEFAULT 0;
    DECLARE v_Schedule_Count INT DEFAULT 0;
    DECLARE v_Enrolled INT DEFAULT 0;
    DECLARE v_Existing INT DEFAULT 0;
    DECLARE v_Schedule_Status VARCHAR(20);
    DECLARE v_Class_Date DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_Attendance_ID = NULL;
    START TRANSACTION;

    IF p_Status IS NULL OR p_Status NOT IN ('Present','Absent','Late') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status must be Present, Absent or Late.';
    END IF;

    SELECT COUNT(*) INTO v_Student_Count FROM Student WHERE Student_ID = p_Student_ID;
    IF v_Student_Count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_Schedule_Count FROM Class_Schedule WHERE Schedule_ID = p_Schedule_ID;
    IF v_Schedule_Count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Class schedule does not exist.';
    END IF;

    SELECT Schedule_Status, Class_Date INTO v_Schedule_Status, v_Class_Date
    FROM Class_Schedule WHERE Schedule_ID = p_Schedule_ID;
    IF v_Schedule_Status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance cannot be recorded for a cancelled class.';
    END IF;

    SELECT COUNT(*) INTO v_Enrolled
    FROM Enrollment e
    JOIN Class_Schedule cs ON e.Course_ID = cs.Course_ID
    WHERE e.Student_ID = p_Student_ID AND cs.Schedule_ID = p_Schedule_ID
      AND e.Enrollment_Status = 'Active';
    IF v_Enrolled = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student is not actively enrolled in this course.';
    END IF;

    SELECT COUNT(*) INTO v_Existing
    FROM Attendance WHERE Student_ID = p_Student_ID AND Schedule_ID = p_Schedule_ID;
    IF v_Existing > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance is already recorded for this class.';
    END IF;

    INSERT INTO Attendance (Student_ID, Schedule_ID, Attendance_Date, Attendance_Status, Recorded_Time, Remarks)
    VALUES (p_Student_ID, p_Schedule_ID, COALESCE(v_Class_Date, CURDATE()), p_Status, CURTIME(), p_Remarks);

    SET p_Attendance_ID = LAST_INSERT_ID();
    COMMIT;

    SELECT p_Attendance_ID AS Attendance_ID, p_Student_ID AS Student_ID,
           p_Schedule_ID AS Schedule_ID, p_Status AS Attendance_Status,
           'Attendance recorded successfully.' AS Message;
END $$
DELIMITER ;

-- Function 1: Calculate Attendance Percentage
DROP FUNCTION IF EXISTS fn_attendance_percentage;
DELIMITER $$
CREATE FUNCTION fn_attendance_percentage( p_Student_ID INT, p_Course_ID INT )
RETURNS DECIMAL(5,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_Total INT DEFAULT 0;
    DECLARE v_Attended INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    SELECT COUNT(*), COALESCE(SUM(a.Attendance_Status IN ('Present','Late')), 0)
    INTO v_Total, v_Attended
    FROM Attendance a
    JOIN Class_Schedule cs ON a.Schedule_ID = cs.Schedule_ID
    WHERE a.Student_ID = p_Student_ID AND cs.Course_ID = p_Course_ID;

    IF v_Total = 0 THEN RETURN NULL; END IF;
    RETURN ROUND((v_Attended * 100) / v_Total, 2);
END $$
DELIMITER ;

-- Function 2: Calculate Grade from Marks
DROP FUNCTION IF EXISTS fn_get_grade;
DELIMITER $$
CREATE FUNCTION fn_get_grade( p_Marks DECIMAL(6,2), p_Max_Marks DECIMAL(6,2) )
RETURNS VARCHAR(5)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_Percent DECIMAL(6,2);
    IF p_Marks IS NULL OR p_Max_Marks IS NULL OR p_Max_Marks <= 0 OR p_Marks < 0 OR p_Marks > p_Max_Marks THEN
        RETURN NULL;
    END IF;

    SET v_Percent = (p_Marks * 100) / p_Max_Marks;
    IF v_Percent >= 90 THEN RETURN 'A+';
    ELSEIF v_Percent >= 80 THEN RETURN 'A';
    ELSEIF v_Percent >= 70 THEN RETURN 'B+';
    ELSEIF v_Percent >= 60 THEN RETURN 'B';
    ELSEIF v_Percent >= 50 THEN RETURN 'C';
    ELSEIF v_Percent >= 40 THEN RETURN 'D';
    END IF;
    RETURN 'F';
END $$
DELIMITER ;

-- Trigger 1: Validate Attendance Entry
DROP TRIGGER IF EXISTS trg_validate_attendance;
DELIMITER $$
CREATE TRIGGER trg_validate_attendance
BEFORE INSERT ON Attendance
FOR EACH ROW
BEGIN
    DECLARE v_Schedule_Count INT DEFAULT 0;
    DECLARE v_Schedule_Status VARCHAR(20);

    SELECT COUNT(*) INTO v_Schedule_Count FROM Class_Schedule WHERE Schedule_ID = NEW.Schedule_ID;
    IF v_Schedule_Count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Class schedule does not exist.';
    END IF;

    SELECT Schedule_Status INTO v_Schedule_Status FROM Class_Schedule WHERE Schedule_ID = NEW.Schedule_ID;
    IF v_Schedule_Status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance cannot be recorded for a cancelled class.';
    END IF;

    IF NEW.Recorded_Time IS NULL THEN
        SET NEW.Recorded_Time = CURTIME();
    END IF;
END $$
DELIMITER ;

-- Trigger 2: Validate and Prepare Result Update
DROP TRIGGER IF EXISTS trg_validate_result_update;
DELIMITER $$
CREATE TRIGGER trg_validate_result_update
BEFORE UPDATE ON Result
FOR EACH ROW
BEGIN
    DECLARE v_Max_Marks DECIMAL(6,2);
    SELECT Maximum_Marks INTO v_Max_Marks FROM Examination WHERE Exam_ID = NEW.Exam_ID;

    IF NEW.Marks_Obtained IS NOT NULL AND NEW.Marks_Obtained > v_Max_Marks THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Marks obtained cannot be more than the maximum marks.';
    END IF;

    IF OLD.Result_Status = 'Published' AND NOT (NEW.Marks_Obtained <=> OLD.Marks_Obtained) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Marks of a published result cannot be changed.';
    END IF;

    IF NEW.Marks_Obtained IS NOT NULL AND NOT (NEW.Marks_Obtained <=> OLD.Marks_Obtained) THEN
        SET NEW.Grade = fn_get_grade(NEW.Marks_Obtained, v_Max_Marks);
    END IF;

    IF NEW.Result_Status = 'Published' AND OLD.Result_Status <> 'Published' AND NEW.Published_Date IS NULL THEN
        SET NEW.Published_Date = CURDATE();
    END IF;
END $$
DELIMITER ;

-- ============================================================================
-- PART 5: PHASE 4 EXECUTION DEMONSTRATIONS & FINAL VERIFICATION
-- ============================================================================

CALL sp_student_attendance_report();
CALL sp_exam_result_summary();

SELECT s.Student_ID, CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
       c.Course_Name,
       fn_attendance_percentage(s.Student_ID, c.Course_ID) AS Attendance_Percent
FROM Enrollment e
JOIN Student s ON e.Student_ID = s.Student_ID
JOIN Course c ON e.Course_ID = c.Course_ID
ORDER BY s.Student_ID, c.Course_ID;

SELECT r.Result_ID, s.First_Name, r.Marks_Obtained, e.Maximum_Marks,
       r.Grade AS Stored_Grade,
       fn_get_grade(r.Marks_Obtained, e.Maximum_Marks) AS Calculated_Grade
FROM Result r
JOIN Student s ON r.Student_ID = s.Student_ID
JOIN Examination e ON r.Exam_ID = e.Exam_ID
ORDER BY r.Result_ID;

START TRANSACTION;
INSERT INTO Attendance (Student_ID, Schedule_ID, Attendance_Date, Attendance_Status)
VALUES (102, 602, '2026-11-23', 'Present');
SELECT Attendance_ID, Student_ID, Schedule_ID, Recorded_Time
FROM Attendance WHERE Student_ID = 102 AND Schedule_ID = 602;
ROLLBACK;

START TRANSACTION;
UPDATE Result SET Result_Status = 'Pending', Published_Date = NULL WHERE Result_ID = 1102;
UPDATE Result SET Marks_Obtained = 42 WHERE Result_ID = 1102;
UPDATE Result SET Result_Status = 'Published' WHERE Result_ID = 1102;
SELECT Result_ID, Marks_Obtained, Grade, Result_Status, Published_Date
FROM Result WHERE Result_ID = 1102;
ROLLBACK;

CALL sp_enroll_student(102, 302, 3, '2026-2027', @new_enrollment_id);
SELECT @new_enrollment_id AS New_Enrollment_ID;

CALL sp_record_attendance(102, 602, 'Present', 'Recorded by procedure', @new_attendance_id);
SELECT @new_attendance_id AS New_Attendance_ID;

SHOW PROCEDURE STATUS WHERE Db = 'Smart_Classroom_DB';
SHOW FUNCTION STATUS WHERE Db = 'Smart_Classroom_DB';
SHOW TRIGGERS;
