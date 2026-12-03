-- ==========================================
-- ANALYTICS 03: Айыппұлдардан түскен сома
-- ==========================================

-- 1. Жалпы айыппұл статистикасы
SELECT 
    COUNT(*) AS total_fines,
    SUM(fine_amount) AS total_amount,
    SUM(fine_amount) FILTER (WHERE status = 'paid') AS paid_amount,
    SUM(fine_amount) FILTER (WHERE status = 'unpaid') AS unpaid_amount,
    ROUND(AVG(fine_amount), 2) AS avg_fine
FROM fines;

-- 2. Айыппұлдар статусы бойынша
SELECT 
    status,
    COUNT(*) AS count,
    SUM(fine_amount) AS total,
    ROUND(AVG(fine_amount), 2) AS average
FROM fines
GROUP BY status
ORDER BY total DESC;

-- 3. Айыппұл себептері
SELECT 
    fine_reason,
    COUNT(*) AS count,
    SUM(fine_amount) AS total_amount
FROM fines
GROUP BY fine_reason
ORDER BY total_amount DESC;

-- 4. Ең көп айыппұл төлеген / берешегі бар оқырмандар
SELECT 
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    COUNT(f.fine_id) AS fines_count,
    SUM(f.fine_amount) AS total_fines,
    SUM(f.fine_amount) FILTER (WHERE f.status = 'unpaid') AS unpaid
FROM fines f
JOIN readers r ON f.reader_id = r.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
ORDER BY total_fines DESC
LIMIT 15;

-- 5. Айлық айыппұл түсімі
SELECT 
    DATE_TRUNC('month', fine_date) AS month,
    COUNT(*) AS fines_issued,
    SUM(fine_amount) AS total_issued,
    SUM(fine_amount) FILTER (WHERE status = 'paid') AS collected
FROM fines
GROUP BY DATE_TRUNC('month', fine_date)
ORDER BY month DESC;
