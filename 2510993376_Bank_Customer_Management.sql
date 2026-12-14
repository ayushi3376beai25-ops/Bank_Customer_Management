
CREATE DATABASE IF NOT EXISTS bank_customer_management;
USE bank_customer_management;


DROP TRIGGER   IF EXISTS trg_validate_bank_transaction;
DROP TRIGGER   IF EXISTS trg_limit_account_holders;
DROP PROCEDURE IF EXISTS sp_generate_account_activity_report;
DROP PROCEDURE IF EXISTS sp_generate_pending_loan_report;
DROP PROCEDURE IF EXISTS sp_add_bank_transaction;
DROP PROCEDURE IF EXISTS sp_approve_loan;
DROP FUNCTION  IF EXISTS fn_customer_age;
DROP FUNCTION  IF EXISTS fn_fd_maturity_amount;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Account_Activity_Report;
DROP TABLE IF EXISTS Pending_Loan_Report;
DROP TABLE IF EXISTS Customer_Locker;
DROP TABLE IF EXISTS Locker;
DROP TABLE IF EXISTS Fixed_Deposit;
DROP TABLE IF EXISTS Nominee;
DROP TABLE IF EXISTS Cheque;
DROP TABLE IF EXISTS Card;
DROP TABLE IF EXISTS Loan;
DROP TABLE IF EXISTS Bank_Transaction;
DROP TABLE IF EXISTS Beneficiary;
DROP TABLE IF EXISTS Customer_Account;
DROP TABLE IF EXISTS Account;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Customer_Phone;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Branch;
SET FOREIGN_KEY_CHECKS = 1;




CREATE TABLE Branch (
    Branch_Code   VARCHAR(10)  PRIMARY KEY,
    Branch_Name   VARCHAR(100) NOT NULL,
    Address_Line1 VARCHAR(120) NOT NULL,
    Address_Line2 VARCHAR(120),
    City          VARCHAR(60)  NOT NULL,
    State         VARCHAR(60)  NOT NULL,
    Postal_Code   VARCHAR(12),
    IFSC_Code     CHAR(11)     NOT NULL UNIQUE,
    Contact_No    VARCHAR(20)
);

CREATE TABLE Customer (
    Customer_ID   BIGINT       PRIMARY KEY,
    First_Name    VARCHAR(60)  NOT NULL,
    Middle_Name   VARCHAR(60),
    Last_Name     VARCHAR(60)  NOT NULL,
    Address_Line1 VARCHAR(120) NOT NULL,
    Address_Line2 VARCHAR(120),
    City          VARCHAR(60)  NOT NULL,
    State         VARCHAR(60)  NOT NULL,
    Postal_Code   VARCHAR(12),
    DOB           DATE         NOT NULL,
    Email         VARCHAR(254),
    PAN_No        CHAR(10)     UNIQUE,
    Aadhar_No     CHAR(12)     UNIQUE,
    Customer_Type VARCHAR(12)  NOT NULL,
    CHECK (Customer_Type IN ('Individual','Corporate'))
);

CREATE TABLE Customer_Phone (
    Customer_ID BIGINT      NOT NULL,
    Phone_No    VARCHAR(20) NOT NULL,
    PRIMARY KEY (Customer_ID, Phone_No),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE
);

CREATE TABLE Employee (
    Employee_ID     BIGINT        PRIMARY KEY,
    First_Name      VARCHAR(60)   NOT NULL,
    Middle_Name     VARCHAR(60),
    Last_Name       VARCHAR(60)   NOT NULL,
    Designation     VARCHAR(60)   NOT NULL,
    Date_of_Joining DATE          NOT NULL,
    Salary          DECIMAL(12,2) NOT NULL CHECK (Salary >= 0),
    Phone_No        VARCHAR(20),
    Branch_Code     VARCHAR(10)   NOT NULL,
    FOREIGN KEY (Branch_Code) REFERENCES Branch(Branch_Code)
);

