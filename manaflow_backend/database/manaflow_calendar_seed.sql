-- ManaFlow Calendar Seed (Monthly Balanced Diet)
-- Safe to import on MySQL/MariaDB. It will clear and repopulate meal_days and meals.
-- Usage: import via phpMyAdmin or mysql CLI against your production DB.

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;
START TRANSACTION;

-- Ensure tables exist (mirrors app schema)
CREATE TABLE IF NOT EXISTS meal_days (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  day_number INT NOT NULL,
  label VARCHAR(255) NULL,
  created_at DATETIME NULL,
  updated_at DATETIME NULL,
  UNIQUE KEY meal_days_day_number_unique (day_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS meals (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  meal_day_id BIGINT NOT NULL,
  type VARCHAR(20) NOT NULL,
  title VARCHAR(255) NOT NULL,
  ingredients TEXT NULL,
  steps TEXT NULL,
  is_detox TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NULL,
  updated_at DATETIME NULL,
  INDEX meals_meal_day_id_index (meal_day_id),
  CONSTRAINT fk_meals_day FOREIGN KEY (meal_day_id) REFERENCES meal_days(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Clear existing data
DELETE FROM meals;
DELETE FROM meal_days;

-- Seed meal_days (labels follow the provided weekly plan)
INSERT INTO meal_days (day_number, label, created_at, updated_at) VALUES
  (1,  'Week 1 - Day 1 (Mon)',  NOW(), NOW()),
  (2,  'Week 1 - Day 2 (Tue)',  NOW(), NOW()),
  (3,  'Week 1 - Day 3 (Wed)',  NOW(), NOW()),
  (4,  'Week 1 - Day 4 (Thu)',  NOW(), NOW()),
  (5,  'Week 1 - Day 5 (Fri)',  NOW(), NOW()),
  (6,  'Week 1 - Day 6 (Sat)',  NOW(), NOW()),
  (7,  'Week 1 - Day 7 (Sun)',  NOW(), NOW()),
  (8,  'Week 2 - Day 8 (Mon)',  NOW(), NOW()),
  (9,  'Week 2 - Day 9 (Tue)',  NOW(), NOW()),
  (10, 'Week 2 - Day 10 (Wed)', NOW(), NOW()),
  (11, 'Week 2 - Day 11 (Thu)', NOW(), NOW()),
  (12, 'Week 2 - Day 12 (Fri)', NOW(), NOW()),
  (13, 'Week 2 - Day 13 (Sat)', NOW(), NOW()),
  (14, 'Week 2 - Day 14 (Sun)', NOW(), NOW()),
  (15, 'Week 3 - Day 15 (Mon)', NOW(), NOW()),
  (16, 'Week 3 - Day 16 (Tue) – Detox Day', NOW(), NOW()),
  (17, 'Week 3 - Day 17 (Wed)', NOW(), NOW()),
  (18, 'Week 3 - Day 18 (Thu)', NOW(), NOW()),
  (19, 'Week 3 - Day 19 (Fri)', NOW(), NOW()),
  (20, 'Week 3 - Day 20 (Sat)', NOW(), NOW()),
  (21, 'Week 3 - Day 21 (Sun)', NOW(), NOW()),
  (22, 'Week 4 - Day 22 (Mon)', NOW(), NOW()),
  (23, 'Week 4 - Day 23 (Tue)', NOW(), NOW()),
  (24, 'Week 4 - Day 24 (Wed) – Detox Day', NOW(), NOW()),
  (25, 'Week 4 - Day 25 (Thu)', NOW(), NOW()),
  (26, 'Week 4 - Day 26 (Fri)', NOW(), NOW()),
  (27, 'Week 4 - Day 27 (Sat)', NOW(), NOW()),
  (28, 'Week 4 - Day 28 (Sun)', NOW(), NOW()),
  (29, 'Week 5 - Day 29 (Mon)', NOW(), NOW()),
  (30, 'Week 5 - Day 30 (Tue) – Detox Day', NOW(), NOW());

-- Helper: resolve meal_day_id by day_number when inserting meals
-- We'll use subqueries on (SELECT id FROM meal_days WHERE day_number = X)

-- Week 1
INSERT INTO meals (meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at) VALUES
  ((SELECT id FROM meal_days WHERE day_number=1), 'breakfast', 'Porridge + tea + avocado slices (peanut butter drizzle)', JSON_ARRAY('porridge','peanut butter','tea','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=1), 'lunch',     'Ugali + Sukuma + Beans (coconut sauce)', JSON_ARRAY('ugali','sukuma','beans','coconut milk','onion','tomato'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=1), 'dinner',    'Rice + Tilapia Fish + Steamed Cabbage', JSON_ARRAY('rice','tilapia','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=2), 'breakfast', 'Tea + Chapati (honey or eggs)', JSON_ARRAY('tea','chapati','honey','eggs'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=2), 'lunch',     'Githeri + Cabbage stir-fry', JSON_ARRAY('githeri','cabbage','onion','coriander'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=2), 'dinner',    'Ugali + Omena + Sukuma', JSON_ARRAY('ugali','omena','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=3), 'breakfast', 'Coffee + Butternut Porridge (cinnamon)', JSON_ARRAY('coffee','butternut porridge','cinnamon'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=3), 'lunch',     'Rice + Chicken Stew + Sukuma', JSON_ARRAY('rice','chicken','carrots','peas','sukuma'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=3), 'dinner',    'Chapati + Beans + Cucumber salad', JSON_ARRAY('chapati','beans','cucumber'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=4), 'breakfast', 'Tea + Chapati (peanut butter)', JSON_ARRAY('tea','chapati','peanut butter'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=4), 'lunch',     'Ugali + Pork Stew + Cabbage', JSON_ARRAY('ugali','pork','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=4), 'dinner',    'Coconut Rice + Fish', JSON_ARRAY('rice','coconut','fish'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=5), 'breakfast', 'Butternut Porridge + Tea + Banana', JSON_ARRAY('butternut porridge','tea','banana'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=5), 'lunch',     'Githeri (with avocado & lemon)', JSON_ARRAY('githeri','avocado','lemon'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=5), 'dinner',    'Ugali + Beef Stew + Sukuma', JSON_ARRAY('ugali','beef','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=6), 'breakfast', 'Tea + Chapati + Avocado', JSON_ARRAY('tea','chapati','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=6), 'lunch',     'Rice + Chicken (grilled/stew) + Cabbage', JSON_ARRAY('rice','chicken','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=6), 'dinner',    'Ugali + Fish (garlic sauce) + Kachumbari', JSON_ARRAY('ugali','fish','garlic','kachumbari'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=7), 'breakfast', 'Coffee + Porridge (millet/maize) + Mango', JSON_ARRAY('coffee','porridge','mango'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=7), 'lunch',     'Pilau Rice + Goat/Beef + Kachumbari', JSON_ARRAY('pilau','goat','beef','kachumbari'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=7), 'dinner',    'Chapati + Beans (mashed) + Sukuma', JSON_ARRAY('chapati','beans','sukuma'), '', 0, NOW(), NOW());

-- Week 2
INSERT INTO meals (meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at) VALUES
  ((SELECT id FROM meal_days WHERE day_number=8),  'breakfast', 'Tea + Avocado + Porridge (sorghum)', JSON_ARRAY('tea','avocado','porridge'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=8),  'lunch',     'Ugali + Sukuma + Beans (fried)', JSON_ARRAY('ugali','sukuma','beans','onion'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=8),  'dinner',    'Rice + Fish (grilled tilapia) + Steamed Vegetables', JSON_ARRAY('rice','tilapia','mixed vegetables'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=9),  'breakfast', 'Tea + Chapati (sugar & ghee)', JSON_ARRAY('tea','chapati','sugar','ghee'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=9),  'lunch',     'Githeri (coriander & chili) + Cabbage', JSON_ARRAY('githeri','cabbage','coriander','chili'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=9),  'dinner',    'Ugali + Omena + Sukuma', JSON_ARRAY('ugali','omena','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=10), 'breakfast', 'Coffee + Millet Porridge', JSON_ARRAY('coffee','millet porridge'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=10), 'lunch',     'Rice + Chicken Stew + Sukuma (garlic)', JSON_ARRAY('rice','chicken','sukuma','garlic'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=10), 'dinner',    'Chapati + Beans + Carrot salad', JSON_ARRAY('chapati','beans','carrot'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=11), 'breakfast', 'Tea + Chapati (boiled egg)', JSON_ARRAY('tea','chapati','egg'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=11), 'lunch',     'Ugali + Pork Stew + Sukuma', JSON_ARRAY('ugali','pork','sukuma'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=11), 'dinner',    'Rice + Fish (lemon) + Cabbage', JSON_ARRAY('rice','fish','lemon','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=12), 'breakfast', 'Porridge (honey) + Tea', JSON_ARRAY('porridge','honey','tea'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=12), 'lunch',     'Githeri + Avocado (mashed)', JSON_ARRAY('githeri','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=12), 'dinner',    'Ugali + Beef Stew + Sukuma', JSON_ARRAY('ugali','beef','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=13), 'breakfast', 'Tea + Chapati + Avocado', JSON_ARRAY('tea','chapati','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=13), 'lunch',     'Rice + Chicken Stew + Cabbage', JSON_ARRAY('rice','chicken','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=13), 'dinner',    'Ugali + Omena (chili) + Kachumbari', JSON_ARRAY('ugali','omena','kachumbari','chili'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=14), 'breakfast', 'Coffee + Porridge (finger millet)', JSON_ARRAY('coffee','porridge'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=14), 'lunch',     'Pilau Rice + Pork Stew + Kachumbari', JSON_ARRAY('pilau','pork','kachumbari'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=14), 'dinner',    'Chapati + Sukuma + Beans', JSON_ARRAY('chapati','sukuma','beans'), '', 0, NOW(), NOW());

-- Week 3 (Detox on day 16)
INSERT INTO meals (meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at) VALUES
  ((SELECT id FROM meal_days WHERE day_number=15), 'breakfast', 'Tea + Porridge + Avocado', JSON_ARRAY('tea','porridge','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=15), 'lunch',     'Ugali + Beans (thick stew) + Sukuma', JSON_ARRAY('ugali','beans','sukuma'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=15), 'dinner',    'Rice + Fish (grilled tilapia) + Cabbage', JSON_ARRAY('rice','tilapia','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=16), 'breakfast', 'Seamoss Smoothie (mango + banana + gel)', JSON_ARRAY('seamoss','mango','banana'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=16), 'lunch',     'Githeri + Sukuma (light)', JSON_ARRAY('githeri','sukuma'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=16), 'dinner',    'Ugali + Omena (fried) + Kachumbari', JSON_ARRAY('ugali','omena','kachumbari'), '', 1, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=17), 'breakfast', 'Tea + Chapati', JSON_ARRAY('tea','chapati'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=17), 'lunch',     'Rice + Chicken Stew', JSON_ARRAY('rice','chicken'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=17), 'dinner',    'Chapati + Beans (with avocado)', JSON_ARRAY('chapati','beans','avocado'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=18), 'breakfast', 'Coffee + Porridge (jaggery)', JSON_ARRAY('coffee','porridge','jaggery'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=18), 'lunch',     'Ugali + Pork Stew + Cabbage', JSON_ARRAY('ugali','pork','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=18), 'dinner',    'Rice + Fish + Sukuma', JSON_ARRAY('rice','fish','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=19), 'breakfast', 'Tea + Porridge', JSON_ARRAY('tea','porridge'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=19), 'lunch',     'Githeri + Avocado (mashed)', JSON_ARRAY('githeri','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=19), 'dinner',    'Ugali + Beef Stew + Cabbage', JSON_ARRAY('ugali','beef','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=20), 'breakfast', 'Tea + Chapati', JSON_ARRAY('tea','chapati'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=20), 'lunch',     'Rice + Chicken (roasted/grilled) + Sukuma', JSON_ARRAY('rice','chicken','sukuma'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=20), 'dinner',    'Ugali + Fish + Kachumbari', JSON_ARRAY('ugali','fish','kachumbari'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=21), 'breakfast', 'Coffee + Porridge + Orange', JSON_ARRAY('coffee','porridge','orange'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=21), 'lunch',     'Pilau Rice + Goat/Beef + Kachumbari', JSON_ARRAY('pilau','goat','beef','kachumbari'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=21), 'dinner',    'Chapati + Beans + Sukuma', JSON_ARRAY('chapati','beans','sukuma'), '', 0, NOW(), NOW());

-- Week 4 (Detox on day 24)
INSERT INTO meals (meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at) VALUES
  ((SELECT id FROM meal_days WHERE day_number=22), 'breakfast', 'Porridge + Tea + Banana', JSON_ARRAY('porridge','tea','banana'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=22), 'lunch',     'Ugali + Sukuma + Beans', JSON_ARRAY('ugali','sukuma','beans'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=22), 'dinner',    'Rice + Fish (spiced) + Cabbage', JSON_ARRAY('rice','fish','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=23), 'breakfast', 'Tea + Chapati', JSON_ARRAY('tea','chapati'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=23), 'lunch',     'Githeri + Cabbage', JSON_ARRAY('githeri','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=23), 'dinner',    'Ugali + Omena (fried with onions & tomatoes)', JSON_ARRAY('ugali','omena','onion','tomato'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=24), 'breakfast', 'Seamoss Water + Cayenne + Fruit', JSON_ARRAY('seamoss','water','cayenne','pineapple','mango'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=24), 'lunch',     'Rice + Chicken Stew (light)', JSON_ARRAY('rice','chicken'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=24), 'dinner',    'Chapati + Sukuma + Beans', JSON_ARRAY('chapati','sukuma','beans'), '', 1, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=25), 'breakfast', 'Tea + Chapati + Peanut butter', JSON_ARRAY('tea','chapati','peanut butter'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=25), 'lunch',     'Ugali + Pork Stew + Sukuma', JSON_ARRAY('ugali','pork','sukuma'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=25), 'dinner',    'Rice + Fish + Cabbage', JSON_ARRAY('rice','fish','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=26), 'breakfast', 'Porridge (sorghum) + Tea', JSON_ARRAY('porridge','tea'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=26), 'lunch',     'Githeri + Avocado', JSON_ARRAY('githeri','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=26), 'dinner',    'Ugali + Beef Stew + Sukuma', JSON_ARRAY('ugali','beef','sukuma'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=27), 'breakfast', 'Tea + Chapati + Avocado', JSON_ARRAY('tea','chapati','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=27), 'lunch',     'Rice + Chicken Stew + Cabbage', JSON_ARRAY('rice','chicken','cabbage'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=27), 'dinner',    'Ugali + Omena + Kachumbari', JSON_ARRAY('ugali','omena','kachumbari'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=28), 'breakfast', 'Coffee + Porridge', JSON_ARRAY('coffee','porridge'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=28), 'lunch',     'Pilau Rice + Pork + Kachumbari', JSON_ARRAY('pilau','pork','kachumbari'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=28), 'dinner',    'Chapati + Beans + Sukuma', JSON_ARRAY('chapati','beans','sukuma'), '', 0, NOW(), NOW());

-- Week 5 (Detox on day 30)
INSERT INTO meals (meal_day_id, type, title, ingredients, steps, is_detox, created_at, updated_at) VALUES
  ((SELECT id FROM meal_days WHERE day_number=29), 'breakfast', 'Tea + Porridge + Avocado', JSON_ARRAY('tea','porridge','avocado'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=29), 'lunch',     'Ugali + Sukuma + Beans (coconut sauce)', JSON_ARRAY('ugali','sukuma','beans','coconut'), '', 0, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=29), 'dinner',    'Rice + Fish (grilled tilapia) + Cabbage', JSON_ARRAY('rice','fish','cabbage'), '', 0, NOW(), NOW()),

  ((SELECT id FROM meal_days WHERE day_number=30), 'breakfast', 'Seamoss Smoothie + Cayenne + Pineapple', JSON_ARRAY('seamoss','smoothie','cayenne','pineapple'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=30), 'lunch',     'Githeri + Cabbage', JSON_ARRAY('githeri','cabbage'), '', 1, NOW(), NOW()),
  ((SELECT id FROM meal_days WHERE day_number=30), 'dinner',    'Ugali + Omena + Sukuma', JSON_ARRAY('ugali','omena','sukuma'), '', 1, NOW(), NOW());

-- Prevent duplicates going forward
ALTER TABLE meals ADD UNIQUE KEY IF NOT EXISTS uniq_meals_day_type (meal_day_id, type);

COMMIT;
SET FOREIGN_KEY_CHECKS=1;
