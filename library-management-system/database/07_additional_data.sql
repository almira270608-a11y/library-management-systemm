-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM (CASE 08)
-- 07. ADDITIONAL DATA (оқытушы талаптарына дейін толықтыру)
-- ------------------------------------------
-- Бұл файл 06_final_test_data.sql-дан КЕЙІН орындалады.
-- Мақсаты: көлемді PDF талаптарына жеткізу
--   readers 100-300, borrowings 300-1000, payments 200-700,
--   books/authors/employees/reservations 30-200 және
--   returns, fines, payments кестелерін borrowings-пен үйлестіру.
-- ==========================================

SELECT setseed(0.08);   -- random() нәтижелері қайталанатындай

BEGIN;

-- ------------------------------------------
-- 1. Қосымша қызметкерлер (8 -> 16)
-- ------------------------------------------
INSERT INTO employees (branch_id, first_name, last_name, position, phone, email, hire_date, salary) VALUES
(2, 'Жанар',   'Тұрсынова',  'librarian', '+77011110009', 'zh.tursynova@library.kz', '2022-03-01', 240000),
(3, 'Марат',   'Әлімов',     'manager',   '+77011110010', 'm.alimov@library.kz',     '2018-09-15', 330000),
(3, 'Динара',  'Қайратова',  'assistant', '+77011110011', 'd.kairatova@library.kz',  '2023-01-10', 185000),
(4, 'Айдос',   'Нұрпейісов', 'librarian', '+77011110012', 'a.nurpeisov@library.kz',  '2020-10-05', 245000),
(4, 'Гүлмира', 'Сәрсенова',  'assistant', '+77011110013', 'g.sarsenova@library.kz',  '2023-06-12', 180000),
(5, 'Ермек',   'Дәулетов',   'manager',   '+77011110014', 'e.dauletov@library.kz',   '2019-04-22', 335000),
(5, 'Томирис', 'Бекенова',   'assistant', '+77011110015', 't.bekenova@library.kz',   '2024-02-01', 185000),
(2, 'Руслан',  'Омаров',     'assistant', '+77011110016', 'r.omarov@library.kz',     '2024-05-20', 180000);

-- ------------------------------------------
-- 2. Қосымша баспалар (8 -> 12)
-- ------------------------------------------
INSERT INTO publishers (publisher_name, country, city, founded_year) VALUES
('Қазақ энциклопедиясы', 'Kazakhstan', 'Almaty', 1972),
('Азбука', 'Russia', 'Saint Petersburg', 1995),
('Bloomsbury', 'UK', 'London', 1986),
('Simon & Schuster', 'USA', 'New York', 1924);

-- ------------------------------------------
-- 3. Қосымша авторлар (15 -> 30)
-- ------------------------------------------
INSERT INTO authors (first_name, last_name, nationality, birth_year, death_year) VALUES
('Ілияс',   'Есенберлин',        'Kazakh',   1915, 1983),   -- 16
('Мұхтар',  'Мағауин',           'Kazakh',   1940, NULL),   -- 17
('Сәкен',   'Сейфуллин',         'Kazakh',   1894, 1938),   -- 18
('Антуан',  'де Сент-Экзюпери',  'French',   1900, 1944),   -- 19
('Михаил',  'Булгаков',          'Russian',  1891, 1940),   -- 20
('Александр','Пушкин',           'Russian',  1799, 1837),   -- 21
('Антон',   'Чехов',             'Russian',  1860, 1904),   -- 22
('Артур',   'Конан Дойл',        'British',  1859, 1930),   -- 23
('Жюль',    'Верн',              'French',   1828, 1905),   -- 24
('Айзек',   'Азимов',            'American', 1920, 1992),   -- 25
('Стивен',  'Хокинг',            'British',  1942, 2018),   -- 26
('Юваль Ной','Харари',           'Israeli',  1976, NULL),   -- 27
('Дейл',    'Карнеги',           'American', 1888, 1955),   -- 28
('Даниэль', 'Канеман',           'Israeli',  1934, 2024),   -- 29
('Пауло',   'Коэльо',            'Brazilian',1947, NULL);   -- 30

