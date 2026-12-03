-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 05. SUBQUERIES (ішкі сұраныстар)
-- ==========================================

-- 1. Ешқашан қарызға берілмеген кітаптар (NOT IN)
SELECT book_id, title
FROM books
WHERE book_id NOT IN (
    SELECT DISTINCT bc.book_id
    FROM book_copies bc
    JOIN borrowings b ON b.copy_id = bc.copy_id
)
ORDER BY title;

-- 2. Орташадан көп қарыз алған оқырмандар (скалярлық ішкі сұраныс)
SELECT r.card_number,
       r.first_name || ' ' || r.last_name AS reader_name,
       COUNT(b.borrowing_id) AS total_borrows
FROM readers r
JOIN borrowings b ON b.reader_id = r.reader_id
GROUP BY r.reader_id, r.card_number, r.first_name, r.last_name
HAVING COUNT(b.borrowing_id) > (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(*) AS cnt FROM borrowings GROUP BY reader_id) t
)
ORDER BY total_borrows DESC
LIMIT 15;

-- 3. Төленбеген айыппұлы бар оқырмандар (EXISTS)
SELECT r.card_number, r.first_name, r.last_name, r.status
FROM readers r
WHERE EXISTS (
    SELECT 1
    FROM fines f
    WHERE f.reader_id = r.reader_id
      AND f.status = 'unpaid'
)
ORDER BY r.card_number;

-- 4. Айыппұлы мүлде жоқ оқырмандар (NOT EXISTS)
SELECT COUNT(*) AS readers_without_fines
FROM readers r
WHERE NOT EXISTS (
    SELECT 1 FROM fines f WHERE f.reader_id = r.reader_id
);

-- 5. Ең қымбат кітап данасы (скалярлық ішкі сұраныс)
SELECT bc.inventory_number, bk.title, bc.price
FROM book_copies bc
JOIN books bk ON bk.book_id = bc.book_id
WHERE bc.price = (SELECT MAX(price) FROM book_copies);

-- 6. Әр кітаптың өз категориясындағы орташа бетінен көп беті бар кітаптар
--    (коррелияцияланған ішкі сұраныс)
SELECT b.title, b.pages, c.category_name
FROM books b
JOIN categories c ON c.category_id = b.category_id
WHERE b.pages > (
    SELECT AVG(b2.pages)
    FROM books b2
    WHERE b2.category_id = b.category_id
)
ORDER BY c.category_name, b.pages DESC;

-- 7. FROM ішіндегі ішкі сұраныс: әр филиалдың қарыз үлесі
SELECT t.branch_name,
       t.borrow_count,
       ROUND(100.0 * t.borrow_count / SUM(t.borrow_count) OVER (), 1) AS percent_of_all
FROM (
    SELECT br.branch_name, COUNT(b.borrowing_id) AS borrow_count
    FROM borrowings b
    JOIN book_copies bc ON bc.copy_id = b.copy_id
    JOIN branches br ON br.branch_id = bc.branch_id
    GROUP BY br.branch_name
) t
ORDER BY t.borrow_count DESC;

-- 7a. ANY: кез келген блокталған оқырманнан көбірек айыппұл төлеген оқырмандар
SELECT reader_id, SUM(fine_amount) AS total_fines
FROM fines
GROUP BY reader_id
HAVING SUM(fine_amount) > ANY (
    SELECT SUM(fine_amount)
    FROM fines f2
    JOIN readers r2 ON r2.reader_id = f2.reader_id
    WHERE r2.status = 'blocked'
    GROUP BY f2.reader_id
)
ORDER BY total_fines DESC
LIMIT 10;

-- 8. CTE: ең көп оқылатын 5 кітап және олардың қолжетімді даналары
WITH top_books AS (
    SELECT bc.book_id, COUNT(*) AS borrows
    FROM borrowings b
    JOIN book_copies bc ON bc.copy_id = b.copy_id
    GROUP BY bc.book_id
    ORDER BY borrows DESC
    LIMIT 5
)
SELECT bk.title,
       tb.borrows,
       (SELECT COUNT(*) FROM book_copies c
        WHERE c.book_id = tb.book_id AND c.status = 'available') AS available_copies
FROM top_books tb
JOIN books bk ON bk.book_id = tb.book_id
ORDER BY tb.borrows DESC;

-- 9. Қазір бірде-бір қолжетімді данасы жоқ кітаптар (брондауға лайық)
SELECT b.book_id, b.title
FROM books b
WHERE NOT EXISTS (
    SELECT 1 FROM book_copies bc
    WHERE bc.book_id = b.book_id AND bc.status = 'available'
);
