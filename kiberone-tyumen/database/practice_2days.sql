-- MySQL dump 10.13  Distrib 8.0.36 (учебный дамп УП.09.01, День 1, 2026-12-23)
-- Host: localhost    Database: kiberone_tyumen
-- Ниша: KIBERone Тюмень — кибершкола для детей 6-14 лет (https://tyumen.kiber-one.com/)
-- Пароли демо-учёток: заменить password_hash('Admin#2026') и т.п. (PHP) при импорте.
/*!40101 SET NAMES utf8mb4 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;

CREATE DATABASE IF NOT EXISTS `kiberone_tyumen` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `kiberone_tyumen`;

-- 1. users — пользователи с ролями
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('admin','manager','tutor','parent') NOT NULL DEFAULT 'parent',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `users` (`id`,`name`,`email`,`phone`,`password_hash`,`role`) VALUES
(1,'Администратор сайта','admin@kiberone-tyumen.local','+7 (3452) 53-00-69','$2y$10$REPLACE.WITH.password_hash().OUTPUT','admin'),
(2,'Ольга, менеджер филиала','tyumen@kiber-one.com','+7 (3452) 53-00-69','$2y$10$REPLACE.WITH.password_hash().OUTPUT','manager'),
(3,'Андрей Студенский','studenskiy@kiberone-tyumen.local',NULL,'$2y$10$REPLACE.WITH.password_hash().OUTPUT','tutor'),
(4,'Георгис Михаилидис','mihailidis@kiberone-tyumen.local',NULL,'$2y$10$REPLACE.WITH.password_hash().OUTPUT','tutor'),
(5,'Елена (родитель)','elena.parent@example.com','+7 (912) 990-11-22','$2y$10$REPLACE.WITH.password_hash().OUTPUT','parent');

-- 2. locations — реальные локации KIBERone в Тюмени
DROP TABLE IF EXISTS `locations`;
CREATE TABLE `locations` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `address` VARCHAR(200) NOT NULL,
  `school` VARCHAR(100) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `locations` (`id`,`address`,`school`) VALUES
(1,'ул. Изумрудная, 27','СОШ №32'),
(2,'ул. Луначарского, 40','СОШ №26'),
(3,'Московский тракт, 22, к. 1','СОШ №30'),
(4,'пр-д Солнечный, 24','СОШ №94, корпус 1'),
(5,'пр-д Геологоразведчиков, 14','Лицей №93, корпус 2'),
(6,'ул. Василия Гольцова, 10','2-й этаж'),
(7,'ул. Пермякова, 39а','СОШ №27, корпус 1');

-- 3. services — услуги (цены рынка Тюмени, декабрь 2026)
DROP TABLE IF EXISTS `services`;
CREATE TABLE `services` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(150) NOT NULL,
  `slug` VARCHAR(150) NOT NULL,
  `category` ENUM('course','camp','trial','certificate') NOT NULL DEFAULT 'course',
  `description` TEXT,
  `age_min` TINYINT UNSIGNED NOT NULL DEFAULT 6,
  `age_max` TINYINT UNSIGNED NOT NULL DEFAULT 14,
  `price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `unit` VARCHAR(40) NOT NULL DEFAULT 'месяц',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_services_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `services` (`id`,`title`,`slug`,`category`,`description`,`age_min`,`age_max`,`price`,`unit`) VALUES
(1,'ИТ-навыки весь год (абонемент на месяц)','it-navyki-god','course','Scratch, Python, Roblox, Unity, нейросети, 3D и дизайн. 1 раз в неделю по 2 часа, мини-группы до 12 человек.',6,14,6300.00,'месяц (4 занятия по 2 ч)'),
(2,'Бесплатное пробное занятие','probnoe-zanyatie','trial','60 минут практики за ноутбуком школы, знакомство с тьютором и программой. Опыт не нужен.',6,14,0.00,'занятие 60 мин'),
(3,'Летние КИБЕРканикулы','letnie-kiberkanikuly','camp','Городской ИТ-лагерь: смена 5 дней, 9:00-18:00, проекты, игры и перекус.',6,14,13500.00,'смена 5 дней'),
(4,'Осенние КИБЕРканикулы','osennie-kiberkanikuly','camp','Короткая ИТ-смена на школьных каникулах: 5 дней, 9:00-18:00.',6,14,12500.00,'смена 5 дней'),
(5,'Подарочный сертификат на месяц обучения','podarochnyy-sertifikat','certificate','Сертификат номиналом на месяц обучения в KIBERone Тюмень.',6,14,6300.00,'номинал');

-- 4. requests — заявки с формы сайта
DROP TABLE IF EXISTS `requests`;
CREATE TABLE `requests` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(120) DEFAULT NULL,
  `child_age` TINYINT UNSIGNED DEFAULT NULL,
  `comment` VARCHAR(500) DEFAULT NULL,
  `service_id` INT UNSIGNED NOT NULL,
  `location_id` INT UNSIGNED DEFAULT NULL,
  `status` ENUM('new','processing','enrolled','rejected') NOT NULL DEFAULT 'new',
  `manager_id` INT UNSIGNED DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_requests_service` (`service_id`),
  KEY `idx_requests_location` (`location_id`),
  KEY `idx_requests_manager` (`manager_id`),
  KEY `idx_requests_status` (`status`),
  CONSTRAINT `fk_requests_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_requests_location` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_requests_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `requests` (`id`,`name`,`phone`,`email`,`child_age`,`comment`,`service_id`,`location_id`,`status`,`manager_id`) VALUES
(1,'Мария К.','+7 (912) 991-34-56','maria.k@example.com',8,'Сын увлекается Minecraft, хотим попробовать',2,6,'enrolled',2),
(2,'Дмитрий С.','+7 (922) 007-81-23',NULL,11,'Интересует Python, удобное время - суббота утро',1,3,'processing',2),
(3,'Анна В.','+7 (982) 915-40-77','anna.v@example.com',7,NULL,2,1,'new',NULL),
(4,'Игорь П.','+7 (912) 388-52-10',NULL,12,'Дочь хочет Roblox и дизайн',1,5,'enrolled',2),
(5,'Светлана Р.','+7 (904) 471-26-89','sveta.r@example.com',9,'Запись на осенние каникулы, локация Пермякова',4,7,'new',NULL);

-- 5. promotions — акции
DROP TABLE IF EXISTS `promotions`;
CREATE TABLE `promotions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(150) NOT NULL,
  `description` VARCHAR(500) DEFAULT NULL,
  `discount_percent` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `date_start` DATE NOT NULL,
  `date_end` DATE NOT NULL,
  `service_id` INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_promotions_service` (`service_id`),
  CONSTRAINT `fk_promotions_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `promotions` (`id`,`title`,`description`,`discount_percent`,`date_start`,`date_end`,`service_id`) VALUES
(1,'Раннее бронирование КИБЕРканикул','Скидка при раннем бронировании смены (акция сети KIBERone).',10,'2026-11-01','2027-02-28',3),
(2,'Приведи друга','Оба получаете скидку на следующий месяц обучения (учебная акция прототипа).',15,'2026-12-01','2027-01-31',1),
(3,'Оплата материнским капиталом','Оформление обучения средствами маткапитала - услуга филиала.',0,'2026-01-01','2026-12-31',1);

-- 6. reviews — отзывы (учебные тексты по мотивам реальных отзывов филиала)
DROP TABLE IF EXISTS `reviews`;
CREATE TABLE `reviews` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `author` VARCHAR(100) NOT NULL,
  `child_age` TINYINT UNSIGNED DEFAULT NULL,
  `rating` TINYINT UNSIGNED NOT NULL DEFAULT 5,
  `body` TEXT NOT NULL,
  `service_id` INT UNSIGNED DEFAULT NULL,
  `is_approved` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_reviews_service` (`service_id`),
  CONSTRAINT `fk_reviews_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_reviews_rating` CHECK (`rating` BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `reviews` (`id`,`author`,`child_age`,`rating`,`body`,`service_id`,`is_approved`) VALUES
(1,'Наталья',9,5,'Ребёнок ждёт субботу всю неделю. Вместо того чтобы играть в игры, делает свои. Тьюторы - практикующие программисты, это чувствуется.',1,1),
(2,'Алексей',11,5,'За год сын собрал первую игру на Scratch и сайт-визитку. Мини-группа, у каждого свой ноутбук - подход отличный.',1,1),
(3,'Оксана',7,4,'Дочке 7, боялась, что рано. Вводный модуль зашёл: блоки, персонажи, мультики. Хотелось бы больше обратной связи родителям.',2,1),
(4,'Виктор',12,5,'Летняя смена - пять дней без телефона: ребёнок собирал игру в Roblox и презентовал её в пятницу. Рекомендую.',3,1);

/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
-- Импорт: mysql -u root -p < database/practice_2days.sql