-- ------------------------------------------
-- 4. Қосымша кітаптар (15 -> 40), book_id = 16..40
-- ------------------------------------------
INSERT INTO books (title, isbn, publisher_id, category_id, publication_year, language, pages) VALUES
('Көшпенділер',                       '978-601-02-0016-1', 2,  2, 2016, 'Kazakh',  700),  -- 16
('Алтын Орда',                        '978-601-02-0017-8', 1,  2, 2018, 'Kazakh',  640),  -- 17
('Аласапыран',                        '978-601-02-0018-5', 2,  2, 2017, 'Kazakh',  380),  -- 18
('Тар жол, тайғақ кешу',              '978-601-02-0019-2', 2,  2, 2015, 'Kazakh',  330),  -- 19
('Кішкентай ханзада',                 '978-601-02-0020-8', 3,  6, 2019, 'Kazakh',  120),  -- 20
('Мастер и Маргарита',                '978-601-02-0021-5', 7,  1, 2020, 'Russian', 480),  -- 21
('Собачье сердце',                    '978-601-02-0022-2', 6,  1, 2018, 'Russian', 160),  -- 22
('Евгений Онегин',                    '978-601-02-0023-9', 6,  8, 2019, 'Russian', 224),  -- 23
('Вишнёвый сад',                      '978-601-02-0024-6', 7,  1, 2017, 'Russian',  96),  -- 24
('The Adventures of Sherlock Holmes', '978-601-02-0025-3', 4,  4, 2015, 'English', 307),  -- 25
('Путешествие к центру Земли',        '978-601-02-0026-0', 6,  3, 2018, 'Russian', 352),  -- 26
('Я, робот',                          '978-601-02-0027-7', 7,  3, 2019, 'Russian', 320),  -- 27
('Краткая история времени',           '978-601-02-0028-4', 7,  7, 2018, 'Russian', 256),  -- 28
('Sapiens',                           '978-601-02-0029-1', 4,  5, 2019, 'English', 464),  -- 29
('Homo Deus',                         '978-601-02-0030-7', 4,  5, 2020, 'English', 450),  -- 30
('Достарды қалай табуға болады',      '978-601-02-0031-4', 1, 10, 2020, 'Kazakh',  320),  -- 31
('Thinking, Fast and Slow',           '978-601-02-0032-1', 4, 10, 2018, 'English', 499),  -- 32
('Алхимик',                           '978-601-02-0033-8', 7,  1, 2016, 'Russian', 224),  -- 33
('Ақ кеме',                           '978-601-02-0034-5', 2,  2, 2017, 'Kazakh',  190),  -- 34
('Жәмила',                            '978-601-02-0035-2', 2,  2, 2016, 'Kazakh',  128),  -- 35
('Ғасырдан да ұзақ күн',              '978-601-02-0036-9', 1,  2, 2018, 'Kazakh',  400),  -- 36
('Анна Каренина',                     '978-601-02-0037-6', 7,  1, 2019, 'Russian', 864),  -- 37
('Братья Карамазовы',                 '978-601-02-0038-3', 7,  1, 2018, 'Russian', 824),  -- 38
('The Old Man and the Sea',           '978-601-02-0039-0', 5,  1, 2016, 'English', 127),  -- 39
('Сто лет одиночества',               '978-601-02-0040-6', 6,  1, 2019, 'Russian', 480);  -- 40

INSERT INTO book_authors (book_id, author_id, author_order) VALUES
(16,16,1),(17,16,1),(18,17,1),(19,18,1),(20,19,1),(21,20,1),(22,20,1),(23,21,1),
(24,22,1),(25,23,1),(26,24,1),(27,25,1),(28,26,1),(29,27,1),(30,27,1),(31,28,1),
(32,29,1),(33,30,1),(34,15,1),(35,15,1),(36,15,1),(37,5,1),(38,6,1),(39,12,1),(40,13,1);

-- ------------------------------------------
-- 5. Жаңа кітаптардың даналары (әрқайсысына 3 дана)
-- ------------------------------------------
INSERT INTO book_copies (book_id, branch_id, inventory_number, status, condition, acquisition_date, price, location_shelf)
SELECT
    b.book_id,
    1 + ((b.book_id + k) % 5),
    'INV-' || LPAD(b.book_id::text, 3, '0') || '-' || LPAD(k::text, 3, '0'),
    'available',
    (ARRAY['new','good','good','fair'])[1 + ((b.book_id + k) % 4)],
    DATE '2021-01-01' + ((b.book_id * 37 + k * 91) % 1800),
    1500 + (b.pages / 100) * 400,
    'N-' || LPAD(b.book_id::text, 2, '0') || '-' || k