CREATE TABLE Account (
    Account_No           VARCHAR(20)   PRIMARY KEY,
    Account_Type         VARCHAR(12)   NOT NULL,
    Opening_Date         DATE          NOT NULL,
    Status               VARCHAR(10)   NOT NULL,
    Min_Balance_Required DECIMAL(12,2) NOT NULL DEFAULT 1000,
    Branch_Code          VARCHAR(10)   NOT NULL,
    CHECK (Account_Type IN ('Savings','Current')),
    CHECK (Status IN ('Active','Dormant','Closed')),
    CHECK (Min_Balance_Required >= 0),
    FOREIGN KEY (Branch_Code) REFERENCES Branch(Branch_Code)
);

CREATE TABLE Customer_Account (
    Customer_ID BIGINT      NOT NULL,
    Account_No  VARCHAR(20) NOT NULL,
    Role        VARCHAR(20) NOT NULL,
    Date_Added  DATE        NOT NULL,
    PRIMARY KEY (Customer_ID, Account_No),
    CHECK (Role IN ('Primary','Joint')),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Account_No)  REFERENCES Account(Account_No) ON DELETE CASCADE
);

CREATE TABLE Beneficiary (
    Beneficiary_ID            BIGINT       PRIMARY KEY,
    Beneficiary_Name          VARCHAR(120) NOT NULL,
    Bank_Name                 VARCHAR(100) NOT NULL,
    Account_No_of_Beneficiary VARCHAR(34)  NOT NULL,
    IFSC_Code                 CHAR(11)     NOT NULL,
    Nickname                  VARCHAR(50),
    UNIQUE (Account_No_of_Beneficiary, IFSC_Code)
);

CREATE TABLE Bank_Transaction (
    Transaction_ID   BIGINT        PRIMARY KEY,
    Transaction_Type VARCHAR(10)   NOT NULL,
    Amount           DECIMAL(14,2) NOT NULL,
    Date_Time        DATETIME      NOT NULL,
    Mode             VARCHAR(10)   NOT NULL,
    Account_No       VARCHAR(20)   NOT NULL,
    Beneficiary_ID   BIGINT,
    CHECK (Transaction_Type IN ('Credit','Debit','Transfer')),
    CHECK (Amount > 0),
    CHECK (Mode IN ('Cash','Cheque','Online')),
    FOREIGN KEY (Account_No)     REFERENCES Account(Account_No),
    FOREIGN KEY (Beneficiary_ID) REFERENCES Beneficiary(Beneficiary_ID)
);

CREATE TABLE Loan (
    Loan_ID               BIGINT        PRIMARY KEY,
    Loan_Type             VARCHAR(40)   NOT NULL,
    Principal_Amount      DECIMAL(14,2) NOT NULL CHECK (Principal_Amount > 0),
    Interest_Rate         DECIMAL(5,2)  NOT NULL CHECK (Interest_Rate >= 0),
    Tenure_Months         SMALLINT      NOT NULL CHECK (Tenure_Months > 0),
    Status                VARCHAR(10)   NOT NULL,
    Customer_ID           BIGINT        NOT NULL,
    Approving_Employee_ID BIGINT        NOT NULL,
    Approval_Date         DATE,
    CHECK (Status IN ('Pending','Approved','Rejected','Closed')),
    FOREIGN KEY (Customer_ID)           REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Approving_Employee_ID) REFERENCES Employee(Employee_ID)
);

CREATE TABLE Card (
    Card_No     VARCHAR(24) PRIMARY KEY,
    Card_Type   VARCHAR(10) NOT NULL,
    Expiry_Date DATE        NOT NULL,
    CVV         CHAR(3)     NOT NULL,
    Issue_Date  DATE        NOT NULL,
    Account_No  VARCHAR(20) NOT NULL UNIQUE,
    CHECK (Card_Type IN ('Debit','Credit')),
    FOREIGN KEY (Account_No) REFERENCES Account(Account_No)
);

CREATE TABLE Cheque (
    Cheque_No  VARCHAR(30)   PRIMARY KEY,
    Amount     DECIMAL(14,2) CHECK (Amount > 0),
    Issue_Date DATE          NOT NULL,
    Status     VARCHAR(10)   NOT NULL,
    Payee_Name VARCHAR(120)  NOT NULL,
    Account_No VARCHAR(20)   NOT NULL,
    CHECK (Status IN ('Pending','Cleared','Bounced')),
    FOREIGN KEY (Account_No) REFERENCES Account(Account_No)
);


