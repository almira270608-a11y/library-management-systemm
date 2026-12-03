-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 06. FINAL / ADDITIONAL TEST DATA
-- Көбірек оқырмандар, қарыздар, айыппұлдар
-- ==========================================

SELECT setseed(0.06);   -- random() нәтижелері қайталанатындай

BEGIN;

-- Қосымша оқырмандар (жалпы ~50+)
INSERT INTO readers (card_number, first_name, last_name, date_of_birth, gender, phone, registration_date, status, branch_id)
SELECT 
    'R-2024-' || LPAD((15 + g)::text, 4, '0'),
    (ARRAY['Алибек','Бақытжан','Гүлнәз','Дәулет','Ержан','Жанат','Зере','Ильяс','Кәрім','Лейла',
            'Мәдина','Нұрсұлтан','Олжас','Пәруаз','Раушан','Сәкен','Тұрсын','Ұлжан','Фатима','Хадиша'])[1 + (g % 20)],
    (ARRAY['Ахметов','Бекболатов','Ғалымов','Дүйсенов','Есенов','Жақыпов','Зейнуллин','Иманов','Қалиев','Логинов',
            'Мұхамедов','Нұрғалиев','Омаров','Пірәлиев','Рахметов','Сейітов','Төлеуов','Үмбетов','Файзуллин','Хасенов'])[1 + ((g*3) % 20)],
    DATE '1985-01-01' + ((g * 137) % 10000),
    CASE WHEN g % 2 = 0 THEN 'M' ELSE 'F' END,
    '+7701' || LPAD((1000000 + g*111)::text, 7, '0'),
    DATE '2020-01-01' + ((g * 40) % 1800),
    CASE WHEN g % 15 = 0 THEN 'blocked' ELSE 'active' END,
    1 + (g % 5)
FROM generate_series(1, 80) AS g;

-- Қосымша кітап даналары
INSERT INTO book_copies (book_id, branch_id, inventory_number, status, condition, acquisition_date, price)
SELECT 
    1 + (g % 15),
    1 + (g % 5),
    'INV-EXTRA-' || LPAD(g::text, 4, '0'),
    (ARRAY['available','available','available','borrowed','reserved'])[1 + (g % 5)],
    (ARRAY['new','good','good','fair'])[1 + (g % 4)],
    DATE '2018-01-01' + ((g * 50) % 2500),
    1500 + (g % 40) * 100
FROM generate_series(1, 120) AS g;

-- Қосымша қарыздар (borrowings)
INSERT INTO borrowings (copy_id, reader_id, employee_id, borrow_date, due_date, return_date, status)
SELECT 
    c.copy_id,
    r.reader_id,
    e.employee_id,
    CURRENT_DATE - ((g % 90) + 5),
    CURRENT_DATE - ((g % 90) + 5) + 14,
    CASE WHEN g % 3 = 0 THEN CURRENT_DATE - ((g % 30)) ELSE NULL END,
    CASE 
        WHEN g % 3 = 0 THEN 'returned'
        WHEN g % 7 = 0 THEN 'overdue'
        ELSE 'active'
    END
FROM generate_series(1, 200) AS g
CROSS JOIN LATERAL (
    SELECT copy_id FROM book_copies WHERE g > 0 ORDER BY random() LIMIT 1   -- g > 0: әр жол үшін қайта есептелуі үшін
) c
CROSS JOIN LATERAL (
    SELECT reader_id FROM readers WHERE status = 'active' AND g > 0 ORDER BY random() LIMIT 1
) r
CROSS JOIN LATERAL (
    SELECT employee_id FROM employees WHERE g > 0 ORDER BY random() LIMIT 1
) e;

-- Айыппұлдар (overdue үшін)
INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
SELECT 
    b.borrowing_id,
    b.reader_id,
    GREATEST(100, (CURRENT_DATE - b.due_date) * 50),
    'overdue',
    CURRENT_DATE - (random()*10)::int,
    CASE WHEN random() < 0.4 THEN 'paid' ELSE 'unpaid' END,
    CURRENT_DATE - b.due_date
FROM borrowings b
WHERE b.status = 'overdue' AND b.due_date < CURRENT_DATE
LIMIT 80;

-- Төлемдер
INSERT INTO payments (reader_id, fine_id, amount, payment_date, payment_method, employee_id, receipt_number)
SELECT 
    f.reader_id,
    f.fine_id,
    f.fine_amount,
    f.fine_date + ((random()*5)::int),
    (ARRAY['cash','card','online'])[1 + (random()*2)::int],
    (SELECT employee_id FROM employees ORDER BY random() LIMIT 1),
    'RCP-AUTO-' || LPAD(f.fine_id::text, 5, '0')
FROM fines f
WHERE f.status = 'paid'
LIMIT 40;

-- Қосымша брондаулар
INSERT INTO reservations (book_id, reader_id, branch_id, reservation_date, expiry_date, status)
SELECT 
    1 + (g % 15),
    (SELECT reader_id FROM readers WHERE status='active' ORDER BY random() LIMIT 1),
    1 + (g % 5),
    CURRENT_DATE - (g % 20),
    CURRENT_DATE - (g % 20) + 7,
    (ARRAY['pending','pending','fulfilled','cancelled','expired'])[1 + (g % 5)]
FROM generate_series(1, 40) AS g;

COMMIT;

-- Статистика
SELECT 'readers' AS table_name, COUNT(*) FROM readers
UNION ALL SELECT 'book_copies', COUNT(*) FROM book_copies
UNION ALL SELECT 'borrowings', COUNT(*) FROM borrowings
UNION ALL SELECT 'fines', COUNT(*) FROM fines
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reservations', COUNT(*) FROM reservations;