FROM books b
CROSS JOIN generate_series(1, 3) AS k
WHERE b.book_id BETWEEN 16 AND 40;

-- ------------------------------------------
-- 6. Қосымша оқырмандар (95 -> 140)
-- ------------------------------------------
INSERT INTO readers (card_number, first_name, last_name, date_of_birth, gender, phone, registration_date, status, branch_id)
SELECT
    'R-2025-' || LPAD(g::text, 4, '0'),
    (ARRAY['Арман','Бекзат','Дана','Жасмин','Ерасыл','Қайрат','Мөлдір','Нұрболат','Сымбат','Тимур',
           'Шынар','Аружан','Әлихан','Данияр','Ләззат'])[1 + (g % 15)],
    (ARRAY['Қайратов','Сүлейменов','Тоқтаров','Әбдіров','Назарбеков','Мырзағали','Серікбаев','Қуаныш',
           'Оспанов','Жүнісов','Байзақов','Темірбеков','Нұрсейітов'])[1 + ((g * 5) % 13)],
    DATE '1975-01-01' + ((g * 211) % 11000),
    CASE WHEN g % 2 = 0 THEN 'M' ELSE 'F' END,
    '+7702' || LPAD((2000000 + g * 137)::text, 7, '0'),
    DATE '2024-11-01' + ((g * 14) % 700),
    'active',
    1 + (g % 5)
FROM generate_series(1, 45) AS g;

-- ------------------------------------------
-- 7. Қосымша қарыздар (+170)
--    ~70% қайтарылған, ~20% белсенді, ~10% мерзімі өткен, 4 дана жоғалған
-- ------------------------------------------
INSERT INTO borrowings (copy_id, reader_id, employee_id, borrow_date, due_date, return_date, status)
WITH gen AS (
    SELECT
        g,
        CASE WHEN g % 3 < 2 THEN 14 ELSE 21 END AS loan,
        CASE
            WHEN g % 37 = 0           THEN 80 + (g % 100)      -- жоғалған
            WHEN g % 10 IN (7, 8)     THEN (g % 12)            -- жақында алынған (белсенді)
            WHEN g % 10 = 9           THEN 25 + (g % 60)       -- мерзімі өткен
            ELSE 10 + (g * 13) % 330                           -- қайтарылған
        END AS ago
    FROM generate_series(1, 170) AS g
)
SELECT
    c.copy_id,
    r.reader_id,
    e.employee_id,
    CURRENT_DATE - gen.ago,
    CURRENT_DATE - gen.ago + gen.loan,
    CASE
        WHEN gen.g % 37 = 0 OR gen.g % 10 IN (7, 8, 9) THEN NULL
        WHEN gen.g % 6 = 0 THEN LEAST(CURRENT_DATE, CURRENT_DATE - gen.ago + gen.loan + 1 + (gen.g % 25))
        ELSE LEAST(CURRENT_DATE, CURRENT_DATE - gen.ago + 1 + (gen.g * 5) % gen.loan)
    END,
    CASE
        WHEN gen.g % 37 = 0       THEN 'lost'
        WHEN gen.g % 10 IN (7, 8) THEN 'active'
        WHEN gen.g % 10 = 9       THEN 'overdue'
        ELSE 'returned'
    END
FROM gen
CROSS JOIN LATERAL (
    SELECT copy_id FROM book_copies
    WHERE copy_id <> 0 AND gen.g > 0
    ORDER BY random() LIMIT 1
) c
CROSS JOIN LATERAL (
    SELECT reader_id FROM readers
    WHERE status = 'active'
      AND registration_date <= CURRENT_DATE - gen.ago
    ORDER BY random() LIMIT 1
) r
CROSS JOIN LATERAL (
    SELECT employee_id FROM employees
    WHERE gen.g > 0
    ORDER BY random() LIMIT 1
) e;

-- ------------------------------------------
-- 8. Деректерді үйлестіру (consistency)
-- ------------------------------------------
-- 8.0 Бір данада бірнеше ашық қарыз болмауы керек: ескілерін қайтарылған деп белгілейміз
UPDATE borrowings b
SET return_date = LEAST(b.due_date, CURRENT_DATE),
    status = 'returned'
