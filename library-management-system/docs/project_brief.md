# PROJECT BRIEF
## Library Management System (CASE 08)

### 1. Project Overview

Library Management System — қалалық кітапханалар желісінің цифрлық каталогы мен басқару жүйесі. Жүйе оқырмандарды, кітаптарды, авторларды, кітап даналарын, қарызға беру/қайтару процестерін, брондауларды, айыппұлдарды және төлемдерді есепке алады.

### 2. Project Objective

PostgreSQL деректер базасын пайдалана отырып, кітапхана жұмысын автоматтандыруға арналған толыққанды реляциялық деректер қорын құру. Бизнес-процестерді модельдеу, ERD құру, тест деректерін толтыру және аналитикалық есептер әзірлеу.

### 3. Technologies Used

- Database Management System: PostgreSQL
- Database Tool: pgAdmin 4
- Language: SQL
- IDE: Visual Studio Code
- Version Control: Git / GitHub

### 4. Main System Modules

- Reader Management — оқырман билетін ашу және басқару
- Catalog Management — кітаптар, авторлар, баспалар, категориялар
- Copy & Inventory Management — кітап даналарын түгендеу
- Borrowing & Returning — қарызға беру / қайтару
- Reservation System — брондау
- Fine & Payment Management — айыппұл есептеу және төлем
- Analytics — ең көп оқылатын кітаптар, overdue, айыппұлдар

### 5. Database Structure

Жобада 14 негізгі кесте бар. Барлық байланыстар Primary Key және Foreign Key арқылы бекітілген. 1:M және M:M (book_authors) байланыстары дұрыс нормализацияланған (3NF).

### 6. Implemented SQL Features

- SELECT, DISTINCT, WHERE, AND/OR/NOT, BETWEEN, IN, LIKE, ORDER BY, LIMIT
- COUNT, SUM, AVG, MIN, MAX
- GROUP BY, HAVING
- INNER JOIN, LEFT JOIN, RIGHT JOIN, UNION
- CASE WHEN
- UPDATE, DELETE, ALTER TABLE
- Views, Indexes (қосымша)

### 7. Expected Results

Кітапхана қызметінің негізгі деректерін сақтайтын және өңдейтін PostgreSQL деректер базасы. Жүйе қарыздарды бақылауға, мерзімі өткен кітаптарды анықтауға, айыппұлдарды есептеуге және аналитикалық есептер шығаруға мүмкіндік береді.

### 8. Conclusion

Library Management System жобасы SQL және PostgreSQL мүмкіндіктерін тәжірибеде қолдануға арналған. Жоба барысында деректер базасын жобалау, кестелер құру, байланыстар орнату, SQL сұраныстарын орындау және бизнес-процестерді басқару дағдылары қолданылды.
