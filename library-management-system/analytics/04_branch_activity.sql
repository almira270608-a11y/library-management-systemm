-- ==========================================
-- ANALYTICS 04: Филиалдар бойынша белсенділік
-- ==========================================

-- 1. Әр филиалдағы қор, қарыз және жүктеме
SELECT
    br.branch_name,
    br.city,
    COUNT(DISTINCT bc.copy_id)                                        AS total_copies,
    COUNT(DISTINCT bc.copy_id) FILTER (WHERE bc.status = 'available') AS available_copies,
    COUNT(DISTINCT bc.copy_id) FILTER (WHERE bc.status = 'borrowed')  AS borrowed_copies,
    COUNT(b.borrowing_id)                                             AS total_borrowings,
    ROUND(100.0 * COUNT(DISTINCT bc.copy_id) FILTER (WHERE bc.status = 'borrowed')
          / NULLIF(COUNT(DISTINCT bc.copy_id), 0), 1)                 AS load_percent
FROM branches br
LEFT JOIN book_copies bc ON bc.branch_id = br.branch_id
LEFT JOIN borrowings b   ON b.copy_id = bc.copy_id
GROUP BY br.branch_id, br.branch_name, br.city
ORDER BY total_borrowings DESC;

-- 2. Филиалдар бойынша оқырмандар саны (негізгі филиал)
SELECT
    br.branch_name,
    COUNT(r.reader_id) AS readers,
    COUNT(r.reader_id) FILTER (WHERE r.status = 'blocked') AS blocked_readers
FROM branches br
LEFT JOIN readers r ON r.branch_id = br.branch_id
GROUP BY br.branch_id, br.branch_name
ORDER BY readers DESC;

-- 3. Филиалдар бойынша айыппұл сомасы (кітап қай филиалға тиесілі)
SELECT
    br.branch_name,
    COUNT(f.fine_id) AS fines_count,
    COALESCE(SUM(f.fine_amount), 0) AS total_fines,
    COALESCE(SUM(f.fine_amount) FILTER (WHERE f.status = 'paid'), 0)   AS paid,
    COALESCE(SUM(f.fine_amount) FILTER (WHERE f.status = 'unpaid'), 0) AS unpaid
FROM branches br
LEFT JOIN book_copies bc ON bc.branch_id = br.branch_id
LEFT JOIN borrowings b   ON b.copy_id = bc.copy_id
LEFT JOIN fines f        ON f.borrowing_id = b.borrowing_id
GROUP BY br.branch_id, br.branch_name
ORDER BY total_fines DESC;

-- 4. Қызметкерлердің жұмыс жүктемесі (берген кітап саны)
SELECT
    e.first_name || ' ' || e.last_name AS employee_name,
    e.position,
    br.branch_name,
    COUNT(b.borrowing_id) AS issued_books
FROM employees e
JOIN branches br ON br.branch_id = e.branch_id
LEFT JOIN borrowings b ON b.employee_id = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.position, br.branch_name
ORDER BY issued_books DESC
LIMIT 10;

-- 5. Ең белсенді оқырмандар (TOP 10)
SELECT
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    COUNT(b.borrowing_id) AS total_borrows,
    MAX(b.borrow_date) AS last_borrow_date
FROM readers r
JOIN borrowings b ON b.reader_id = r.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
ORDER BY total_borrows DESC, last_borrow_date DESC
LIMIT 10;