WHERE b.return_date IS NULL
  AND b.status IN ('active', 'overdue')
  AND EXISTS (
      SELECT 1 FROM borrowings b2
      WHERE b2.copy_id = b.copy_id
        AND b2.return_date IS NULL
        AND b2.status IN ('active', 'overdue')
        AND (b2.borrow_date > b.borrow_date
             OR (b2.borrow_date = b.borrow_date AND b2.borrowing_id > b.borrowing_id))
  );

-- 8.1 Мерзімі өтіп кеткен, бірақ 'active' болып тұрған қарыздар -> 'overdue'
UPDATE borrowings
SET status = 'overdue'
WHERE status = 'active'
  AND return_date IS NULL
  AND due_date < CURRENT_DATE;

-- 8.2 Кітап даналарының статусын қарыздармен сәйкестендіру
UPDATE book_copies bc
SET status = 'borrowed'
WHERE bc.status IN ('available', 'reserved')
  AND EXISTS (SELECT 1 FROM borrowings b
              WHERE b.copy_id = bc.copy_id
                AND b.return_date IS NULL
                AND b.status IN ('active', 'overdue'));

UPDATE book_copies bc
SET status = 'available'
WHERE bc.status = 'borrowed'
  AND NOT EXISTS (SELECT 1 FROM borrowings b
                  WHERE b.copy_id = bc.copy_id
                    AND b.return_date IS NULL
                    AND b.status IN ('active', 'overdue'));

UPDATE book_copies bc
SET status = 'lost'
WHERE EXISTS (SELECT 1 FROM borrowings b
              WHERE b.copy_id = bc.copy_id AND b.status = 'lost');

-- ------------------------------------------
-- 9. Returns: әр қайтарылған қарызға бір жазба
-- ------------------------------------------
INSERT INTO returns (borrowing_id, return_date, employee_id, condition_on_return, notes)
SELECT
    b.borrowing_id,
    b.return_date,
    (SELECT employee_id FROM employees ORDER BY random() LIMIT 1),
    CASE
        WHEN b.borrowing_id % 17 = 0 THEN 'poor'
        WHEN b.borrowing_id % 5  = 0 THEN 'fair'
        ELSE 'good'
    END,
    CASE WHEN b.return_date > b.due_date THEN 'Мерзімнен кеш қайтарылды' END
FROM borrowings b
WHERE b.return_date IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM returns r WHERE r.borrowing_id = b.borrowing_id);

-- ------------------------------------------
-- 10. Fines
-- ------------------------------------------
-- 10.1 Кеш қайтарылған кітаптар үшін (тәулігіне 50 тг)
INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
SELECT
    b.borrowing_id,
    b.reader_id,
    (b.return_date - b.due_date) * 50,
    'overdue',
    b.return_date,
    CASE WHEN b.borrowing_id % 10 < 6 THEN 'paid'
         WHEN b.borrowing_id % 10 < 9 THEN 'unpaid'
         ELSE 'waived' END,
    b.return_date - b.due_date
FROM borrowings b
WHERE b.return_date > b.due_date
  AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.borrowing_id = b.borrowing_id AND f.fine_reason = 'overdue');

-- 10.2 Зақымдалған кітаптар үшін
INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
SELECT
    b.borrowing_id,
    b.reader_id,
    1500,
    'damaged',
    r.return_date,
    CASE WHEN b.borrowing_id % 3 = 0 THEN 'unpaid' ELSE 'paid' END,
    0
FROM returns r
JOIN borrowings b ON b.borrowing_id = r.borrowing_id
WHERE r.condition_on_return = 'poor'
  AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.borrowing_id = b.borrowing_id AND f.fine_reason = 'damaged');

-- 10.3 Жоғалған кітаптар үшін (кітап бағасы + 1000 тг өңдеу ақысы)
INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
SELECT
    b.borrowing_id,
    b.reader_id,
    COALESCE(bc.price, 3000) + 1000,
    'lost',
    b.due_date + 30,
    CASE WHEN b.borrowing_id % 2 = 0 THEN 'paid' ELSE 'unpaid' END,
    30
