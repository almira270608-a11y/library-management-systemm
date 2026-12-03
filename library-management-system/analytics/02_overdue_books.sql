-- ==========================================
-- ANALYTICS 02: Уақытында қайтарылмаған кітаптар
-- ==========================================

-- 1. Қазіргі уақытта мерзімі өткен қарыздар
SELECT 
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    r.phone,
    bk.title,
    bc.inventory_number,
    br.borrow_date,
    br.due_date,
    CURRENT_DATE - br.due_date AS days_overdue,
    br.status
FROM borrowings br
JOIN readers r ON br.reader_id = r.reader_id
JOIN book_copies bc ON br.copy_id = bc.copy_id
JOIN books bk ON bc.book_id = bk.book_id
WHERE br.status IN ('active', 'overdue')
  AND br.due_date < CURRENT_DATE
  AND br.return_date IS NULL
ORDER BY days_overdue DESC;

-- 2. Мерзімі өткен қарыздар саны (филиал бойынша)
SELECT 
    brn.branch_name,
    COUNT(*) AS overdue_count
FROM borrowings b
JOIN book_copies bc ON b.copy_id = bc.copy_id
JOIN branches brn ON bc.branch_id = brn.branch_id
WHERE b.status IN ('active', 'overdue')
  AND b.due_date < CURRENT_DATE
  AND b.return_date IS NULL
GROUP BY brn.branch_id, brn.branch_name
ORDER BY overdue_count DESC;

-- 3. Ең көп кешіктіретін оқырмандар
SELECT 
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    COUNT(*) AS overdue_times,
    SUM(CURRENT_DATE - b.due_date) AS total_overdue_days
FROM borrowings b
JOIN readers r ON b.reader_id = r.reader_id
WHERE b.due_date < CURRENT_DATE
  AND (b.return_date IS NULL OR b.return_date > b.due_date)
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
HAVING COUNT(*) >= 1
ORDER BY overdue_times DESC, total_overdue_days DESC
LIMIT 15;
