-- MySQL Workbench Forward Engineering
-- CineTrack | Schema: cine_platform_group5 | Run on an empty server or a fresh schema name.
-- To rebuild from scratch, remove the two dashes on the next line first.
-- DROP SCHEMA IF EXISTS `cine_platform_group5`;

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema cine_platform_group5
-- -----------------------------------------------------

-- -----------------------------------------------------
-- Schema cine_platform_group5
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `cine_platform_group5` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci ;
USE `cine_platform_group5` ;

-- -----------------------------------------------------
-- Table `cine_platform_group5`.`customers`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`customers` (
  `customer_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `customer_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(254) NOT NULL,
  `date_of_birth` DATE NULL DEFAULT NULL,
  `created_on` DATE NOT NULL,
  PRIMARY KEY (`customer_id`),
  UNIQUE INDEX `uq_customers_email` (`email` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`subscription_plans`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`subscription_plans` (
  `plan_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `plan_name` VARCHAR(30) NOT NULL,
  `monthly_price_usd` DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (`plan_id`),
  UNIQUE INDEX `uq_subscription_plans_plan_name` (`plan_name` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`subscriptions`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`subscriptions` (
  `subscription_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `customer_id` INT UNSIGNED NOT NULL,
  `plan_id` INT UNSIGNED NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NULL DEFAULT NULL,
  PRIMARY KEY (`subscription_id`),
  UNIQUE INDEX `uq_subscription_start` (`customer_id` ASC, `start_date` ASC) VISIBLE,
  INDEX `ix_subscription_dates` (`start_date` ASC, `end_date` ASC) VISIBLE,
  INDEX `fk_subscriptions_plan_id` (`plan_id` ASC) VISIBLE,
  CONSTRAINT `fk_subscriptions_plan_id`
    FOREIGN KEY (`plan_id`)
    REFERENCES `cine_platform_group5`.`subscription_plans` (`plan_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_subscriptions_customer_id`
    FOREIGN KEY (`customer_id`)
    REFERENCES `cine_platform_group5`.`customers` (`customer_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`payments`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`payments` (
  `payment_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `subscription_id` INT UNSIGNED NULL,
  `billing_period_start` DATE NULL DEFAULT NULL,
  `paid_at` DATETIME NOT NULL,
  `amount_paid_usd` DECIMAL(8,2) NOT NULL,
  `payment_method` VARCHAR(20) NOT NULL,
  `transaction_reference` VARCHAR(60) NOT NULL,
  PRIMARY KEY (`payment_id`),
  UNIQUE INDEX `uq_payments_transaction_reference` (`transaction_reference` ASC) VISIBLE,
  UNIQUE INDEX `uq_payment_billing_start` (`subscription_id` ASC, `billing_period_start` ASC) VISIBLE,
  INDEX `ix_payment_date` (`paid_at` ASC) VISIBLE,
  CONSTRAINT `fk_payments_subscription_id`
    FOREIGN KEY (`subscription_id`)
    REFERENCES `cine_platform_group5`.`subscriptions` (`subscription_id`)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`movies`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`movies` (
  `movie_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(150) NOT NULL,
  `release_year` SMALLINT UNSIGNED NOT NULL,
  `duration_minutes` SMALLINT UNSIGNED NOT NULL,
  `original_language` VARCHAR(40) NOT NULL,
  PRIMARY KEY (`movie_id`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`genres`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`genres` (
  `genre_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `genre_name` VARCHAR(40) NOT NULL,
  PRIMARY KEY (`genre_id`),
  UNIQUE INDEX `uq_genres_genre_name` (`genre_name` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`movie_genres`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`movie_genres` (
  `movie_id` INT UNSIGNED NOT NULL,
  `genre_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`movie_id`, `genre_id`),
  INDEX `fk_movie_genres_genre_id` (`genre_id` ASC) VISIBLE,
  CONSTRAINT `fk_movie_genres_movie_id`
    FOREIGN KEY (`movie_id`)
    REFERENCES `cine_platform_group5`.`movies` (`movie_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_movie_genres_genre_id`
    FOREIGN KEY (`genre_id`)
    REFERENCES `cine_platform_group5`.`genres` (`genre_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
COMMENT = 'One movie and genre pair. Both foreign keys form the primary key.';


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`watch_sessions`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`watch_sessions` (
  `watch_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `customer_id` INT UNSIGNED NOT NULL,
  `movie_id` INT UNSIGNED NOT NULL,
  `started_at` DATETIME NOT NULL,
  `minutes_watched` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`watch_id`),
  INDEX `ix_watch_customer_date` (`customer_id` ASC, `started_at` ASC) VISIBLE,
  INDEX `ix_watch_date` (`started_at` ASC) VISIBLE,
  INDEX `fk_watch_sessions_movie_id` (`movie_id` ASC) VISIBLE,
  CONSTRAINT `fk_watch_sessions_customer_id`
    FOREIGN KEY (`customer_id`)
    REFERENCES `cine_platform_group5`.`customers` (`customer_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_watch_sessions_movie_id`
    FOREIGN KEY (`movie_id`)
    REFERENCES `cine_platform_group5`.`movies` (`movie_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`ratings`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`ratings` (
  `customer_id` INT UNSIGNED NOT NULL,
  `movie_id` INT UNSIGNED NOT NULL,
  `score` TINYINT UNSIGNED NOT NULL,
  `rated_at` DATETIME NOT NULL,
  `review_text` VARCHAR(500) NULL DEFAULT NULL,
  PRIMARY KEY (`customer_id`, `movie_id`),
  INDEX `fk_ratings_movie_id` (`movie_id` ASC) VISIBLE,
  CONSTRAINT `fk_ratings_customer_id`
    FOREIGN KEY (`customer_id`)
    REFERENCES `cine_platform_group5`.`customers` (`customer_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_ratings_movie_id`
    FOREIGN KEY (`movie_id`)
    REFERENCES `cine_platform_group5`.`movies` (`movie_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`theaters`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`theaters` (
  `theater_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `theater_name` VARCHAR(150) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `city` VARCHAR(80) NOT NULL,
  PRIMARY KEY (`theater_id`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`screens`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`screens` (
  `screen_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `theater_id` INT UNSIGNED NOT NULL,
  `screen_name` VARCHAR(50) NOT NULL,
  `capacity` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`screen_id`),
  UNIQUE INDEX `uq_screen_name` (`theater_id` ASC, `screen_name` ASC) VISIBLE,
  CONSTRAINT `fk_screens_theater_id`
    FOREIGN KEY (`theater_id`)
    REFERENCES `cine_platform_group5`.`theaters` (`theater_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`screenings`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`screenings` (
  `screening_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `movie_id` INT UNSIGNED NOT NULL,
  `screen_id` INT UNSIGNED NOT NULL,
  `starts_at` DATETIME NOT NULL,
  `ends_at` DATETIME NOT NULL,
  PRIMARY KEY (`screening_id`),
  UNIQUE INDEX `uq_screening_start` (`screen_id` ASC, `starts_at` ASC) VISIBLE,
  INDEX `ix_screening_date` (`starts_at` ASC) VISIBLE,
  INDEX `fk_screenings_movie_id` (`movie_id` ASC) VISIBLE,
  CONSTRAINT `fk_screenings_movie_id`
    FOREIGN KEY (`movie_id`)
    REFERENCES `cine_platform_group5`.`movies` (`movie_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_screenings_screen_id`
    FOREIGN KEY (`screen_id`)
    REFERENCES `cine_platform_group5`.`screens` (`screen_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
COMMENT = 'One movie in one room at a scheduled time. The end time must follow the start time. Check the audit for time overlaps. See CineTrack_Constraints.sql in SQL Scripts.';


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`birthday_gifts`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`birthday_gifts` (
  `gift_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `gift_name` VARCHAR(100) NOT NULL,
  `description` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`gift_id`),
  UNIQUE INDEX `uq_gift_name` (`gift_name` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`birthday_gift_redemptions`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`birthday_gift_redemptions` (
  `redemption_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `customer_id` INT UNSIGNED NOT NULL,
  `gift_id` INT UNSIGNED NOT NULL,
  `theater_id` INT UNSIGNED NOT NULL,
  `redeemed_at` DATETIME NOT NULL,
  PRIMARY KEY (`redemption_id`),
  INDEX `ix_redemption_theater_date` (`theater_id` ASC, `redeemed_at` ASC) VISIBLE,
  INDEX `fk_birthday_gift_redemptions_gift_id` (`gift_id` ASC) VISIBLE,
  CONSTRAINT `fk_birthday_gift_redemptions_customer_id`
    FOREIGN KEY (`customer_id`)
    REFERENCES `cine_platform_group5`.`customers` (`customer_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_birthday_gift_redemptions_gift_id`
    FOREIGN KEY (`gift_id`)
    REFERENCES `cine_platform_group5`.`birthday_gifts` (`gift_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_birthday_gift_redemptions_theater_id`
    FOREIGN KEY (`theater_id`)
    REFERENCES `cine_platform_group5`.`theaters` (`theater_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `cine_platform_group5`.`walk_in_visits`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `cine_platform_group5`.`walk_in_visits` (
  `walk_in_visit_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `screening_id` INT UNSIGNED NOT NULL,
  `customer_id` INT UNSIGNED NULL DEFAULT NULL,
  `payment_id` INT UNSIGNED NOT NULL,
  `visited_at` DATETIME NOT NULL,
  PRIMARY KEY (`walk_in_visit_id`),
  UNIQUE INDEX `uq_walk_in_visits_payment_id` (`payment_id` ASC) VISIBLE,
  INDEX `ix_visit_screening_date` (`screening_id` ASC, `visited_at` ASC) VISIBLE,
  INDEX `ix_visit_customer_date` (`customer_id` ASC, `visited_at` ASC) VISIBLE,
  CONSTRAINT `fk_walk_in_visits_screening_id`
    FOREIGN KEY (`screening_id`)
    REFERENCES `cine_platform_group5`.`screenings` (`screening_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_walk_in_visits_customer_id`
    FOREIGN KEY (`customer_id`)
    REFERENCES `cine_platform_group5`.`customers` (`customer_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_walk_in_visits_payment_id`
    FOREIGN KEY (`payment_id`)
    REFERENCES `cine_platform_group5`.`payments` (`payment_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;


SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
-- begin attached script 'CineTrack_Constraints.sql'
-- CineTrack v3 | CHECK constraints and the one-gift-per-year rule
-- These come from the model's attached script CineTrack_Constraints.sql.
-- Table names carry no schema prefix: the USE statement above selects the schema.

ALTER TABLE `customers`
    ADD CONSTRAINT ck_customer_birth CHECK (date_of_birth IS NULL OR date_of_birth <= created_on);

ALTER TABLE `subscription_plans`
    ADD CONSTRAINT ck_plan_price CHECK (monthly_price_usd > 0);

ALTER TABLE `subscriptions`
    ADD CONSTRAINT ck_subscription_dates CHECK (end_date IS NULL OR end_date > start_date);

ALTER TABLE `payments`
    ADD CONSTRAINT ck_payment_amount CHECK (amount_paid_usd > 0);

ALTER TABLE `payments`
    ADD CONSTRAINT ck_payment_method CHECK (payment_method IN ('Card', 'Bank transfer', 'Cash'));

ALTER TABLE `payments`
    ADD CONSTRAINT ck_payment_classification CHECK (
        (subscription_id IS NOT NULL AND billing_period_start IS NOT NULL
          AND DAYOFMONTH(billing_period_start) = 1)
        OR (subscription_id IS NULL AND billing_period_start IS NULL)
    );

ALTER TABLE `movies`
    ADD CONSTRAINT ck_movie_year CHECK (release_year BETWEEN 1888 AND 2100);

ALTER TABLE `movies`
    ADD CONSTRAINT ck_movie_duration CHECK (duration_minutes > 0);

ALTER TABLE `watch_sessions`
    ADD CONSTRAINT ck_watch_minutes CHECK (minutes_watched > 0);

ALTER TABLE `ratings`
    ADD CONSTRAINT ck_rating_score CHECK (score BETWEEN 1 AND 5);

ALTER TABLE `screens`
    ADD CONSTRAINT ck_screen_capacity CHECK (capacity > 0);

ALTER TABLE `screenings`
    ADD CONSTRAINT ck_screening_dates CHECK (ends_at > starts_at);

ALTER TABLE `birthday_gift_redemptions`
    ADD UNIQUE INDEX uq_gift_customer_year (customer_id, (YEAR(redeemed_at)));


-- end attached script 'CineTrack_Constraints.sql'

-- -----------------------------------------------------
-- Sample data (fictional). Parent tables load before child tables.
-- -----------------------------------------------------
START TRANSACTION;

-- customers | 20 rows
INSERT INTO `customers` (customer_id, customer_name, email, date_of_birth, created_on) VALUES
(1, 'Alex Chen', 'member01@example.invalid', '1994-11-02', '2026-08-02'),
(2, 'Mia Lin', 'member02@example.invalid', '1995-11-03', '2026-08-03'),
(3, 'Noah Wu', 'member03@example.invalid', '1996-11-04', '2026-08-04'),
(4, 'Emma Huang', 'member04@example.invalid', '1997-11-05', '2026-08-05'),
(5, 'Liam Wang', 'member05@example.invalid', '1998-11-06', '2026-08-06'),
(6, 'Ava Lee', 'member06@example.invalid', '1999-11-07', '2026-08-07'),
(7, 'Ethan Liu', 'member07@example.invalid', '2000-11-08', '2026-08-08'),
(8, 'Olivia Chang', 'member08@example.invalid', '2001-11-09', '2026-08-09'),
(9, 'Lucas Hsu', 'member09@example.invalid', '1994-11-10', '2026-08-10'),
(10, 'Sophia Tsai', 'member10@example.invalid', '1995-11-11', '2026-08-11'),
(11, 'Mason Ho', 'member11@example.invalid', NULL, '2026-08-12'),
(12, 'Isabella Yang', 'member12@example.invalid', '1991-06-12', '2026-08-13'),
(13, 'Logan Sun', 'member13@example.invalid', NULL, '2026-08-14'),
(14, 'Amelia Lu', 'member14@example.invalid', '1993-06-12', '2026-08-15'),
(15, 'James Kao', 'member15@example.invalid', NULL, '2026-08-16'),
(16, 'Charlotte Ko', 'member16@example.invalid', '1995-06-12', '2026-08-17'),
(17, 'Benjamin Chou', 'member17@example.invalid', NULL, '2026-08-18'),
(18, 'Harper Su', 'member18@example.invalid', '1997-06-12', '2026-08-19'),
(19, 'Henry Pan', 'member19@example.invalid', NULL, '2026-08-20'),
(20, 'Evelyn Ma', 'member20@example.invalid', '1999-06-12', '2026-08-01');

-- subscription_plans | 10 rows
INSERT INTO `subscription_plans` (plan_id, plan_name, monthly_price_usd) VALUES
(1, 'Basic', 9.99),
(2, 'Standard', 14.99),
(3, 'Premium', 19.99),
(4, 'Student', 5.99),
(5, 'Mobile', 6.99),
(6, 'Family', 23.99),
(7, 'Duo', 16.99),
(8, 'Student Plus', 8.99),
(9, 'Weekend', 7.99),
(10, 'Family Ultra', 29.99);

-- subscriptions | 10 rows
INSERT INTO `subscriptions` (subscription_id, customer_id, plan_id, start_date, end_date) VALUES
(1, 1, 1, '2026-09-01', NULL),
(2, 2, 2, '2026-10-01', '2026-11-01'),
(3, 3, 3, '2026-10-01', NULL),
(4, 4, 4, '2026-11-01', NULL),
(5, 5, 5, '2026-11-01', NULL),
(6, 6, 6, '2026-11-01', NULL),
(7, 7, 7, '2026-11-01', NULL),
(8, 8, 8, '2026-11-01', NULL),
(9, 9, 9, '2026-12-01', NULL),
(10, 10, 10, '2026-12-01', NULL);

-- payments | 20 rows
INSERT INTO `payments` (payment_id, subscription_id, billing_period_start, paid_at, amount_paid_usd, payment_method, transaction_reference) VALUES
(1, 1, '2026-09-01', '2026-09-01 08:00:00', 9.99, 'Card', 'SUB-0001'),
(2, 1, '2026-10-01', '2026-10-01 08:00:00', 9.99, 'Card', 'SUB-0002'),
(3, 2, '2026-10-01', '2026-10-01 08:00:00', 14.99, 'Bank transfer', 'SUB-0003'),
(4, 3, '2026-10-01', '2026-10-01 08:00:00', 19.99, 'Card', 'SUB-0004'),
(5, 1, '2026-11-01', '2026-11-01 08:00:00', 9.99, 'Card', 'SUB-0005'),
(6, 4, '2026-11-01', '2026-11-01 08:00:00', 5.99, 'Bank transfer', 'SUB-0006'),
(7, 5, '2026-11-01', '2026-11-01 08:00:00', 6.99, 'Card', 'SUB-0007'),
(8, 6, '2026-11-01', '2026-11-01 08:00:00', 23.99, 'Card', 'SUB-0008'),
(9, 7, '2026-11-01', '2026-11-01 08:00:00', 16.99, 'Bank transfer', 'SUB-0009'),
(10, 8, '2026-11-01', '2026-11-01 08:00:00', 8.99, 'Card', 'SUB-0010'),
(11, NULL, NULL, '2026-11-15 12:34:00', 10.50, 'Cash', 'WALK-0001'),
(12, NULL, NULL, '2026-11-15 12:35:00', 10.50, 'Card', 'WALK-0002'),
(13, NULL, NULL, '2026-11-15 16:36:00', 10.50, 'Cash', 'WALK-0003'),
(14, NULL, NULL, '2026-11-15 12:37:00', 10.50, 'Card', 'WALK-0004'),
(15, NULL, NULL, '2026-11-15 12:38:00', 12.00, 'Cash', 'WALK-0005'),
(16, NULL, NULL, '2026-11-15 12:39:00', 12.00, 'Card', 'WALK-0006'),
(17, NULL, NULL, '2026-11-15 12:40:00', 12.00, 'Cash', 'WALK-0007'),
(18, NULL, NULL, '2026-11-15 12:41:00', 12.00, 'Card', 'WALK-0008'),
(19, NULL, NULL, '2026-11-15 12:42:00', 12.00, 'Cash', 'WALK-0009'),
(20, NULL, NULL, '2026-11-15 12:43:00', 12.00, 'Cash', 'WALK-0010');

-- movies | 20 rows
INSERT INTO `movies` (movie_id, title, release_year, duration_minutes, original_language) VALUES
(1, 'Midnight in Taipei', 2024, 108, 'Mandarin'),
(2, 'The Last Orbit', 2025, 122, 'English'),
(3, 'A Small Cup of Coffee', 2023, 96, 'Korean'),
(4, 'Harbor of Memories', 2022, 114, 'Mandarin'),
(5, 'Weekend Detectives', 2025, 102, 'Japanese'),
(6, 'Beyond the Signal', 2024, 118, 'English'),
(7, 'Mountain Echoes', 2021, 88, 'Mandarin'),
(8, 'The Paper Kingdom', 2023, 105, 'Japanese'),
(9, 'Summer on Platform Nine', 2025, 112, 'Korean'),
(10, 'Code of Silence', 2024, 116, 'English'),
(11, 'Borrowed Umbrellas', 2022, 94, 'Mandarin'),
(12, 'Three Stops Home', 2023, 100, 'Thai'),
(13, 'Red Horizon', 2025, 128, 'English'),
(14, 'The Quiet Witness', 2024, 109, 'Japanese'),
(15, 'Letters from Tomorrow', 2025, 111, 'Mandarin'),
(16, 'One More Take', 2023, 99, 'Korean'),
(17, 'City Without Maps', 2022, 107, 'English'),
(18, 'The Green Room', 2024, 103, 'Thai'),
(19, 'Northern Lanterns', 2026, 97, 'Japanese'),
(20, 'The Clockmaker''s Garden', 2026, 120, 'English');

-- genres | 10 rows
INSERT INTO `genres` (genre_id, genre_name) VALUES
(1, 'Drama'),
(2, 'Action'),
(3, 'Comedy'),
(4, 'Romance'),
(5, 'Sci-Fi'),
(6, 'Thriller'),
(7, 'Documentary'),
(8, 'Animation'),
(9, 'Adventure'),
(10, 'Mystery');

-- movie_genres | 20 rows
INSERT INTO `movie_genres` (movie_id, genre_id) VALUES
(1, 1),
(2, 5),
(3, 4),
(4, 1),
(5, 3),
(6, 5),
(7, 7),
(8, 8),
(9, 4),
(10, 6),
(11, 4),
(12, 3),
(13, 2),
(14, 10),
(15, 5),
(16, 3),
(17, 9),
(18, 6),
(1, 10),
(2, 9);

-- watch_sessions | 20 rows
INSERT INTO `watch_sessions` (watch_id, customer_id, movie_id, started_at, minutes_watched) VALUES
(1, 1, 1, '2026-09-02 18:30:00', 108),
(2, 1, 2, '2026-09-03 18:30:00', 122),
(3, 2, 3, '2026-10-04 18:30:00', 96),
(4, 2, 4, '2026-10-05 18:30:00', 114),
(5, 3, 5, '2026-10-06 18:30:00', 102),
(6, 3, 6, '2026-10-07 18:30:00', 118),
(7, 1, 7, '2026-11-08 18:30:00', 88),
(8, 4, 1, '2026-11-09 18:30:00', 108),
(9, 4, 8, '2026-11-10 18:30:00', 105),
(10, 5, 9, '2026-11-11 18:30:00', 112),
(11, 5, 10, '2026-11-12 18:30:00', 116),
(12, 6, 1, '2026-11-13 18:30:00', 108),
(13, 6, 11, '2026-11-14 18:30:00', 94),
(14, 7, 12, '2026-11-15 18:30:00', 100),
(15, 7, 13, '2026-11-16 18:30:00', 128),
(16, 8, 14, '2026-11-17 18:30:00', 71),
(17, 8, 15, '2026-11-18 18:30:00', 73),
(18, 1, 1, '2026-11-19 18:30:00', 70),
(19, 4, 16, '2026-11-20 18:30:00', 61),
(20, 7, 17, '2026-11-21 18:30:00', 69);

-- ratings | 15 rows
INSERT INTO `ratings` (customer_id, movie_id, score, rated_at, review_text) VALUES
(1, 1, 5, '2026-09-02 21:30:00', NULL),
(1, 2, 3, '2026-09-03 21:30:00', NULL),
(2, 3, 4, '2026-10-04 21:30:00', NULL),
(2, 4, 5, '2026-10-05 21:30:00', NULL),
(3, 5, 4, '2026-10-06 21:30:00', NULL),
(3, 6, 5, '2026-10-07 21:30:00', NULL),
(1, 7, 3, '2026-11-08 21:30:00', NULL),
(4, 1, 4, '2026-11-09 21:30:00', NULL),
(4, 8, 5, '2026-11-10 21:30:00', NULL),
(5, 9, 4, '2026-11-11 21:30:00', NULL),
(5, 10, 5, '2026-11-12 21:30:00', NULL),
(6, 1, 3, '2026-11-13 21:30:00', NULL),
(6, 11, 4, '2026-11-14 21:30:00', NULL),
(7, 12, 5, '2026-11-15 21:30:00', NULL),
(7, 13, 4, '2026-11-16 21:30:00', NULL);

-- theaters | 10 rows
INSERT INTO `theaters` (theater_id, theater_name, address, city) VALUES
(1, 'CineTrack Taichung Central', '12 Fictional Campus Road', 'Taichung'),
(2, 'CineTrack Taipei Riverside', '25 Example River Street', 'Taipei'),
(3, 'CineTrack Tainan South', '8 Imaginary Garden Avenue', 'Tainan'),
(4, 'CineTrack Kaohsiung New', '40 Sample Harbor Road', 'Kaohsiung'),
(5, 'CineTrack Hsinchu', '40 Demo Avenue', 'Hsinchu'),
(6, 'CineTrack Taoyuan', '48 Demo Avenue', 'Taoyuan'),
(7, 'CineTrack Keelung', '56 Demo Avenue', 'Keelung'),
(8, 'CineTrack Chiayi', '64 Demo Avenue', 'Chiayi'),
(9, 'CineTrack Changhua', '72 Demo Avenue', 'Changhua'),
(10, 'CineTrack Hualien', '80 Demo Avenue', 'Hualien');

-- screens | 15 rows
INSERT INTO `screens` (screen_id, theater_id, screen_name, capacity) VALUES
(1, 1, 'Screen 1', 100),
(2, 1, 'Screen 2', 120),
(3, 2, 'Screen 1', 100),
(4, 2, 'Screen 2', 120),
(5, 3, 'Screen 1', 100),
(6, 3, 'Screen 2', 120),
(7, 4, 'Screen 1', 100),
(8, 4, 'Screen 2', 115),
(9, 5, 'Screen 1', 90),
(10, 5, 'Screen 2', 115),
(11, 6, 'Screen 1', 86),
(12, 7, 'Screen 1', 87),
(13, 8, 'Screen 1', 88),
(14, 9, 'Screen 1', 89),
(15, 10, 'Screen 1', 90);

-- screenings | 14 rows
INSERT INTO `screenings` (screening_id, movie_id, screen_id, starts_at, ends_at) VALUES
(1, 1, 1, '2026-11-15 13:00:00', '2026-11-15 15:03:00'),
(2, 2, 1, '2026-11-15 17:00:00', '2026-11-15 19:22:00'),
(3, 3, 2, '2026-11-15 13:00:00', '2026-11-15 14:51:00'),
(4, 1, 3, '2026-11-15 13:00:00', '2026-11-15 15:08:00'),
(5, 5, 4, '2026-11-15 13:00:00', '2026-11-15 14:57:00'),
(6, 6, 5, '2026-11-15 13:00:00', '2026-11-15 15:18:00'),
(7, 7, 6, '2026-11-15 13:00:00', '2026-11-15 14:43:00'),
(8, 8, 7, '2026-11-15 13:00:00', '2026-11-15 15:05:00'),
(9, 9, 9, '2026-11-15 13:00:00', '2026-11-15 15:07:00'),
(10, 10, 11, '2026-11-15 13:00:00', '2026-11-15 15:16:00'),
(11, 11, 12, '2026-11-15 13:00:00', '2026-11-15 14:49:00'),
(12, 12, 13, '2026-11-15 13:00:00', '2026-11-15 15:00:00'),
(13, 13, 14, '2026-11-15 13:00:00', '2026-11-15 15:23:00'),
(14, 14, 15, '2026-11-15 13:00:00', '2026-11-15 15:09:00');

-- birthday_gifts | 10 rows
INSERT INTO `birthday_gifts` (gift_id, gift_name, description) VALUES
(1, 'Birthday popcorn', 'One small popcorn'),
(2, 'Birthday drink', 'One soft drink'),
(3, 'Birthday souvenir', 'One reusable cup'),
(4, 'Caramel upgrade', 'One popcorn upgrade'),
(5, 'Mini poster', 'One film poster'),
(6, 'Member pin', 'One enamel pin'),
(7, 'Coffee', 'One small coffee'),
(8, 'Ice cream', 'One scoop'),
(9, 'Cinema tote', 'One canvas tote'),
(10, 'Film postcard', 'One postcard');

-- birthday_gift_redemptions | 10 rows
INSERT INTO `birthday_gift_redemptions` (redemption_id, customer_id, gift_id, theater_id, redeemed_at) VALUES
(1, 1, 1, 1, '2026-11-02 12:15:00'),
(2, 2, 2, 2, '2026-11-03 12:15:00'),
(3, 3, 3, 3, '2026-11-04 12:15:00'),
(4, 4, 4, 4, '2026-11-05 12:15:00'),
(5, 5, 5, 5, '2026-11-06 12:15:00'),
(6, 6, 6, 6, '2026-11-07 12:15:00'),
(7, 7, 7, 1, '2026-11-08 12:15:00'),
(8, 8, 8, 2, '2026-11-09 12:15:00'),
(9, 9, 9, 3, '2026-11-10 12:15:00'),
(10, 10, 10, 4, '2026-11-11 12:15:00');

-- walk_in_visits | 10 rows
INSERT INTO `walk_in_visits` (walk_in_visit_id, screening_id, customer_id, payment_id, visited_at) VALUES
(1, 1, NULL, 11, '2026-11-15 12:36:00'),
(2, 1, 1, 12, '2026-11-15 12:37:00'),
(3, 2, NULL, 13, '2026-11-15 16:38:00'),
(4, 3, 4, 14, '2026-11-15 12:39:00'),
(5, 4, NULL, 15, '2026-11-15 12:40:00'),
(6, 4, 5, 16, '2026-11-15 12:41:00'),
(7, 5, NULL, 17, '2026-11-15 12:42:00'),
(8, 6, 8, 18, '2026-11-15 12:43:00'),
(9, 7, NULL, 19, '2026-11-15 12:44:00'),
(10, 8, NULL, 20, '2026-11-15 12:45:00');

COMMIT;