CREATE TABLE Nominee (
    Account_No               VARCHAR(20)  NOT NULL,
    Nominee_Name             VARCHAR(120) NOT NULL,
    Relationship_with_Holder VARCHAR(40)  NOT NULL,
    Percentage_Share         DECIMAL(5,2) NOT NULL,
    DOB                      DATE,
    PRIMARY KEY (Account_No, Nominee_Name),
    CHECK (Percentage_Share > 0 AND Percentage_Share <= 100),
    FOREIGN KEY (Account_No) REFERENCES Account(Account_No) ON DELETE CASCADE
);

CREATE TABLE Fixed_Deposit (
    FD_ID            BIGINT        PRIMARY KEY,
    Principal_Amount DECIMAL(14,2) NOT NULL CHECK (Principal_Amount > 0),
    Tenure_Days      INTEGER       NOT NULL CHECK (Tenure_Days >= 7),
    Interest_Rate    DECIMAL(5,2)  NOT NULL CHECK (Interest_Rate >= 0),
    Maturity_Date    DATE          NOT NULL,
    Customer_ID      BIGINT        NOT NULL,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE Locker (
    Locker_No   VARCHAR(20)   PRIMARY KEY,
    Locker_Size VARCHAR(20)   NOT NULL,
    Annual_Rent DECIMAL(12,2) NOT NULL CHECK (Annual_Rent >= 0),
    Status      VARCHAR(10)   NOT NULL,
    CHECK (Status IN ('Allotted','Vacant'))
);

CREATE TABLE Customer_Locker (
    Customer_ID           BIGINT       NOT NULL,
    Locker_No             VARCHAR(20)  NOT NULL,
    Access_Key_No         VARCHAR(30)  NOT NULL,
    Rent_Share_Percentage DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (Customer_ID, Locker_No),
    CHECK (Rent_Share_Percentage > 0 AND Rent_Share_Percentage <= 100),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Locker_No)   REFERENCES Locker(Locker_No)
);




INSERT INTO Branch VALUES
('B001','Central Branch','12 Main Road',NULL,'Kaithal','Haryana','136027','ABCD0123456','01746-220001');

INSERT INTO Customer VALUES
(1001,'Aarav',NULL,'Sharma','21 Model Town',NULL,'Kaithal','Haryana','136027',
 '2000-05-12','aarav@example.com','ABCDE1234F','123456789012','Individual'),
(1002,'Meera',NULL,'Verma','44 Civil Lines',NULL,'Kaithal','Haryana','136027',
 '1998-08-20','meera@example.com','FGHIJ5678K','234567890123','Individual');

INSERT INTO Customer_Phone VALUES
(1001,'9876500001'), (1001,'9876500002'), (1002,'9876500003');

INSERT INTO Employee VALUES
(501,'Rohan',NULL,'Mehta','Loan Officer','2020-06-15',55000,'9876511111','B001');

INSERT INTO Account VALUES
('AC10001','Savings','2025-01-10','Active',1000,'B001'),
('AC10002','Current','2025-02-05','Active',5000,'B001');

INSERT INTO Customer_Account VALUES
(1001,'AC10001','Primary','2025-01-10'),
(1002,'AC10002','Primary','2025-02-05');

INSERT INTO Beneficiary VALUES
(701,'Karan Singh','Example Bank','998877665544','WXYZ0987654','Karan');

INSERT INTO Bank_Transaction VALUES
(9001,'Debit',2500.00,'2026-10-20 10:30:00','Online','AC10001',701),
(9002,'Credit',12000.00,'2026-10-21 12:15:00','Cash','AC10002',NULL);

INSERT INTO Loan VALUES
(8001,'Personal Loan',150000.00,10.50,24,'Approved',1001,501,'2026-10-01');

INSERT INTO Card VALUES
('CARD10001','Debit','2029-12-31','123','2025-01-10','AC10001');

