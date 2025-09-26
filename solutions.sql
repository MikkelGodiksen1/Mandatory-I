-- =========================
-- Tech Company - solutions
-- (tilpasset dit schema)
-- =========================
USE tech_company;

-- ---------------------------------
-- SINGLE TABLE ASSIGNMENTS (1–12)
-- ---------------------------------

-- 1) Employee number for employees named MARTIN
SELECT employee_number
FROM employees
WHERE employee_name = 'MARTIN';

-- 2) Employees with salary > 1500
SELECT *
FROM employees
WHERE salary > 1500;

-- 3) Salesmen earning > 1300
SELECT employee_name
FROM employees
WHERE job_title = 'SALESMAN' AND salary > 1300;

-- 4) Employees that are NOT salesmen
SELECT employee_name
FROM employees
WHERE job_title <> 'SALESMAN';

-- 5) Clerks + salary with 10% deduction
SELECT employee_name,
       salary,
       ROUND(salary * 0.90, 2) AS salary_after_10pct
FROM employees
WHERE job_title = 'CLERK';

-- 6) Employees hired before May 1981
SELECT employee_name
FROM employees
WHERE hire_date < '1981-05-01';

-- 7) Employees sorted by salary (DESC)
SELECT *
FROM employees
ORDER BY salary DESC;

-- 8) Departments sorted by location
SELECT *
FROM departments
ORDER BY office_location;

-- 9) Department located in New York
SELECT department_name
FROM departments
WHERE office_location = 'NEW YORK';

-- 10) Name starts with J and ends with S
SELECT employee_name
FROM employees
WHERE employee_name LIKE 'J%s';

-- 11) Same but must be a MANAGER
SELECT employee_name
FROM employees
WHERE job_title = 'MANAGER'
  AND employee_name LIKE 'J%s';

-- 12) Number of employees in each department
SELECT department_number, COUNT(*) AS number_of_employees
FROM employees
GROUP BY department_number;

-- --------------------------
-- AGGREGATE FUNCTIONS
-- --------------------------

-- 1) Mini “summary dashboard”
-- a) Min/Max/Avg/Sum salary
SELECT MIN(salary) AS min_salary,
       MAX(salary) AS max_salary,
       ROUND(AVG(salary), 2) AS avg_salary,
       SUM(salary) AS total_salary
FROM employees;

-- b) Count salaries between 1000 and 2000
SELECT COUNT(*) AS count_1000_2000
FROM employees
WHERE salary BETWEEN 1000 AND 2000;

-- c) Top 5 highest salaries
SELECT employee_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 5;

-- d) Sum salary by job (desc)
SELECT job_title, SUM(salary) AS total_salary
FROM employees
GROUP BY job_title
ORDER BY total_salary DESC;

-- 2) Number of employees (total)
SELECT COUNT(*) AS total_employees
FROM employees;

-- 3) Sum of all salaries (excluding commission)
SELECT SUM(salary) AS total_salary_excl_commission
FROM employees;

-- 4) Average salary for department 20
SELECT ROUND(AVG(salary), 2) AS avg_salary_dept20
FROM employees
WHERE department_number = 20;

-- 5) Unique job titles
SELECT DISTINCT job_title
FROM employees
ORDER BY job_title;

-- 6) Employees in each department
SELECT department_number, COUNT(*) AS number_of_employees
FROM employees
GROUP BY department_number;

-- 7) Max salary per department (descending)
SELECT department_number, MAX(salary) AS max_salary
FROM employees
GROUP BY department_number
ORDER BY max_salary DESC;

-- 8) Total sum of salary + commission (NULL -> 0)
SELECT SUM(salary + IFNULL(commission, 0)) AS total_comp
FROM employees;

-- --------------------------
-- JOIN ASSIGNMENTS
-- --------------------------

-- 1) INNER JOIN employees ↔ departments (all columns)
SELECT *
FROM employees e
INNER JOIN departments d
  ON e.department_number = d.department_number;

-- 2) Two columns: employee_name, department_name (alphabetically)
SELECT e.employee_name, d.department_name
FROM employees e
JOIN departments d
  ON e.department_number = d.department_number
ORDER BY e.employee_name, d.department_name;

-- 3) LEFT JOIN (find who didn’t show before and why)
SELECT e.employee_name, d.department_name
FROM employees e
LEFT JOIN departments d
  ON e.department_number = d.department_number
ORDER BY e.employee_name;

-- “Missing match” cases (vises som NULL i LEFT JOIN)
SELECT e.employee_name
FROM employees e
LEFT JOIN departments d
  ON e.department_number = d.department_number
WHERE d.department_number IS NULL;

-- 4) Which department is missing and why (INNER JOIN skjuler tomme afdelinger)
SELECT d.department_name, COUNT(e.employee_number) AS headcount
FROM employees e
JOIN departments d
  ON d.department_number = e.department_number
GROUP BY d.department_name;

-- 5) RIGHT JOIN to include departments with zero employees
SELECT d.department_name, COUNT(e.employee_number) AS headcount
FROM employees e
RIGHT JOIN departments d
  ON d.department_number = e.department_number
GROUP BY d.department_name
ORDER BY d.department_name;

-- 6) SCOTT’s self-join: employees with their managers (all cols)
SELECT *
FROM employees employee
JOIN employees manager
  ON employee.manager_id = manager.employee_number
ORDER BY employee.employee_name;

-- 7) Two columns: employee → manager
SELECT e.employee_name AS employee,
       m.employee_name AS manager
FROM employees e
JOIN employees m
  ON e.manager_id = m.employee_number
ORDER BY e.employee_name;

-- 8) Departments with more than 3 employees (HAVING)
SELECT e.department_number,
       COUNT(*) AS number_of_employees
FROM employees e
GROUP BY e.department_number
HAVING COUNT(*) > 3;

-- 9) Salary above company average (subquery)
SELECT employee_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;

-- -------------------------------------
-- JOIN TABLE (MANY-TO-MANY)
-- -------------------------------------

-- 1) Create leaders table + sample data
CREATE TABLE IF NOT EXISTS leaders (
  leader_number INT PRIMARY KEY AUTO_INCREMENT,
  leader_name   VARCHAR(100) NOT NULL
);

INSERT INTO leaders (leader_name) VALUES
  ('ALICE'), ('BOB'), ('CHARLIE');

-- 2) Create employees_leaders (join table)
CREATE TABLE IF NOT EXISTS employees_leaders (
  employee_number INT NOT NULL,
  leader_number   INT NOT NULL,
  PRIMARY KEY (employee_number, leader_number),
  FOREIGN KEY (employee_number) REFERENCES employees(employee_number),
  FOREIGN KEY (leader_number)   REFERENCES leaders(leader_number)
);

-- 3) Example links (kan tilpasses)
INSERT INTO employees_leaders (employee_number, leader_number)
SELECT e.employee_number, l.leader_number
FROM employees e
JOIN leaders l ON l.leader_name = 'ALICE'
WHERE e.job_title = 'CLERK';

INSERT INTO employees_leaders (employee_number, leader_number)
SELECT e.employee_number, l.leader_number
FROM employees e
JOIN leaders l ON l.leader_name = 'BOB'
WHERE e.job_title = 'SALESMAN';

-- 4) Many-to-many resultat
SELECT e.employee_name, l.leader_name
FROM employees e
JOIN employees_leaders el
  ON e.employee_number = el.employee_number
JOIN leaders l
  ON el.leader_number = l.leader_number
ORDER BY l.leader_name, e.employee_name;