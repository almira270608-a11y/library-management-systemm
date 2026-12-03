# DATABASE DOCUMENTATION
## Library Management System (CASE 08)

### 1. Жалпы сипаттама

Деректер қоры қалалық кітапханалар желісінің (Алматы, Шымкент, Астана) жұмысын сипаттайды: оқырмандар, кітап каталогы, кітап даналары, қарызға беру және қайтару, брондау, айыппұл және төлемдер.

- ДҚБЖ: PostgreSQL
- Кесте саны: 14
- Foreign key саны: 21
- Байланыс түрлері: 1:M және M:M (`books` ↔ `authors` арасында `book_authors` аралық кестесі арқылы), 1:1 (`borrowings` ↔ `returns`)

### 2. ER диаграммасы

![ERD](erd.png)

Диаграмма көзі: [erd.mmd](erd.mmd) (Mermaid).

### 3. Кестелер сипаттамасы

| № | Кесте | Мақсаты | Негізгі бағандар | Байланыстар |
|---|---|---|---|---|
| 1 | branches | Кітапхана филиалдары | branch_id, branch_name, city, opening_hours | — |
| 2 | employees | Қызметкерлер | employee_id, branch_id, position, hire_date, salary | branches |
| 3 | readers | Оқырмандар | reader_id, card_number (UNIQUE), status, registration_date, branch_id | branches |
| 4 | publishers | Баспалар | publisher_id, publisher_name, country | — |
| 5 | categories | Категориялар | category_id, category_name (UNIQUE) | — |
| 6 | authors | Авторлар | author_id, first_name, last_name, birth_year, death_year | — |
| 7 | books | Кітап атаулары | book_id, title, isbn (UNIQUE), publication_year, pages | publishers, categories |
| 8 | book_authors | Кітап-автор (M:M) | (book_id, author_id) құрама PK, author_order | books, authors |
| 9 | book_copies | Физикалық даналар | copy_id, inventory_number (UNIQUE), status, condition, price | books, branches |
| 10 | borrowings | Қарызға беру | borrowing_id, borrow_date, due_date, return_date, status | book_copies, readers, employees |
| 11 | reservations | Брондаулар | reservation_id, reservation_date, expiry_date, status | books, readers, branches |
| 12 | returns | Қайтарулар | return_id, borrowing_id (UNIQUE), return_date, condition_on_return | borrowings, employees |
| 13 | fines | Айыппұлдар | fine_id, fine_amount, fine_reason, status, days_overdue | borrowings, readers |
| 14 | payments | Төлемдер | payment_id, amount, payment_method, fine_id (NULL болса билет жарнасы) | readers, fines, employees |

### 4. Статус мәндері

| Баған | Рұқсат етілген мәндер |
|---|---|
| readers.status | active, blocked, inactive |
| book_copies.status | available, borrowed, reserved, maintenance, lost, written_off |
| book_copies.condition | new, good, fair, poor |
| borrowings.status | active, returned, overdue, lost |
| reservations.status | pending, fulfilled, cancelled, expired |
| fines.status | unpaid, paid, waived |
| fines.fine_reason | overdue, damaged, lost |
| payments.payment_method | cash, card, online, transfer |

### 5. Шектеулер (constraints)

- **PRIMARY KEY**: әр кестеде бар (`book_authors` кестесінде құрама кілт).
- **FOREIGN KEY**: `03_primary_foreign_keys.sql` ішінде.
- **UNIQUE**: `readers.card_number`, `books.isbn`, `book_copies.inventory_number`, `categories.category_name`, `returns.borrowing_id`.
- **NOT NULL**: міндетті өрістер (аты, күндер, соманың өзі).
- **DEFAULT**: статустар, `registration_date`, `borrow_date`, `payment_method`.
- **CHECK**: статустардың мәндері, `due_date >= borrow_date`, `return_date >= borrow_date`, `fine_amount > 0`, `amount > 0`, жарамды жарияланған жыл, `death_year >= birth_year`, `expiry_date >= reservation_date`.

### 6. Бизнес-ережелер

| Ереже | Мәні |
|---|---|
| Оқу мерзімі | 14 күн (өзгертуге болады) |
| Бір оқырманның ашық қарыз лимиті | 5 |
| Кешіктіру айыппұлы | 50 тг / күн |
| Зақымдалған кітап айыппұлы | 1 500 тг |
| Жоғалған кітап айыппұлы | кітап бағасы + 1 000 тг |
| Қарыз беруге тыйым | оқырман active емес немесе төленбеген айыппұлы 3 000 тг-ден асады |
| Бронь мерзімі | 7 күн, тек қолжетімді данасы жоқ кітапқа |
| Оқырман билетін ашу жарнасы | 2 000 тг, жаңарту 1 000 тг |

### 7. Көлем

| Кесте | Жазба саны | Оқытушы талабы |
|---|---|---|
| branches | 5 | анықтамалық |
| categories | 10 | 10–30 |
| publishers | 12 | 10–30 |
| employees | 16 | 10–30 |
| readers | 140 | 100–300 |
| authors | 30 | 30–200 |
| books | 40 | 30–200 |
| book_authors | 40 | — |
| book_copies | 217 | — |
| borrowings | 380 | 300–1000 |
| returns | 267 | — |
| reservations | 83 | 30–200 |
| fines | 102 | 30–200 |
| payments | 264 | 200–700 |

### 8. Файлдарды орындау реті

```text
database/01_create_tables.sql
database/03_primary_foreign_keys.sql
database/04_constraints.sql
database/05_indexes.sql
database/02_insert_data.sql
database/06_final_test_data.sql
database/07_additional_data.sql
business_logic/02_fine_calculation.sql
business_logic/01_borrow_return.sql
business_logic/03_reservation.sql
business_logic/04_inventory.sql
queries/01 ... 09
analytics/01 ... 04
```

Таза базадан бастау үшін алдымен:

```sql
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
```

### 9. Құрылған объектілер

| Түрі | Аты | Файл |
|---|---|---|
| VIEW | v_available_books, v_active_borrowings, v_reader_summary | queries/07_views.sql |
| FUNCTION | calculate_overdue_fine | business_logic/02_fine_calculation.sql |
| FUNCTION | get_reader_active_loans, get_book_available_copies, get_reader_unpaid_fines, get_book_authors | queries/08_procedures_functions.sql |
| PROCEDURE | pay_fine | queries/08_procedures_functions.sql |
| PROCEDURE | borrow_book, return_book | business_logic/01_borrow_return.sql |
| FUNCTION / PROCEDURE | create_reservation, expire_old_reservations | business_logic/03_reservation.sql |
| PROCEDURE / FUNCTION | write_off_copy, branch_inventory_report | business_logic/04_inventory.sql |

Процедуралардың тест блоктары `BEGIN ... ROLLBACK` ішінде жазылған, сондықтан деректерді өзгертпейді.

### 10. Белгілі шектеулер

- ISBN мәндері мен кейбір кітап басылымдарының деректері тест үшін шартты түрде жазылған.
- Түпнұсқа `02_insert_data.sql` ішіндегі 3-айыппұлға екі төлем жазылған (150 тг × 2), сондықтан айыппұл төлемдерінің жалпы сомасы (108 150 тг) төленген айыппұлдар сомасынан (108 000 тг) 150 тг артық.