INSERT INTO Cheque VALUES
('CHQ5001',5000.00,'2026-10-22','Pending','ABC Traders','AC10002');

INSERT INTO Nominee VALUES
('AC10001','Anita Sharma','Mother',60.00,'1975-03-10'),
('AC10001','Vijay Sharma','Father',40.00,'1970-07-18'),
('AC10002','Meera Verma','Self',100.00,'1998-08-20');

INSERT INTO Fixed_Deposit VALUES
(6001,50000.00,365,6.50,'2027-10-25',1002);

INSERT INTO Locker VALUES
('L-101','Medium',2500.00,'Allotted'),
('L-102','Small',1500.00,'Vacant');

INSERT INTO Customer_Locker VALUES
(1001,'L-101','KEY-101-A',100.00);






SELECT 'Branch' AS table_name, COUNT(*) AS total_rows FROM Branch
UNION ALL SELECT 'Customer', COUNT(*) FROM Customer
UNION ALL SELECT 'Customer_Phone', COUNT(*) FROM Customer_Phone
UNION ALL SELECT 'Employee', COUNT(*) FROM Employee
UNION ALL SELECT 'Account', COUNT(*) FROM Account
UNION ALL SELECT 'Customer_Account', COUNT(*) FROM Customer_Account
UNION ALL SELECT 'Beneficiary', COUNT(*) FROM Beneficiary
UNION ALL SELECT 'Bank_Transaction', COUNT(*) FROM Bank_Transaction
UNION ALL SELECT 'Loan', COUNT(*) FROM Loan
UNION ALL SELECT 'Card', COUNT(*) FROM Card
UNION ALL SELECT 'Cheque', COUNT(*) FROM Cheque
UNION ALL SELECT 'Nominee', COUNT(*) FROM Nominee
UNION ALL SELECT 'Fixed_Deposit', COUNT(*) FROM Fixed_Deposit
UNION ALL SELECT 'Locker', COUNT(*) FROM Locker
UNION ALL SELECT 'Customer_Locker', COUNT(*) FROM Customer_Locker;


SELECT c.Customer_ID, c.First_Name, c.Last_Name,
       a.Account_No, a.Account_Type, b.Branch_Name
FROM Customer c
JOIN Customer_Account ca ON ca.Customer_ID = c.Customer_ID
JOIN Account a ON a.Account_No = ca.Account_No
JOIN Branch b ON b.Branch_Code = a.Branch_Code;


SELECT t.Transaction_ID, t.Transaction_Type, t.Amount, t.Date_Time,
       a.Account_No, ben.Beneficiary_Name
FROM Bank_Transaction t
JOIN Account a ON a.Account_No = t.Account_No
LEFT JOIN Beneficiary ben ON ben.Beneficiary_ID = t.Beneficiary_ID;


SELECT l.Loan_ID, l.Loan_Type, l.Principal_Amount,
       c.First_Name AS customer_first_name,
       e.First_Name AS approving_employee,
       e.Designation, l.Status
FROM Loan l
JOIN Customer c ON c.Customer_ID = l.Customer_ID
JOIN Employee e ON e.Employee_ID = l.Approving_Employee_ID;


SELECT Account_No, Nominee_Name, Relationship_with_Holder, Percentage_Share
FROM Nominee
ORDER BY Account_No, Nominee_Name;


SELECT c.Customer_ID, c.First_Name, l.Locker_No, l.Locker_Size,
       cl.Access_Key_No, cl.Rent_Share_Percentage
FROM Customer_Locker cl
JOIN Customer c ON c.Customer_ID = cl.Customer_ID
JOIN Locker l ON l.Locker_No = cl.Locker_No;


SELECT ca.Customer_ID
FROM Customer_Account ca
LEFT JOIN Customer c ON c.Customer_ID = ca.Customer_ID
WHERE c.Customer_ID IS NULL;


SELECT Account_No, SUM(Percentage_Share) AS total_share
FROM Nominee
GROUP BY Account_No
HAVING SUM(Percentage_Share) <> 100;



