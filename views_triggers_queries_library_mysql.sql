
-- MySQL Triggers & Views

DELIMITER $$

-- BEFORE INSERT: set loan_date/due_date defaults, decrement available copies, set status/overdue
DROP TRIGGER IF EXISTS trg_loans_before_insert $$
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
  IF NEW.loan_date IS NULL THEN SET NEW.loan_date = CURDATE(); END IF;
  IF NEW.due_date IS NULL THEN SET NEW.due_date = DATE_ADD(NEW.loan_date, INTERVAL 14 DAY); END IF;
  IF NEW.status IS NULL THEN SET NEW.status = 'BORROWED'; END IF;

  -- ensure copy availability and decrement
  UPDATE books SET available_copies = available_copies - 1
  WHERE book_id = NEW.book_id AND available_copies > 0;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No available copies for this book';
  END IF;

  -- mark overdue if already past due
  IF NEW.return_date IS NULL AND NEW.due_date < CURDATE() THEN
    SET NEW.status = 'OVERDUE';
  END IF;
END $$

-- BEFORE UPDATE: if returning, increment copies and set status; mark overdue when appropriate
DROP TRIGGER IF EXISTS trg_loans_before_update $$
CREATE TRIGGER trg_loans_before_update
BEFORE UPDATE ON loans
FOR EACH ROW
BEGIN
  IF NEW.return_date IS NOT NULL AND (OLD.return_date IS NULL) THEN
    UPDATE books SET available_copies = available_copies + 1 WHERE book_id = NEW.book_id;
    SET NEW.status = 'RETURNED';
  END IF;

  IF NEW.return_date IS NULL AND NEW.due_date < CURDATE() THEN
    SET NEW.status = 'OVERDUE';
  END IF;
END $$

-- AFTER INSERT: create due notification when applicable
DROP TRIGGER IF EXISTS trg_loans_after_insert $$
CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
  IF NEW.return_date IS NULL AND NEW.due_date < CURDATE() THEN
    INSERT IGNORE INTO due_notifications (loan_id, message)
    VALUES (NEW.loan_id, CONCAT('Loan ', NEW.loan_id, ' for book_id=', NEW.book_id, ' is overdue since ', NEW.due_date));
  END IF;
END $$

-- AFTER UPDATE: create due notification when applicable
DROP TRIGGER IF EXISTS trg_loans_after_update $$
CREATE TRIGGER trg_loans_after_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
  IF NEW.return_date IS NULL AND NEW.due_date < CURDATE() THEN
    INSERT IGNORE INTO due_notifications (loan_id, message)
    VALUES (NEW.loan_id, CONCAT('Loan ', NEW.loan_id, ' for book_id=', NEW.book_id, ' is overdue since ', NEW.due_date));
  END IF;
END $$

DELIMITER ;

-- Views
CREATE OR REPLACE VIEW v_borrowed_books AS
SELECT l.loan_id, b.title, m.full_name AS member, l.loan_date, l.due_date, l.status
FROM loans l
JOIN books b ON b.book_id = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.status IN ('BORROWED','OVERDUE');

CREATE OR REPLACE VIEW v_overdue_loans AS
SELECT l.loan_id, b.title, m.full_name AS member, l.loan_date, l.due_date,
       DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b ON b.book_id = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL AND l.due_date < CURDATE();

-- Top 5 most borrowed books (ORDER BY in view is allowed but may be ignored when selecting from the view)
CREATE OR REPLACE VIEW v_top_books AS
SELECT b.book_id, b.title, COUNT(*) AS borrow_count
FROM loans l
JOIN books b ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY borrow_count DESC, b.title
LIMIT 5;

CREATE OR REPLACE VIEW v_member_current_borrows AS
SELECT m.member_id, m.full_name, COUNT(*) AS current_borrowed
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL
GROUP BY m.member_id, m.full_name
ORDER BY current_borrowed DESC;

CREATE OR REPLACE VIEW v_category_circulation AS
SELECT c.name AS category, COUNT(*) AS loans_count
FROM loans l
JOIN books b ON b.book_id = l.book_id
JOIN categories c ON c.category_id = b.category_id
GROUP BY c.name
ORDER BY loans_count DESC;

-- Populate calendar_days with last 30 days (idempotent)
WITH RECURSIVE seq AS (
  SELECT CURDATE() - INTERVAL 29 DAY AS d
  UNION ALL
  SELECT d + INTERVAL 1 DAY FROM seq WHERE d < CURDATE()
)
INSERT INTO calendar_days(d)
SELECT d FROM seq
ON DUPLICATE KEY UPDATE d = VALUES(d);

-- Daily loan trends (fills missing days using calendar_days)
CREATE OR REPLACE VIEW v_daily_loan_trend AS
SELECT c.d AS day, COALESCE(COUNT(l.loan_id), 0) AS loans_count
FROM calendar_days c
LEFT JOIN loans l ON DATE(l.loan_date) = c.d
WHERE c.d BETWEEN CURDATE() - INTERVAL 29 DAY AND CURDATE()
GROUP BY c.d
ORDER BY c.d;

-- Detailed overdue report
CREATE OR REPLACE VIEW v_overdue_detailed AS
SELECT l.loan_id, b.title, m.full_name, m.email, l.loan_date, l.due_date,
       DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN books b ON b.book_id = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL AND l.due_date < CURDATE()
ORDER BY days_overdue DESC;
