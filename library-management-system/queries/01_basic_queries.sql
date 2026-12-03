-- ==========================================
-- 01. BASIC QUERIES (SELECT, DISTINCT, ORDER BY, LIMIT)
-- ==========================================

-- 1. Барлық белсенді филиалдар
SELECT branch_id, branch_name, city, phone
FROM branches
WHERE is_active = TRUE
ORDER BY city, branch_name;

-- 2. Барлық оқырмандар (DISTINCT status)
SELECT DISTINCT status FROM readers;

-- 3. Соңғы тіркелген 10 оқырман
SELECT card_number, first_name, last_name, registration_date, status
FROM readers
ORDER BY registration_date DESC
LIMIT 10;

-- 4. Кітаптар тізімі (атауы бойынша)
SELECT book_id, title, publication_year, language
FROM books
WHERE is_active = TRUE
ORDER BY title
LIMIT 20;

-- 5. Авторлар (ұлты бойынша)
SELECT author_id, first_name || ' ' || last_name AS full_name, nationality, birth_year
FROM authors
ORDER BY nationality, last_name;

-- 6. Қолжетімді кітап даналары
SELECT inventory_number, status, condition, location_shelf
FROM book_copies
WHERE status = 'available'
ORDER BY inventory_number
LIMIT 15;

-- 7. Белсенді қарыздар
SELECT borrowing_id, borrow_date, due_date, status
FROM borrowings
WHERE status = 'active'
ORDER BY due_date;

-- 8. Айыппұлдар (төленбеген)
SELECT fine_id, fine_amount, fine_reason, fine_date, status
FROM fines
WHERE status = 'unpaid'
ORDER BY fine_amount DESC;