CREATE TABLE IF NOT EXISTS Account_Activity_Report (
    Account_No        VARCHAR(20) PRIMARY KEY,
    Account_Status    VARCHAR(10),
    Transaction_Count INT           NOT NULL,
    Total_Debit       DECIMAL(14,2) NOT NULL,
    Total_Credit      DECIMAL(14,2) NOT NULL,
    Generated_At      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE PROCEDURE sp_generate_account_activity_report()
BEGIN
    DECLARE v_done       INT DEFAULT 0;
    DECLARE v_account_no VARCHAR(20);
    DECLARE v_status     VARCHAR(10);
    DECLARE v_count      INT;
    DECLARE v_debit      DECIMAL(14,2);
    DECLARE v_credit     DECIMAL(14,2);

    DECLARE cur_accounts CURSOR FOR
        SELECT a.Account_No,
               a.Status,
               COUNT(t.Transaction_ID),
               COALESCE(SUM(CASE WHEN t.Transaction_Type = 'Debit'
                                 THEN t.Amount ELSE 0 END), 0),
               COALESCE(SUM(CASE WHEN t.Transaction_Type = 'Credit'
                                 THEN t.Amount ELSE 0 END), 0)
        FROM Account a
        LEFT JOIN Bank_Transaction t ON t.Account_No = a.Account_No
        GROUP BY a.Account_No, a.Status;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    DELETE FROM Account_Activity_Report;

    OPEN cur_accounts;

    account_loop: LOOP
        FETCH cur_accounts
        INTO v_account_no, v_status, v_count, v_debit, v_credit;

        IF v_done = 1 THEN
            LEAVE account_loop;
        END IF;

        INSERT INTO Account_Activity_Report
            (Account_No, Account_Status, Transaction_Count,
             Total_Debit, Total_Credit, Generated_At)
        VALUES
            (v_account_no, v_status, v_count, v_debit, v_credit,
             CURRENT_TIMESTAMP);
    END LOOP;

    CLOSE cur_accounts;
    COMMIT;
END //

DELIMITER ;

CALL sp_generate_account_activity_report();
SELECT * FROM Account_Activity_Report ORDER BY Account_No;



CREATE TABLE IF NOT EXISTS Pending_Loan_Report (
    Loan_ID             BIGINT PRIMARY KEY,
    Customer_Name       VARCHAR(121),
    Loan_Type           VARCHAR(40),
    Principal_Amount    DECIMAL(14,2),
    Approver_Name       VARCHAR(121),
    Report_Generated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE PROCEDURE sp_generate_pending_loan_report()
BEGIN
    DECLARE v_done          INT DEFAULT 0;
    DECLARE v_loan_id       BIGINT;
    DECLARE v_customer_name VARCHAR(121);
    DECLARE v_loan_type     VARCHAR(40);
    DECLARE v_amount        DECIMAL(14,2);
    DECLARE v_approver_name VARCHAR(121);

    DECLARE cur_pending_loans CURSOR FOR
        SELECT l.Loan_ID,
               CONCAT(c.First_Name, ' ', c.Last_Name),
               l.Loan_Type,
               l.Principal_Amount,
               CONCAT(e.First_Name, ' ', e.Last_Name)
        FROM Loan l
        JOIN Customer c ON c.Customer_ID = l.Customer_ID
        JOIN Employee e ON e.Employee_ID = l.Approving_Employee_ID
        WHERE l.Status = 'Pending'
        ORDER BY l.Loan_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    DELETE FROM Pending_Loan_Report;

    OPEN cur_pending_loans;

    loan_loop: LOOP
        FETCH cur_pending_loans
        INTO v_loan_id, v_customer_name, v_loan_type,
             v_amount, v_approver_name;

        IF v_done = 1 THEN
            LEAVE loan_loop;
        END IF;

        INSERT INTO Pending_Loan_Report
            (Loan_ID, Customer_Name, Loan_Type, Principal_Amount,
             Approver_Name, Report_Generated_At)
        VALUES
            (v_loan_id, v_customer_name, v_loan_type, v_amount,
             v_approver_name, CURRENT_TIMESTAMP);
    END LOOP;

    CLOSE cur_pending_loans;
    COMMIT;
END //

DELIMITER ;


CALL sp_generate_pending_loan_report();
SELECT * FROM Pending_Loan_Report ORDER BY Loan_ID;



DELIMITER //

CREATE PROCEDURE sp_add_bank_transaction(
    IN  p_transaction_id   BIGINT,
    IN  p_transaction_type VARCHAR(10),
    IN  p_amount           DECIMAL(14,2),
    IN  p_date_time        DATETIME,
    IN  p_mode             VARCHAR(10),
    IN  p_account_no       VARCHAR(20),
    IN  p_beneficiary_id   BIGINT,
    OUT p_message          VARCHAR(150)
)
BEGIN
    DECLARE v_account_status    VARCHAR(10);
    DECLARE v_beneficiary_count INT DEFAULT 0;
    DECLARE v_err               VARCHAR(128);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_message = CONCAT('Transaction failed: ', v_err);
    END;

    START TRANSACTION;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Amount must be greater than zero';
    END IF;

    IF p_transaction_type NOT IN ('Credit', 'Debit', 'Transfer') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid transaction type';
    END IF;

    IF p_mode NOT IN ('Cash', 'Cheque', 'Online') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid transaction mode';
    END IF;

    SELECT Status
      INTO v_account_status
      FROM Account
     WHERE Account_No = p_account_no
     FOR UPDATE;

    IF v_account_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    IF v_account_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account is not Active';
    END IF;

    IF p_transaction_type = 'Transfer' THEN
        IF p_beneficiary_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Transfer requires a beneficiary';
        END IF;

        SELECT COUNT(*)
          INTO v_beneficiary_count
          FROM Beneficiary
         WHERE Beneficiary_ID = p_beneficiary_id;

        IF v_beneficiary_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Beneficiary is not registered';
        END IF;
    END IF;

    INSERT INTO Bank_Transaction
        (Transaction_ID, Transaction_Type, Amount, Date_Time,
         Mode, Account_No, Beneficiary_ID)
    VALUES
        (p_transaction_id, p_transaction_type, p_amount, p_date_time,
         p_mode, p_account_no, p_beneficiary_id);

    COMMIT;
    SET p_message = 'Transaction inserted successfully';
END //

DELIMITER ;

-- Demonstration
CALL sp_add_bank_transaction(9003, 'Debit', 500.00, NOW(), 'Online', 'AC10001', NULL, @msg);
SELECT @msg AS Result;
SELECT * FROM Bank_Transaction WHERE Transaction_ID = 9003;

-- Failure demonstration (zero amount) - returns an error message
CALL sp_add_bank_transaction(9004, 'Debit', 0, NOW(), 'Online', 'AC10001', NULL, @msg);
SELECT @msg AS Result;




DELIMITER //

CREATE PROCEDURE sp_approve_loan(
    IN  p_loan_id BIGINT,
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_status      VARCHAR(10);
    DECLARE v_dob         DATE;
    DECLARE v_designation VARCHAR(60);
    DECLARE v_err         VARCHAR(128);

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_status = NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_message = CONCAT('Loan approval failed: ', v_err);
    END;

    START TRANSACTION;

    SELECT l.Status, c.DOB, e.Designation
      INTO v_status, v_dob, v_designation
      FROM Loan l
      JOIN Customer c ON c.Customer_ID = l.Customer_ID
      JOIN Employee e ON e.Employee_ID = l.Approving_Employee_ID
     WHERE l.Loan_ID = p_loan_id
     FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loan not found';
    END IF;

    IF v_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Pending loans can be approved';
    END IF;

    IF TIMESTAMPDIFF(YEAR, v_dob, CURDATE()) < 18 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer must be at least 18 years old';
    END IF;

    IF v_designation <> 'Loan Officer' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only a Loan Officer can approve this loan';
    END IF;

    UPDATE Loan
       SET Status = 'Approved',
           Approval_Date = CURDATE()
     WHERE Loan_ID = p_loan_id;

    COMMIT;
    SET p_message = 'Loan approved successfully';
END //

DELIMITER ;

CALL sp_approve_loan(8001, @loan_msg);
SELECT @loan_msg AS Result;


INSERT INTO Loan VALUES
(8002,'Home Loan',500000.00,8.75,60,'Pending',1002,501,NULL);

CALL sp_generate_pending_loan_report();
SELECT * FROM Pending_Loan_Report ORDER BY Loan_ID;   -- shows loan 8002

CALL sp_approve_loan(8002, @loan_msg);
SELECT @loan_msg AS Result;
SELECT Loan_ID, Status, Approval_Date FROM Loan WHERE Loan_ID IN (8001, 8002);



DELIMITER //

CREATE FUNCTION fn_customer_age(p_customer_id BIGINT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_dob DATE;
    DECLARE v_age INT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_dob = NULL;

    SELECT DOB
      INTO v_dob
      FROM Customer
     WHERE Customer_ID = p_customer_id;

    IF v_dob IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    SET v_age = TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
    RETURN v_age;
END //

DELIMITER ;


SELECT fn_customer_age(1001) AS Customer_Age;

DELIMITER //

CREATE FUNCTION fn_fd_maturity_amount(p_fd_id BIGINT)
RETURNS DECIMAL(14,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_principal DECIMAL(14,2);
    DECLARE v_rate      DECIMAL(5,2);
    DECLARE v_days      INT;
    DECLARE v_maturity  DECIMAL(14,2);

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SET v_principal = NULL;
    END;

    SELECT Principal_Amount, Interest_Rate, Tenure_Days
      INTO v_principal, v_rate, v_days
      FROM Fixed_Deposit
     WHERE FD_ID = p_fd_id;

    IF v_principal IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fixed deposit does not exist';
    END IF;

    IF v_principal <= 0 OR v_rate < 0 OR v_days <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid fixed deposit values';
    END IF;

    SET v_maturity = v_principal +
        (v_principal * v_rate * v_days / (100 * 365));

    RETURN ROUND(v_maturity, 2);
END //

DELIMITER ;

SELECT FD_ID,
       fn_fd_maturity_amount(FD_ID) AS Estimated_Maturity_Amount
FROM Fixed_Deposit;




DELIMITER //

CREATE TRIGGER trg_validate_bank_transaction
BEFORE INSERT ON Bank_Transaction
FOR EACH ROW
BEGIN
    DECLARE v_account_status    VARCHAR(10);
    DECLARE v_beneficiary_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_account_status = NULL;

    SELECT Status
      INTO v_account_status
      FROM Account
     WHERE Account_No = NEW.Account_No;

    IF v_account_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    IF v_account_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transactions are allowed only on Active accounts';
    END IF;

    IF NEW.Transaction_Type = 'Transfer' THEN
        IF NEW.Beneficiary_ID IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Transfer requires a beneficiary';
        END IF;

        SELECT COUNT(*)
          INTO v_beneficiary_count
          FROM Beneficiary
         WHERE Beneficiary_ID = NEW.Beneficiary_ID;

        IF v_beneficiary_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Beneficiary is not registered';
        END IF;
    END IF;
END //

DELIMITER ;


INSERT INTO Bank_Transaction
    (Transaction_ID, Transaction_Type, Amount, Date_Time,
     Mode, Account_No, Beneficiary_ID)
VALUES
    (9010, 'Debit', 100.00, NOW(), 'Online', 'AC10001', NULL);
SELECT * FROM Bank_Transaction WHERE Transaction_ID = 9010;





DELIMITER //

CREATE TRIGGER trg_limit_account_holders
BEFORE INSERT ON Customer_Account
FOR EACH ROW
BEGIN
    DECLARE v_holder_count INT DEFAULT 0;

    SELECT COUNT(*)
      INTO v_holder_count
      FROM Customer_Account
     WHERE Account_No = NEW.Account_No;

    IF v_holder_count >= 4 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'An account cannot have more than four holders';
    END IF;
END //

DELIMITER ;


SELECT Account_No, COUNT(*) AS Holder_Count
FROM Customer_Account
GROUP BY Account_No;

