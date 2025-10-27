
-- Sample data for MySQL

INSERT IGNORE INTO categories (name, description) VALUES
('Fiction','Novels and stories'),
('Non-Fiction','Biographies, history, and essays'),
('Science','STEM books and textbooks'),
('Technology','Computer science and software'),
('Children','Kids books and young readers');

INSERT IGNORE INTO authors (full_name, birth_year, country) VALUES
('George Orwell', 1903, 'United Kingdom'),
('Harper Lee', 1926, 'United States'),
('Isaac Asimov', 1920, 'Russia/United States'),
('J. K. Rowling', 1965, 'United Kingdom'),
('Yuval Noah Harari', 1976, 'Israel');

INSERT IGNORE INTO books (title, isbn, published_year, publisher, category_id, total_copies, available_copies) VALUES
('1984', '9780451524935', 1949, 'Secker & Warburg', (SELECT category_id FROM categories WHERE name='Fiction'), 5, 5),
('To Kill a Mockingbird', '9780061120084', 1960, 'J.B. Lippincott & Co.', (SELECT category_id FROM categories WHERE name='Fiction'), 4, 4),
('Foundation', '9780553293357', 1951, 'Gnome Press', (SELECT category_id FROM categories WHERE name='Science'), 6, 6),
('Harry Potter and the Sorcerer''s Stone', '9780439708180', 1997, 'Bloomsbury', (SELECT category_id FROM categories WHERE name='Children'), 10, 10),
('Sapiens: A Brief History of Humankind', '9780062316110', 2011, 'Harper', (SELECT category_id FROM categories WHERE name='Non-Fiction'), 3, 3);

INSERT IGNORE INTO book_authors (book_id, author_id)
SELECT b.book_id, a.author_id FROM books b JOIN authors a ON
(b.title='1984' AND a.full_name='George Orwell') UNION ALL
SELECT b.book_id, a.author_id FROM books b JOIN authors a ON
(b.title='To Kill a Mockingbird' AND a.full_name='Harper Lee') UNION ALL
SELECT b.book_id, a.author_id FROM books b JOIN authors a ON
(b.title='Foundation' AND a.full_name='Isaac Asimov') UNION ALL
SELECT b.book_id, a.author_id FROM books b JOIN authors a ON
(b.title='Harry Potter and the Sorcerer''s Stone' AND a.full_name='J. K. Rowling') UNION ALL
SELECT b.book_id, a.author_id FROM books b JOIN authors a ON
(b.title='Sapiens: A Brief History of Humankind' AND a.full_name='Yuval Noah Harari');

-- Sample members
INSERT IGNORE INTO members (full_name, email, phone, joined_on) VALUES
('Aarav Sharma', 'aarav.sharma@example.com', '+91-9000000001', CURDATE() - INTERVAL 90 DAY),
('Isha Patel', 'isha.patel@example.com', '+91-9000000002', CURDATE() - INTERVAL 60 DAY),
('Rahul Verma', 'rahul.verma@example.com', '+91-9000000003', CURDATE() - INTERVAL 30 DAY),
('Priya Nair', 'priya.nair@example.com', '+91-9000000004', CURDATE() - INTERVAL 15 DAY);

-- Initial loans
-- Aarav borrowed 1984 twenty days ago (overdue)
INSERT INTO loans (book_id, member_id, loan_date, due_date, status)
SELECT (SELECT book_id FROM books WHERE title='1984'),
       (SELECT member_id FROM members WHERE full_name='Aarav Sharma'),
       CURDATE() - INTERVAL 20 DAY,
       CURDATE() - INTERVAL 6 DAY,
       'BORROWED';

-- Isha borrowed Foundation ten days ago and returned two days ago
INSERT INTO loans (book_id, member_id, loan_date, due_date, return_date, status)
SELECT (SELECT book_id FROM books WHERE title='Foundation'),
       (SELECT member_id FROM members WHERE full_name='Isha Patel'),
       CURDATE() - INTERVAL 10 DAY,
       CURDATE() + INTERVAL 4 DAY,
       CURDATE() - INTERVAL 2 DAY,
       'RETURNED';

-- Rahul borrowed Harry Potter yesterday
INSERT INTO loans (book_id, member_id, loan_date, due_date, status)
SELECT (SELECT book_id FROM books WHERE title='Harry Potter and the Sorcerer''s Stone'),
       (SELECT member_id FROM members WHERE full_name='Rahul Verma'),
       CURDATE() - INTERVAL 1 DAY,
       CURDATE() + INTERVAL 13 DAY,
       'BORROWED';
