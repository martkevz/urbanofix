-- Ejecutar como superusuario o usuario con permisos para eliminar tablas, tipos y funciones

-- ============================================
-- DROPS para el esquema (tablas, índices, triggers, funciones, tipos)
-- ============================================

-- 1. Triggers que dependen de funciones
DROP TRIGGER IF EXISTS trg_users_updated_at ON users;
DROP TRIGGER IF EXISTS trg_reports_tsv ON reports;
DROP TRIGGER IF EXISTS trg_reports_updated_at ON reports;
DROP TRIGGER IF EXISTS trg_report_history ON reports;

-- 2. Funciones de trigger
DROP FUNCTION IF EXISTS fn_update_timestamp() CASCADE;
DROP FUNCTION IF EXISTS reports_tsv_trigger() CASCADE;
DROP FUNCTION IF EXISTS fn_log_report_history() CASCADE;

-- 3. Índices adicionales (los creados automáticamente por PRIMARY KEY / UNIQUE se eliminan al dropear la tabla)
DROP INDEX IF EXISTS zones_geom_gist; 
DROP INDEX IF EXISTS reports_location_gist; 
DROP INDEX IF EXISTS idx_reports_state; 
DROP INDEX IF EXISTS idx_reports_reporter;
DROP INDEX IF EXISTS idx_reports_priority; 
DROP INDEX IF EXISTS idx_reports_tsv; 
DROP INDEX IF EXISTS idx_report_photos_report; 

-- 4. Tablas (ordenadas por dependencias para evitar errores)
DROP TABLE IF EXISTS assignment_technicians CASCADE;
DROP TABLE IF EXISTS report_photos CASCADE;
DROP TABLE IF EXISTS comments CASCADE;
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS report_history CASCADE;
DROP TABLE IF EXISTS assignments CASCADE;
DROP TABLE IF EXISTS reports CASCADE;
DROP TABLE IF EXISTS zones CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS spatial_ref_sys CASCADE;
DROP TABLE IF EXISTS flyway_schema_history CASCADE;

-- 5. Tipos ENUM
DROP TYPE IF EXISTS user_role CASCADE;
DROP TYPE IF EXISTS report_state CASCADE;
DROP TYPE IF EXISTS severity_t CASCADE;
DROP TYPE IF EXISTS notification_channel CASCADE;

-- 6. Views:
DROP VIEW IF EXISTS recent_reports CASCADE;

-- 7. Extensiones.
DROP EXTENSION IF EXISTS "pgcrypto";
DROP EXTENSION IF EXISTS postgis;