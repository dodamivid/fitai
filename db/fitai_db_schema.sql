-- =====================================================================
-- D A T A B A S E   S E T U P
-- =====================================================================

DROP DATABASE IF EXISTS fitai_db;

CREATE DATABASE fitai_db
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE fitai_db;

-- =====================================================================
-- 1. USERS
-- =====================================================================

CREATE TABLE users (
  id_user INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(191) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('user','premium','admin') DEFAULT 'user',
  is_active BOOLEAN DEFAULT TRUE,
  last_login DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- 2. USER PROFILES
-- =====================================================================

CREATE TABLE user_profiles (
  id_profile INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  age INT,
  height DECIMAL(5,2),
  weight DECIMAL(5,2),
  level ENUM('beginner','intermediate','advanced'),
  goal ENUM('muscle','fatloss','tone','strength'),
  pr_squat DECIMAL(6,2),
  pr_bench DECIMAL(6,2),
  pr_deadlift DECIMAL(6,2),
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 3. EXERCISES
-- =====================================================================

CREATE TABLE exercises (
  id_exercise INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  category VARCHAR(100),
  muscles VARCHAR(200),
  equipment VARCHAR(100),
  difficulty ENUM('beginner','intermediate','advanced'),
  description TEXT,
  image_url VARCHAR(300),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- 4. ROUTINES
-- =====================================================================

CREATE TABLE routines (
  id_routine INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  routine_json JSON NOT NULL,
  ai_tokens_used INT DEFAULT 0,
  ai_latency_ms INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
  INDEX idx_user_date (id_user, created_at)
) ENGINE=InnoDB;

-- =====================================================================
-- 5. ROUTINE DAYS
-- =====================================================================

CREATE TABLE routine_days (
  id_routine_day INT AUTO_INCREMENT PRIMARY KEY,
  id_routine INT NOT NULL,
  day_number TINYINT NOT NULL,
  title VARCHAR(150),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_routine) REFERENCES routines(id_routine) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 6. ROUTINE EXERCISES
-- =====================================================================

CREATE TABLE routine_exercises (
  id_routine_exercise INT AUTO_INCREMENT PRIMARY KEY,
  id_routine_day INT NOT NULL,
  id_exercise INT NULL,
  exercise_name VARCHAR(150) NOT NULL,
  series INT,
  reps VARCHAR(20),
  rest_seconds INT,
  notes TEXT,
  FOREIGN KEY (id_routine_day) REFERENCES routine_days(id_routine_day) ON DELETE CASCADE,
  FOREIGN KEY (id_exercise) REFERENCES exercises(id_exercise) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =====================================================================
-- 7. PROGRESS
-- =====================================================================

CREATE TABLE progress (
  id_progress INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  weight DECIMAL(5,2),
  training_load DECIMAL(6,2),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
  INDEX idx_progress_user_date (id_user, created_at)
) ENGINE=InnoDB;


-- =====================================================================
-- 8. PROGRESS PHOTOS
-- =====================================================================

CREATE TABLE progress_photos (
  id_photo INT AUTO_INCREMENT PRIMARY KEY,
  id_progress INT NOT NULL,
  photo_url VARCHAR(300) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_progress) REFERENCES progress(id_progress) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 9. PAYMENTS
-- =====================================================================

CREATE TABLE payments (
  id_payment INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  amount DECIMAL(10,2),
  provider ENUM('stripe','paypal','oxxo','card'),
  status ENUM('pending','completed','failed') DEFAULT 'pending',
  reference VARCHAR(200),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 10. SUBSCRIPTIONS
-- =====================================================================

CREATE TABLE subscriptions (
  id_subscription INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  plan ENUM('monthly','yearly'),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status ENUM('active','expired','canceled') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 11. NOTIFICATION TOKENS
-- =====================================================================

CREATE TABLE notification_tokens (
  id_token INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  token VARCHAR(255) NOT NULL,
  device VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 12. LOGS
-- =====================================================================

CREATE TABLE logs (
  id_log BIGINT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NULL,
  action VARCHAR(100) NOT NULL,
  description TEXT,
  ip VARCHAR(100),
  user_agent VARCHAR(300),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =====================================================================
-- 13. FAILED LOGINS
-- =====================================================================

CREATE TABLE failed_logins (
  id_attempt INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(191),
  ip VARCHAR(100),
  tries INT DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- 14. ROUTINE HISTORY
-- =====================================================================

CREATE TABLE routine_history (
  id_record INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  id_routine INT NOT NULL,
  ai_tokens INT,
  latency_ms INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
  FOREIGN KEY (id_routine) REFERENCES routines(id_routine) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 15. ADMIN USERS
-- =====================================================================

CREATE TABLE admin_users (
  id_admin INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(191) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('superadmin','analyst','support') DEFAULT 'support',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- TRIGGERS
-- =====================================================================

CREATE TRIGGER trg_user_created
AFTER INSERT ON users
FOR EACH ROW
INSERT INTO logs (id_user, action, description)
VALUES (NEW.id_user, 'user_register', 'Nuevo usuario registrado');


CREATE TRIGGER trg_progress_insert
AFTER INSERT ON progress
FOR EACH ROW
INSERT INTO logs (id_user, action, description)
VALUES (NEW.id_user, 'progress_new', 'Usuario registró nuevo progreso');

-- =====================================================================
-- STORED PROCEDURES (CORREGIDOS)
-- =====================================================================

DELIMITER $$

-- SP 1: Registrar usuario
CREATE PROCEDURE sp_register_user(
  IN p_name VARCHAR(100),
  IN p_email VARCHAR(191),
  IN p_password VARCHAR(255)
)
BEGIN
  IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email ya registrado';
  END IF;

  INSERT INTO users (name, email, password_hash)
  VALUES (p_name, p_email, p_password);
END $$


-- SP 2: Activar Premium
CREATE PROCEDURE sp_activate_premium(
  IN p_user INT,
  IN p_plan VARCHAR(20),
  IN p_end DATE
)
BEGIN
  INSERT INTO subscriptions(id_user, plan, start_date, end_date)
  VALUES(p_user, p_plan, CURDATE(), p_end);

  UPDATE users SET role = 'premium' WHERE id_user = p_user;
END $$


-- SP 3: Log de rutina IA
CREATE PROCEDURE sp_log_routine(
  IN p_user INT,
  IN p_routine INT,
  IN p_tokens INT,
  IN p_latency INT
)
BEGIN
  INSERT INTO routine_history(id_user, id_routine, ai_tokens, latency_ms)
  VALUES(p_user, p_routine, p_tokens, p_latency);
END $$

DELIMITER ;

-- =====================================================================
-- END OF SCRIPT
-- =====================================================================

