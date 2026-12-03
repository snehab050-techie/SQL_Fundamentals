USE practice_joins;

SELECT * FROM employees;

-- get all employees details

DELIMITER //
CREATE PROCEDURE GetAllEmployees()
BEGIN
	SELECT * FROM employees;
END //
DELIMITER ;

CALL GetAllEmployees();

-- employee_id, name, department_id, salary - for HR
DELIMITER //
CREATE PROCEDURE OnlySomeFeildsToHr()
BEGIN
	SELECT employee_id, name, department_id, salary FROM employees;
END //
DELIMITER ;

CALL OnlySomeFeildsToHr();

CALL practice_joins.GetAllEmployees();

-- IN - find employees by dept_id OR dept_name
DELIMITER //
CREATE PROCEDURE GetEmpByDeptId(IN dept_id INT)
BEGIN
	 SELECT *
     FROM employees
	 WHERE department_id = dept_id;
END //
DELIMITER ;

CALL GetEmpByDeptId(30);

-- OUT - Lets stored procedure return a value to the caller
-- Example - To count employees

DELIMITER //
CREATE PROCEDURE CountEmployees(OUT total_count INT)
BEGIN
	SELECT COUNT(*)
    INTO total_count
	FROM employees;
END //
DELIMITER ;

CALL CountEmployees(@cnt);

SELECT @cnt AS count;

-- INOUT - sp takes an input and returns an updated output to the caller
-- Icrease salary of all employees by 1000

DELIMITER //
CREATE PROCEDURE IncreaseSalary(IN in_salary INT,IN emp_id INT, OUT up_salary INT)
BEGIN
	UPDATE employees
    SET salary = salary + in_salary
    WHERE employee_id = emp_id;
    SELECT salary
    INTO up_salary
    FROM employees
    WHERE employee_id = emp_id;
END //
DELIMITER ;

CALL IncreaseSalary(1000, 101, @new_sal);

SELECT @new_sal AS sal;

-- Conditional statements in SQL

-- IF, ELSEIF, ELSE

-- Example if we want to categorize employees based on salary

DELIMITER //
CREATE PROCEDURE CategorizeEmpOnSalary(IN emp_id INT, OUT salary_category VARCHAR(50))
BEGIN
	DECLARE emp_sal INT;
    SELECT salary
    INTO emp_sal
    FROM employees
    WHERE employee_id = emp_id;
    
    IF emp_sal >= 70000 THEN
		SET salary_category = 'High salary';
    ELSEIF emp_sal >= 40000 THEN
		SET salary_category = 'Medium salary';
    ELSE
		SET salary_category = 'LOW salary';
        END IF;
END //
DELIMITER ;

CALL CategorizeEmpOnSalary(103, @upv);

SELECT @upv;
