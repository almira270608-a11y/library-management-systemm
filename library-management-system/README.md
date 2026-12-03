# 📚 Library Management System

Қалалық кітапханалар желісінің цифрлық каталогы мен басқару жүйесі (CASE 08).

PostgreSQL негізінде жасалған толыққанды реляциялық деректер қоры жобасы.

## 📌 Жоба сипаттамасы

Library Management System — қалалық кітапханалар желісін басқаруға арналған деректер базасы. Жүйе оқырмандарды, кітаптарды, авторларды, кітап даналарын, қарызға беру/қайтару процестерін, айыппұлдарды және төлемдерді есепке алады.

## 🎯 Жоба мақсаттары

- Реляциялық деректер қорын жобалау және құру
- Оқырман билетін ашу және басқару
- Кітап беру / қайтару процестерін автоматтандыру
- Уақыты өткен кітаптарға айыппұл есептеу
- Кітап даналарын түгендеу және инвентаризация
- Аналитикалық есептер әзірлеу (ең көп оқылатын авторлар, қайтарылмаған кітаптар, айыппұлдар сомасы)

## 🛠 Технологиялар

- PostgreSQL
- SQL
- pgAdmin 4
- Visual Studio Code
- Git / GitHub

## 📂 Жоба құрылымы

```text
library-management-system/
│
├── analytics/
│   ├── 01_most_read_authors_books.sql
│   ├── 02_overdue_books.sql
│   ├── 03_fines_analysis.sql
│   └── 04_branch_activity.sql
│
├── business_logic/
│   ├── 01_borrow_return.sql
│   ├── 02_fine_calculation.sql
│   ├── 03_reservation.sql
│   └── 04_inventory.sql
│
├── database/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   ├── 03_primary_foreign_keys.sql
│   ├── 04_constraints.sql
│   ├── 05_indexes.sql
│   ├── 06_final_test_data.sql
│   └── 07_additional_data.sql
│
├── docs/
│   ├── business_requirements.md
│   ├── database_documentation.md
│   ├── erd.png
│   ├── erd.mmd
│   └── project_brief.md
│
├── queries/
│   ├── 01_basic_queries.sql
│   ├── 02_filtering.sql
│   ├── 03_aggregation.sql
│   ├── 04_joins.sql
│   ├── 05_subqueries.sql
│   ├── 06_case_update_delete.sql
│   ├── 07_views.sql
│   ├── 08_procedures_functions.sql
│   └── 09_business_analysis.sql
│
├── results/
│   ├── analysis_summary.md
│   ├── final_database_results.md
│   └── query_results/
│
└── README.md
```

## 🗄 Деректер қоры құрылымы (14 негізгі кесте)

1. **branches** — кітапхана филиалдары
2. **employees** — қызметкерлер
3. **readers** — оқырмандар
4. **publishers** — баспалар
5. **categories** — кітап категориялары
6. **authors** — авторлар
7. **books** — кітаптар (атаулар)
8. **book_authors** — кітап-автор байланысы (M:M)
9. **book_copies** — кітап даналары
10. **borrowings** — қарызға беру
11. **reservations** — брондаулар
12. **returns** — қайтарулар
13. **fines** — айыппұлдар
14. **payments** — төлемдер

## ⚙️ Негізгі бизнес-функциялар

- Оқырман билетін ашу
- Кітапты қарызға беру / қайтару
- Уақыты өткен кітапқа айыппұл есептеу
- Кітап даналарын түгендеу
- Брондау жасау
- Аналитикалық есептер

## 📊 Аналитикалық есептер

- Ең көп оқылатын авторлар мен кітаптар
- Уақытында қайтарылмаған кітаптар тізімі
- Айыппұлдардан түскен сома
- Филиалдар бойынша белсенділік
- Оқырмандардың белсенділігі

## 📈 Деректер көлемі

| Кесте | Саны | Кесте | Саны |
|---|---|---|---|
| readers | 140 | borrowings | 380 |
| books | 40 | returns | 267 |
| authors | 30 | reservations | 83 |
| book_copies | 217 | fines | 102 |
| employees | 16 | payments | 264 |

## 🚀 Орнату

1. PostgreSQL-де жаңа дерекқор құрыңыз:
   ```sql
   CREATE DATABASE library_management;
   ```
2. Query Tool-да `database/` бумасындағы файлдарды мына ретпен орындаңыз (әрқайсысын ашып F5):
   ```text
   01_create_tables.sql
   03_primary_foreign_keys.sql
   04_constraints.sql
   05_indexes.sql
   02_insert_data.sql
   06_final_test_data.sql
   07_additional_data.sql
   ```
   Қайта бастау қажет болса алдымен: `DROP SCHEMA public CASCADE; CREATE SCHEMA public;`
3. `business_logic/` файлдарын 02 → 01 → 03 → 04 ретімен орындаңыз (`02_fine_calculation.sql` функциясы бірінші).
4. `queries/` (01–09) және `analytics/` (01–04) файлдарын орындап, нәтижені `results/` бумасымен салыстырыңыз.
5. Тексеру сұранысы: `results/final_database_results.md`.

> Ескерту: процедуралардың тест блоктары `BEGIN ... ROLLBACK` ішінде, олар деректі өзгертпейді. Мерзімі өткен күндер `CURRENT_DATE`-ке тәуелді.

## Автор

CASE 08 — Library Management System  
SQL және деректер қорын басқару пәні бойынша қорытынды жоба
