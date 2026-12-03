-- ==========================================
-- 02. FILTERING (WHERE, AND, OR, NOT, BETWEEN, IN, LIKE)
-- ==========================================

-- 1. Алматыдағы филиалдар
SELECT * FROM branches
WHERE city = 'Алматы';

-- 2. 1990 жылдан кейін туған оқырмандар
SELECT card_number, first_name, last_name, date_of_birth
FROM readers
WHERE date_of_birth BETWEEN '1990-01-01' AND '2010-12-31'
ORDER BY date_of_birth;

-- 3. Қазақ әдебиеті немесе Классика
SELECT b.title, c.category_name
FROM books b
JOIN categories c ON b.category_id = c.category_id
WHERE c.category_name IN ('Қазақ әдебиеті', 'Классикалық әдебиет');

-- 4. Аты "А" әрпінен басталатын оқырмандар
SELECT first_name, last_name, card_number
FROM readers
WHERE first_name LIKE 'А%' OR last_name LIKE 'А%';

-- 5. 2018-2022 жылдары шыққан кітаптар
SELECT title, publication_year
FROM books
WHERE publication_year BETWEEN 2018 AND 2022
ORDER BY publication_year DESC;

-- 6. Overdue емес және active емес қарыздар
SELECT borrowing_id, status, due_date
FROM borrowings
WHERE status NOT IN ('active', 'overdue');

-- 7. Көп шартты сүзу: белсенді + Алматы + 2023-тен кейін тіркелген
SELECT r.card_number, r.first_name, r.last_name, b.city
FROM readers r
JOIN branches b ON r.branch_id = b.branch_id
WHERE r.status = 'active'
  AND b.city = 'Алматы'
  AND r.registration_date >= '2023-01-01';

-- 8. Айыппұл 500-ден жоғары және төленбеген
SELECT fine_id, reader_id, fine_amount, fine_reason
FROM fines
WHERE fine_amount > 500 AND status = 'unpaid'
ORDER BY fine_amount DESC;
