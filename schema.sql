
-- ============================================================
-- Fitment & Diagnostics Portal — Complete MySQL 8.0 Schema
-- Engine: InnoDB, Charset: utf8mb4
-- Created: 2025-10-03
-- Notes:
-- - Designed to support SKU-to-vehicle fitment using criteria groups,
--   plus a diagnostics layer (problems → services → master parts).
-- - Safe defaults (users default to 'user'), strong uniqueness,
--   and helpful indexes for lookups.
-- ============================================================

-- You can uncomment the next lines to create/use a database
-- CREATE DATABASE IF NOT EXISTS fitment_portal CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
-- USE fitment_portal;

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- For idempotency in dev environments
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS group_criteria;
DROP TABLE IF EXISTS fitment_groups;
DROP TABLE IF EXISTS skus;
DROP TABLE IF EXISTS problem_service_links;
DROP TABLE IF EXISTS problems;
DROP TABLE IF EXISTS service_master_parts;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS master_parts;
DROP TABLE IF EXISTS models;
DROP TABLE IF EXISTS brands;
DROP TABLE IF EXISTS variants;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- USERS
-- ============================================================
CREATE TABLE users (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email           VARCHAR(320)    NOT NULL,
  password_hash   VARCHAR(255)    NOT NULL,
  role            ENUM('admin','manager','editor','user') NOT NULL DEFAULT 'user',
  is_active       TINYINT(1)      NOT NULL DEFAULT 1,
  created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- BRANDS
-- ============================================================
CREATE TABLE brands (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(128)    NOT NULL,
  created_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_brands_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- MODELS (base model name + optional generation tag; trim/features elsewhere)
-- ============================================================
CREATE TABLE models (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  brand_id     BIGINT UNSIGNED NOT NULL,
  name         VARCHAR(160)    NOT NULL,
  year_start   SMALLINT UNSIGNED NULL,
  year_end     SMALLINT UNSIGNED NULL,
  -- Canonical allowed options for this model (sync with variants table)
  fuel_stages  JSON NULL,
  features     JSON NULL,
  created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_models_brand
    FOREIGN KEY (brand_id) REFERENCES brands(id)
    ON DELETE CASCADE ON UPDATE RESTRICT,
  UNIQUE KEY ux_models_brand_name (brand_id, name),
  KEY ix_models_brand (brand_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- VARIANTS (lookup of canonical values)
-- - type: FEATURE (Disc, Drum, ABS, Alloy wheels, …)
-- - type: FUEL_STAGE (BS6, BS4, Euro3, …)
-- ============================================================
CREATE TABLE variants (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  type       ENUM('FEATURE','FUEL_STAGE') NOT NULL,
  name       VARCHAR(120) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_variants_type_name (type, name),
  KEY ix_variants_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- MASTER PARTS (canonical part names, e.g., "Air Filter")
-- ============================================================
CREATE TABLE master_parts (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(160)    NOT NULL,
  created_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_master_parts_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- SERVICES (procedures carried out during repair/maintenance)
-- ============================================================
CREATE TABLE services (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(160)    NOT NULL,
  description TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_services_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- SERVICE ↔ MASTER PARTS (many-to-many)
-- ============================================================
CREATE TABLE service_master_parts (
  service_id     BIGINT UNSIGNED NOT NULL,
  master_part_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (service_id, master_part_id),
  CONSTRAINT fk_smp_service
    FOREIGN KEY (service_id) REFERENCES services(id)
    ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT fk_smp_master_part
    FOREIGN KEY (master_part_id) REFERENCES master_parts(id)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- PROBLEMS (symptoms)
-- ============================================================
CREATE TABLE problems (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(200)    NOT NULL,
  description TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_problems_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- PROBLEM → SERVICE links with probability (0-100)
-- ============================================================
CREATE TABLE problem_service_links (
  problem_id  BIGINT UNSIGNED NOT NULL,
  service_id  BIGINT UNSIGNED NOT NULL,
  probability TINYINT UNSIGNED NOT NULL DEFAULT 50, -- 0..100
  notes       VARCHAR(255) NULL,
  PRIMARY KEY (problem_id, service_id),
  CONSTRAINT fk_psl_problem
    FOREIGN KEY (problem_id) REFERENCES problems(id)
    ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT fk_psl_service
    FOREIGN KEY (service_id) REFERENCES services(id)
    ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- SKUs (sellable items), tied to a single master part
-- ============================================================
CREATE TABLE skus (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sku_code        VARCHAR(100)    NOT NULL,
  name            VARCHAR(200)    NOT NULL,
  master_part_id  BIGINT UNSIGNED NOT NULL,
  mrp_cents       INT UNSIGNED NULL, -- store minor units
  currency        CHAR(3) NULL,      -- e.g., 'INR'
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_skus_code (sku_code),
  KEY ix_skus_master_part (master_part_id),
  CONSTRAINT fk_skus_master_part
    FOREIGN KEY (master_part_id) REFERENCES master_parts(id)
    ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- FITMENT GROUPS: attach a set of criteria to a single SKU
-- ============================================================
CREATE TABLE fitment_groups (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sku_id     BIGINT UNSIGNED NOT NULL,
  label      VARCHAR(160) NULL, -- optional human label (e.g., "Activa 6G BS6 Disc")
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_fitment_groups_sku (sku_id),
  CONSTRAINT fk_fitment_groups_sku
    FOREIGN KEY (sku_id) REFERENCES skus(id)
    ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- GROUP CRITERIA: each row is a rule inside a fitment group
-- crit_type:
--   BRAND      → crit_value = canonical brand name (text)
--   MODEL      → crit_value = canonical model name (text)
--   FUEL_STAGE → crit_value = canonical fuel stage (e.g., BS6)
--   FEATURE    → crit_value = canonical feature (e.g., Disc, ABS)
--   YEAR_RANGE → crit_value = 'YYYY-YYYY' (inclusive) or single 'YYYY'
-- ============================================================
CREATE TABLE group_criteria (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  group_id   BIGINT UNSIGNED NOT NULL,
  crit_type  ENUM('BRAND','MODEL','FUEL_STAGE','FEATURE','YEAR_RANGE') NOT NULL,
  crit_value VARCHAR(160) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY ux_group_criteria (group_id, crit_type, crit_value),
  KEY ix_gc_type_value (crit_type, crit_value),
  KEY ix_gc_group (group_id),
  CONSTRAINT fk_group_criteria_group
    FOREIGN KEY (group_id) REFERENCES fitment_groups(id)
    ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================
-- OPTIONAL: Seed a minimal set of canonical variants and roles
-- (For production, manage via migrations/seed scripts; avoid default admin.)
-- ============================================================

-- Fuel stages
INSERT INTO variants (type, name) VALUES
('FUEL_STAGE','BS6'), ('FUEL_STAGE','BS4'), ('FUEL_STAGE','BS3'), ('FUEL_STAGE','Euro3'), ('FUEL_STAGE','Euro2')
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- Common features
INSERT INTO variants (type, name) VALUES
('FEATURE','Disc'), ('FEATURE','Drum'), ('FEATURE','ABS'), ('FEATURE','Alloy wheels'), ('FEATURE','Kick Start'), ('FEATURE','Self Start')
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- Example roles: create a single non-admin user placeholder (replace password_hash)
-- INSERT INTO users (email, password_hash, role) VALUES
-- ('owner@example.com', '<bcrypt-or-argon2-hash>', 'admin'); -- set via secure migration only

-- ============================================================
-- RECOMMENDED VIEWS (optional) — examples for quick querying
-- ============================================================

-- View: quick SKU to criteria
CREATE OR REPLACE VIEW v_sku_fitment AS
SELECT
  fg.id          AS fitment_group_id,
  s.id           AS sku_id,
  s.sku_code,
  s.name         AS sku_name,
  GROUP_CONCAT(CONCAT(gc.crit_type, ':', gc.crit_value) ORDER BY gc.crit_type SEPARATOR ' | ') AS criteria
FROM fitment_groups fg
JOIN skus s ON s.id = fg.sku_id
LEFT JOIN group_criteria gc ON gc.group_id = fg.id
GROUP BY fg.id, s.id, s.sku_code, s.name;

-- View: model catalog with brand
CREATE OR REPLACE VIEW v_brand_models AS
SELECT
  b.name AS brand,
  m.name AS model,
  m.year_start,
  m.year_end,
  m.fuel_stages,
  m.features
FROM models m
JOIN brands b ON b.id = m.brand_id
ORDER BY b.name, m.name;

-- ============================================================
-- DONE
-- ============================================================
