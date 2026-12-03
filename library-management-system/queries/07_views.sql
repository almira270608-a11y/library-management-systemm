-- ==========================================
-- 07. VIEWS
-- ==========================================

-- 1. Қолжетімді кітаптар view
CREATE OR REPLACE VIEW v_available_books AS
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    c.category_name,
    p.publisher_name,
    bc.copy_id,
    bc.inventory_number,
    br.branch_name,
    bc.condition,
    bc.location_shelf
FROM books b
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN categories c ON b.category_id = c.category_id
LEFT JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN branches br ON bc.branch_id = br.branch_id
WHERE bc.status = 'available' AND b.is_active = TRUE;

-- 2. Белсенді қарыздар view
CREATE OR REPLACE VIEW v_active_borrowings AS
SELECT 
    br.borrowing_id,
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    bk.title,
    bc.inventory_number,
    br.borrow_date,
    br.due_date,
    CASE WHEN br.due_date < CURRENT_DATE THEN CURRENT_DATE - br.due_date ELSE 0 END AS days_overdue,
    br.status
FROM borrowings br
JOIN readers r ON br.reader_id = r.reader_id
JOIN book_copies bc ON br.copy_id = bc.copy_id
JOIN books bk ON bc.book_id = bk.book_id
WHERE br.status IN ('active', 'overdue') AND br.return_date IS NULL;

-- 3. Оқырманның толық ақпараты (айыппұлдармен)
CREATE OR REPLACE VIEW v_reader_summary AS
SELECT 
    r.reader_id,
    r.card_number,
    r.first_name || ' ' || r.last_name AS full_name,
    r.status,
    b.branch_name,
    COUNT(DISTINCT br.borrowing_id) AS total_borrows,
    COUNT(DISTINCT br.borrowing_id) FILTER (WHERE br.status IN ('active','overdue')) AS active_borrows,
    COALESCE(SUM(f.fine_amount) FILTER (WHERE f.status = 'unpaid'), 0) AS unpaid_fines
FROM readers r
LEFT JOIN branches b ON r.branch_id = b.branch_id
LEFT JOIN borrowings br ON r.reader_id = br.reader_id
LEFT JOIN fines f ON r.reader_id = f.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name, r.status, b.branch_name;

-- Тест
SELECT * FROM v_available_books LIMIT 10;
SELECT * FROM v_active_borrowings LIMIT 10;
SELECT * FROM v_reader_summary ORDER BY unpaid_fines DESC LIMIT 10;
