-- ==========================================
-- ANALYTICS 01: Ең көп оқылатын авторлар мен кітаптар
-- ==========================================

-- 1. Ең көп қарызға берілген кітаптар (TOP 10)
SELECT 
    b.book_id,
    b.title,
    COUNT(br.borrowing_id) AS times_borrowed,
    COUNT(DISTINCT br.reader_id) AS unique_readers
FROM books b
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN borrowings br ON bc.copy_id = br.copy_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC
LIMIT 10;

-- 2. Ең көп оқылатын авторлар
SELECT 
    a.author_id,
    a.first_name || ' ' || a.last_name AS author_name,
    a.nationality,
    COUNT(br.borrowing_id) AS total_borrows,
    COUNT(DISTINCT ba.book_id) AS books_in_catalog
FROM authors a
JOIN book_authors ba ON a.author_id = ba.author_id
JOIN book_copies bc ON ba.book_id = bc.book_id
JOIN borrowings br ON bc.copy_id = br.copy_id
GROUP BY a.author_id, a.first_name, a.last_name, a.nationality
ORDER BY total_borrows DESC
LIMIT 10;

-- 3. Категория бойынша қарыздар
SELECT 
    c.category_name,
    COUNT(br.borrowing_id) AS borrows_count,
    ROUND(100.0 * COUNT(br.borrowing_id) / SUM(COUNT(br.borrowing_id)) OVER (), 2) AS percentage
FROM categories c
JOIN books b ON c.category_id = b.category_id
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN borrowings br ON bc.copy_id = br.copy_id
GROUP BY c.category_id, c.category_name
ORDER BY borrows_count DESC;
