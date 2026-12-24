# УП.09.01 — KIBERone Тюмень (прототип + аудит)
## Запуск (PHP + MySQL)
1. mysql -u root -p < database/practice_2days.sql
2. CREATE USER 'kiberone_app'@'localhost' IDENTIFIED BY 'ВАШ_ПАРОЛЬ';
   GRANT SELECT, INSERT ON kiberone_tyumen.* TO 'kiberone_app'@'localhost'; FLUSH PRIVILEGES;
3. В public/submit.php поправить DB_PASS. Хэши: php -r "echo password_hash('Admin#2026', PASSWORD_DEFAULT);"
4. php -S 127.0.0.1:8080 -t public router.php
## Запуск без PHP (демо-стенд)
pip install flask  →  python server.py  →  http://127.0.0.1:8080/
## Нагрузка
ab -n 100 -c 10 http://127.0.0.1:8080/
ab -n 100 -c 10 -p post.txt -T "application/x-www-form-urlencoded" http://127.0.0.1:8080/submit
## Lighthouse
DevTools → Lighthouse → Mobile: /before.html (до) и / (после), сохранить скриншоты.
## Отчёт для Word
Отчет_УП09.01_KIBERone_Тюмень.doc открыть в Word → Сохранить как .docx, вписать ФИО.
