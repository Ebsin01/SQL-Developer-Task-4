-- Task 4: Data Modification & Integrity
-- Domain: SQL Developer
-- Dataset: Employees Sample Database (MySQL)
-- NOTE: All operations are done on SANDBOX tables only

--------------------------------------------------
-- Create Sandbox Tables
--------------------------------------------------
CREATE TABLE employee_sandbox AS
SELECT * FROM employees
LIMIT 1000;

--------------------------------------------------
-- 1. INSERT: Add New Employees
--------------------------------------------------
-- Single insert
INSERT INTO employee_sandbox
(emp_no, birth_date, first_name, last_name, gender, hire_date)
VALUES
(500001, '1995-08-14', 'Emma', 'Johnson', 'F', '2023-06-01');

-- Bulk insert
INSERT INTO employee_sandbox
(emp_no, birth_date, first_name, last_name, gender, hire_date)
VALUES
(500002, '1990-11-03', 'Liam', 'Smith', 'M', '2023-06-01'),
(500003, '1988-04-22', 'Olivia', 'Brown', 'F', '2023-06-01');

-- Verify insert
SELECT * FROM employee_sandbox WHERE emp_no >= 500000;

--------------------------------------------------
-- 2. UPDATE: Modify Existing Records
--------------------------------------------------
-- Correct name spelling
UPDATE employee_sandbox
SET first_name = 'Amelia'
WHERE emp_no = 500003;

-- Simulate department transfer (hire_date change)
UPDATE employee_sandbox
SET hire_date = '2023-07-15'
WHERE first_name = 'Georgi'
  AND last_name = 'Facello';

-- Verify update
SELECT * FROM employee_sandbox
WHERE first_name IN ('Amelia','Georgi');

--------------------------------------------------
-- 3. DELETE: Remove Records
--------------------------------------------------
DELETE FROM employee_sandbox
WHERE hire_date = '2023-06-01'
  AND emp_no > 500000;

-- Verify delete
SELECT COUNT(*) FROM employee_sandbox
WHERE emp_no > 500000;

--------------------------------------------------
-- Constraint Enforcement
--------------------------------------------------
-- Primary key violation (expected failure)
INSERT INTO employee_sandbox
VALUES (10001, '1953-09-02', 'John', 'Doe', 'M', '1986-06-26');

--------------------------------------------------
-- Foreign Key Enforcement
--------------------------------------------------
CREATE TABLE salary_sandbox AS
SELECT * FROM salaries
LIMIT 1000;

ALTER TABLE salary_sandbox
ADD PRIMARY KEY (emp_no, from_date);

ALTER TABLE salary_sandbox
ADD CONSTRAINT fk_emp
FOREIGN KEY (emp_no)
REFERENCES employee_sandbox(emp_no);

--------------------------------------------------
-- Transaction Control (ROLLBACK example)
--------------------------------------------------
START TRANSACTION;

UPDATE employee_sandbox
SET first_name = 'Alexander'
WHERE emp_no = 10002;

INSERT INTO salary_sandbox
VALUES (10002, 75000, CURDATE(), '9999-01-01');

ROLLBACK;

--------------------------------------------------
-- Savepoint Example
--------------------------------------------------
START TRANSACTION;

UPDATE employee_sandbox
SET hire_date = '2023-01-01'
WHERE emp_no = 10003;

SAVEPOINT sp1;

DELETE FROM employee_sandbox
WHERE first_name LIKE 'A%';

ROLLBACK TO SAVEPOINT sp1;
COMMIT;

--------------------------------------------------
-- Constraint Management
--------------------------------------------------
ALTER TABLE employee_sandbox
ADD COLUMN email VARCHAR(255);

ALTER TABLE employee_sandbox
ADD CONSTRAINT uc_email UNIQUE (email);

--------------------------------------------------
-- Real-World Scenario: GDPR Data Purge
--------------------------------------------------
CREATE TABLE deletion_audit (
    emp_no INT PRIMARY KEY,
    delete_date DATE
);

START TRANSACTION;

INSERT INTO deletion_audit
SELECT emp_no, CURDATE()
FROM employee_sandbox
WHERE hire_date < '1990-01-01';

DELETE FROM employee_sandbox
WHERE hire_date < '1990-01-01';

COMMIT;
