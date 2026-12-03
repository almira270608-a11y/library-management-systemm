-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 09. BUSINESS ANALYSIS (бизнес-талдау)
-- ==========================================

-- 1. Негізгі KPI көрсеткіштері
SELECT
    (SELECT COUNT(*) FROM readers)                                         AS total_readers,
    (SELECT COUNT(*) FROM books)                                           AS total_titles,
    (SELECT COUNT(*) FROM book_copies)                                     AS total_copies,
    (SELECT COUNT(*) FROM borrowings)                                      AS total_borrowings,
    (SELECT COUNT(*) FROM borrowings WHERE return_date IS NULL AND status IN ('active','overdue')) AS open_loans,
    (SELECT COUNT(*) FROM borrowings WHERE status = 'overdue')             AS overdue_loans;

-- 2. Қор жүктемесі (load factor): қарызда тұрған даналар үлесі
SELECT
    COUNT(*) FILTER (WHERE status = 'borrowed') AS borrowed_copies,
    COUNT(*)                                    AS total_copies,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'borrowed') / COUNT(*), 1) AS load_factor_percent
FROM book_copies;

-- 3. Мерзімі өткен қарыздар үлесі (overdue rate)
SELECT
    COUNT(*) FILTER (WHERE status = 'overdue') AS overdue_loans,
    COUNT(*) FILTER (WHERE return_date IS NULL AND status IN ('active','overdue')) AS open_loans,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'overdue')
          / NULLIF(COUNT(*) FILTER (WHERE return_date IS NULL AND status IN ('active','overdue')), 0), 1) AS overdue_rate_percent
FROM borrowings;

-- 4. Кеш қайтару көрсеткіші (қайтарылғандар ішінде)
SELECT
    COUNT(*) AS returned_loans,
    COUNT(*) FILTER (WHERE return_date > due_date) AS returned_late,
    ROUND(100.0 * COUNT(*) FILTER (WHERE return_date > due_date) / COUNT(*), 1) AS late_return_percent,
    ROUND(AVG(return_date - borrow_date), 1) AS avg_loan_days
FROM borrowings
WHERE return_date IS NOT NULL;

-- 5. Айлық қарыз динамикасы (соңғы 12 ай)
SELECT
    TO_CHAR(DATE_TRUNC('month', borrow_date), 'YYYY-MM') AS month,
    COUNT(*) AS borrowings,
    COUNT(DISTINCT reader_id) AS active_readers
FROM borrowings
WHERE borrow_date >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '11 months'
GROUP BY DATE_TRUNC('month', borrow_date)
ORDER BY DATE_TRUNC('month', borrow_date);

-- 6. Категориялар бойынша сұраныс және үлес
SELECT
    c.category_name,
    COUNT(b.borrowing_id) AS borrows,
    ROUND(100.0 * COUNT(b.borrowing_id) / SUM(COUNT(b.borrowing_id)) OVER (), 1) AS share_percent,
    RANK() OVER (ORDER BY COUNT(b.borrowing_id) DESC) AS demand_rank
FROM categories c
JOIN books bk ON bk.category_id = c.category_id
JOIN book_copies bc ON bc.book_id = bk.book_id
JOIN borrowings b ON b.copy_id = bc.copy_id
GROUP BY c.category_name
ORDER BY borrows DESC;

-- 7. Айыппұлдарды жинау көрсеткіші (fine collection rate)
SELECT
    SUM(fine_amount) AS total_fines,
    SUM(fine_amount) FILTER (WHERE status = 'paid')   AS collected,
    SUM(fine_amount) FILTER (WHERE status = 'unpaid') AS outstanding,
    SUM(fine_amount) FILTER (WHERE status = 'waived') AS waived,
    ROUND(100.0 * SUM(fine_amount) FILTER (WHERE status = 'paid') / SUM(fine_amount), 1) AS collection_rate_percent
FROM fines;

-- 8. Кірістің құрылымы: билет жарнасы мен айыппұл төлемдері
SELECT
    CASE WHEN fine_id IS NULL THEN 'Билет жарнасы / жаңарту' ELSE 'Айыппұл төлемі' END AS income_type,
    COUNT(*) AS payments_count,
    SUM(amount) AS total_amount
FROM payments
GROUP BY CASE WHEN fine_id IS NULL THEN 'Билет жарнасы / жаңарту' ELSE 'Айыппұл төлемі' END
ORDER BY total_amount DESC;

-- 9. Төлем әдістері бойынша бөліну
SELECT
    payment_method,
    COUNT(*) AS payments_count,
    SUM(amount) AS total_amount,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_percent
FROM payments
GROUP BY payment_method
ORDER BY payments_count DESC;

-- 10. Оқырмандарды белсенділігі бойынша сегменттеу
SELECT
    CASE
        WHEN cnt >= 5 THEN 'VIP (5+ қарыз)'
        WHEN cnt >= 3 THEN 'Тұрақты (3-4)'
        WHEN cnt >= 1 THEN 'Сирек (1-2)'
        ELSE 'Қарыз алмаған'
    END AS segment,
    COUNT(*) AS readers_count
FROM (
    SELECT r.reader_id, COUNT(b.borrowing_id) AS cnt
    FROM readers r
    LEFT JOIN borrowings b ON b.reader_id = r.reader_id
    GROUP BY r.reader_id
) t
GROUP BY 1
ORDER BY MIN(cnt) DESC;

-- 11. Брондау тиімділігі
SELECT
    status,
    COUNT(*) AS reservations,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_percent
FROM reservations
GROUP BY status
ORDER BY reservations DESC;

-- 12. Түгендеу тәуекелі: жағдайы нашар немесе жоғалған даналар
SELECT
    condition,
    status,
    COUNT(*) AS copies
FROM book_copies
WHERE condition IN ('fair', 'poor') OR status IN ('lost', 'maintenance', 'written_off')
GROUP BY condition, status
ORDER BY copies DESC;