FROM borrowings b
JOIN book_copies bc ON bc.copy_id = b.copy_id
WHERE b.status = 'lost'
  AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.borrowing_id = b.borrowing_id AND f.fine_reason = 'lost');

-- ------------------------------------------
-- 11. Payments
-- ------------------------------------------
-- 11.1 Төленген айыппұлдар үшін төлем жазбасы
INSERT INTO payments (reader_id, fine_id, amount, payment_date, payment_method, employee_id, receipt_number, notes)
SELECT
    f.reader_id,
    f.fine_id,
    f.fine_amount,
    LEAST(CURRENT_TIMESTAMP, f.fine_date::timestamp + ((f.fine_id % 5) || ' days')::interval + INTERVAL '11 hours'),
    (ARRAY['cash','card','online','transfer'])[1 + (f.fine_id % 4)],
    1 + (f.fine_id % 16),
    'RCP-F-' || LPAD(f.fine_id::text, 5, '0'),
    'Айыппұл төлемі'
FROM fines f
WHERE f.status = 'paid'
  AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.fine_id = f.fine_id);

-- 11.2 Оқырман билетін ашу жарнасы (fine_id = NULL)
INSERT INTO payments (reader_id, fine_id, amount, payment_date, payment_method, employee_id, receipt_number, notes)
SELECT
    r.reader_id,
    NULL,
    2000,
    r.registration_date::timestamp + INTERVAL '10 hours',
    (ARRAY['cash','card','online'])[1 + (r.reader_id % 3)],
    1 + (r.reader_id % 16),
    'RCP-M-' || r.card_number,
    'Оқырман билетін ашу жарнасы'
FROM readers r
WHERE NOT EXISTS (SELECT 1 FROM payments p WHERE p.reader_id = r.reader_id AND p.fine_id IS NULL);

-- 11.3 Билетті жыл сайын жаңарту (бір жылдан асқан оқырмандардың жартысы)
INSERT INTO payments (reader_id, fine_id, amount, payment_date, payment_method, employee_id, receipt_number, notes)
SELECT
    r.reader_id,
    NULL,
    1000,
    (r.registration_date + 365)::timestamp + INTERVAL '12 hours',
    (ARRAY['cash','card','online'])[1 + ((r.reader_id + 1) % 3)],
    1 + (r.reader_id % 16),
    'RCP-R-' || r.card_number,
    'Билетті жаңарту'
FROM readers r
WHERE r.registration_date + 365 <= CURRENT_DATE
  AND r.reader_id % 2 = 0;

-- ------------------------------------------
-- 12. Қосымша брондаулар (43 -> 83)
-- ------------------------------------------
INSERT INTO reservations (book_id, reader_id, branch_id, reservation_date, expiry_date, status, notified)
SELECT
    1 + (g % 40),
    (SELECT reader_id FROM readers WHERE status = 'active' ORDER BY random() LIMIT 1),
    1 + (g % 5),
    CURRENT_DATE - (g % 45),
    CURRENT_DATE - (g % 45) + 7,
    CASE
        WHEN g % 45 < 7 THEN 'pending'
        ELSE (ARRAY['fulfilled','fulfilled','cancelled','expired'])[1 + (g % 4)]
    END,
    g % 3 = 0
FROM generate_series(1, 40) AS g;

-- ------------------------------------------
-- 13. Төленбеген айыппұлы көп оқырмандарды бұғаттау
-- ------------------------------------------
UPDATE readers
SET status = 'blocked'
WHERE reader_id IN (
    SELECT reader_id FROM fines
    WHERE status = 'unpaid'
    GROUP BY reader_id
    HAVING SUM(fine_amount) >= 3000
);

COMMIT;

-- Статистика
SELECT 'readers' AS table_name, COUNT(*) FROM readers
UNION ALL SELECT 'books', COUNT(*) FROM books
UNION ALL SELECT 'authors', COUNT(*) FROM authors
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'book_copies', COUNT(*) FROM book_copies
UNION ALL SELECT 'borrowings', COUNT(*) FROM borrowings
UNION ALL SELECT 'returns', COUNT(*) FROM returns
UNION ALL SELECT 'reservations', COUNT(*) FROM reservations
UNION ALL SELECT 'fines', COUNT(*) FROM fines
UNION ALL SELECT 'payments', COUNT(*) FROM payments;
