# FINAL DATABASE RESULTS
## Library Management System (CASE 08)

Тексеру сұранысы:

```sql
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
```

Нәтиже (01–07 файлдар орындалғаннан кейін):

| Кесте | Саны |
|---|---|
| readers | 140 |
| books | 40 |
| authors | 30 |
| employees | 16 |
| book_copies | 217 |
| borrowings | 380 |
| returns | 267 |
| reservations | 83 |
| fines | 102 |
| payments | 264 |

Барлық көлем оқытушы талабына сәйкес: оқырмандар 100–300, транзакциялар (қарыздар) 300–1000, төлемдер 200–700.

Тұтастықты тексеру нәтижелері:

| Тексеру | Нәтиже |
|---|---|
| Бір данада бірнеше ашық қарыз | 0 |
| Кесте байланыстары (FK) | 21, бәрі орындалады |
| Ашық қарыздар (`return_date IS NULL`) | 109, олардың 70-і `overdue` |

Сұраныс нәтижелері CSV түрінде `query_results/` бумасында.
