<?php // запуск: php -S 127.0.0.1:8080 -t public router.php
if (parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) === '/submit') { require __DIR__.'/public/submit.php'; return true; }
return false;
