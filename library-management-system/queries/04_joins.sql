-- ==========================================
-- 04. JOINS (INNER, LEFT, RIGHT, FULL via UNION)
-- ==========================================

-- 1. INNER JOIN: Кітап + Категория + Баспа
SELECT b.title, c.category_name, p.publisher_name, b.publication_year
FROM books b
INNER JOIN categories c ON b.category_id = c.category_id
INNER JOIN publishers p ON b.publisher_id = p.publisher_id
ORDER BY b.title;

-- 2. Кітап + Авторлар (M:M)
SELECT b.title, a.first_name || ' ' || a.last_name AS author_name, ba.author_order
FROM books b
INNER JOIN book_authors ba ON b.book_id = ba.book_id
INNER JOIN authors a ON ba.author_id = a.author_id
ORDER BY b.title, ba.author_order;

-- 3. LEFT JOIN: Барлық оқырмандар және олардың қарыздары
SELECT r.card_number, r.first_name, r.last_name,
       COUNT(b.borrowing_id) AS total_borrows,
       COUNT(b.borrowing_id) FILTER (WHERE b.status = 'active') AS active_borrows
FROM readers r
LEFT JOIN borrowings b ON r.reader_id = b.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
ORDER BY total_borrows DESC
LIMIT 20;

-- 4. 3+ кесте: Қарыз + Оқырман + Кітап + Дана
SELECT r.first_name || ' ' || r.last_name AS reader,
       bk.title,
       bc.inventory_number,
       br.borrow_date,
       br.due_date,
       br.status
FROM borrowings br
INNER JOIN readers r ON br.reader_id = r.reader_id
INNER JOIN book_copies bc ON br.copy_id = bc.copy_id
INNER JOIN books bk ON bc.book_id = bk.book_id
WHERE br.status IN ('active', 'overdue')
ORDER BY br.due_date;

-- 5. LEFT JOIN: Филиалдар және қызметкерлер саны
SELECT br.branch_name, br.city,
       COUNT(e.employee_id) AS employees_count
FROM branches br
LEFT JOIN employees e ON br.branch_id = e.branch_id AND e.is_active = TRUE
GROUP BY br.branch_id, br.branch_name, br.city;

-- 6. Айыппұл + Оқырман + Қарыз (3 кесте)
SELECT f.fine_id, f.fine_amount, f.fine_reason, f.status AS fine_status,
       r.card_number, r.first_name, r.last_name,
       br.borrow_date, br.due_date
FROM fines f
INNER JOIN readers r ON f.reader_id = r.reader_id
INNER JOIN borrowings br ON f.borrowing_id = br.borrowing_id
ORDER BY f.fine_amount DESC;

-- 7. RIGHT JOIN мысалы (кітаптар және олардың даналары)
SELECT b.title, COUNT(bc.copy_id) AS copies_count
FROM book_copies bc
RIGHT JOIN books b ON bc.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY copies_count DESC;

-- 8. FULL OUTER стиль (UNION): Оқырмандар vs Қызметкерлер аттары
SELECT first_name, last_name, 'reader' AS type FROM readers
UNION
SELECT first_name, last_name, 'employee' AS type FROM employees
ORDER BY last_name, first_name
LIMIT 30;
