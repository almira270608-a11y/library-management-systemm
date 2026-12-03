-- ==========================================
-- 03. AGGREGATION (COUNT, SUM, AVG, MIN, MAX) + GROUP BY + HAVING
-- ==========================================

-- 1. Филиалдар бойынша оқырмандар саны
SELECT b.branch_name, COUNT(r.reader_id) AS readers_count
FROM branches b
LEFT JOIN readers r ON b.branch_id = r.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY readers_count DESC;

-- 2. Категория бойынша кітаптар саны
SELECT c.category_name, COUNT(b.book_id) AS books_count
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(b.book_id) > 0
ORDER BY books_count DESC;

-- 3. Жалпы айыппұл сомасы (status бойынша)
SELECT status, COUNT(*) AS fines_count, SUM(fine_amount) AS total_amount, AVG(fine_amount) AS avg_amount
FROM fines
GROUP BY status;

-- 4. Ең көп қарыз алған оқырмандар (TOP)
SELECT r.card_number, r.first_name, r.last_name, COUNT(b.borrowing_id) AS borrow_count
FROM readers r
JOIN borrowings b ON r.reader_id = b.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
HAVING COUNT(b.borrowing_id) >= 2
ORDER BY borrow_count DESC
LIMIT 10;

-- 5. Филиал бойынша кітап даналары және қолжетімділері
SELECT br.branch_name,
       COUNT(bc.copy_id) AS total_copies,
       COUNT(*) FILTER (WHERE bc.status = 'available') AS available_copies,
       COUNT(*) FILTER (WHERE bc.status = 'borrowed') AS borrowed_copies
FROM branches br
JOIN book_copies bc ON br.branch_id = bc.branch_id
GROUP BY br.branch_id, br.branch_name
ORDER BY total_copies DESC;

-- 6. Айлық қарыз динамикасы (мысал)
SELECT DATE_TRUNC('month', borrow_date) AS month,
       COUNT(*) AS borrowings_count
FROM borrowings
GROUP BY DATE_TRUNC('month', borrow_date)
ORDER BY month DESC;

-- 7. Авторлар бойынша кітаптар саны (HAVING > 0)
SELECT a.first_name || ' ' || a.last_name AS author_name,
       COUNT(ba.book_id) AS books_count
FROM authors a
JOIN book_authors ba ON a.author_id = ba.author_id
GROUP BY a.author_id, a.first_name, a.last_name
HAVING COUNT(ba.book_id) >= 1
ORDER BY books_count DESC;

-- 8. Орташа айыппұл және максимум
SELECT 
    MIN(fine_amount) AS min_fine,
    MAX(fine_amount) AS max_fine,
    AVG(fine_amount)::NUMERIC(10,2) AS avg_fine,
    SUM(fine_amount) AS total_fines
FROM fines;
