-- create_roles.sql
-- Ejecutar como superuser (postgres)

-- Este archivo es un template. NO contiene credenciales reales.
-- Antes de ejecutarlo, reemplazar los valores de ejemplo.

-- CREACIÓN DE ROL DDL PARA LAS MIGRACIONES
-- CREACIÓN DE ROL PARA LA APP QUE LE PERMITA MANEJAR EL CRUD SOBRE TABLAS

-- #########################################################################################
-- ¿Qué función tiene cada rol?
-- 1. ddl_user: para ejecutar migraciones (Flyway). Necesita permisos de creación de tablas, secuencias, etc. No necesita permisos de lectura/escritura a datos.
-- 2. app_user: para la aplicación. Necesita permisos de lectura/escritura a las tablas, y de uso en el schema. No necesita permisos de creación.

DO $$
BEGIN
	-- CREAR O ACTUALIZAR EL DDL_USER
	IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ddl_user') THEN
		CREATE ROLE ddl_user WITH LOGIN PASSWORD 'CHANGE_ME_DDL_PASSWORD';
	ELSE
		ALTER ROLE ddl_user WITH LOGIN PASSWORD 'CHANGE_ME_DDL_PASSWORD';
	END IF;

	-- CREAR O ACTUALIZAR EL APP_USER
	IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_user') THEN
		CREATE ROLE app_user WITH PASSWORD 'CHANGE_ME_APP_PASSWORD';
	ELSE 
		ALTER ROLE app_user WITH PASSWORD 'CHANGE_ME_APP_PASSWORD';
	END IF;
END $$;

-- OTORGAMOS PERMISOS A NIVEL DE LA DB PARA PERMITIR CONECTARSE
DO $$
BEGIN 
	IF EXISTS (SELECT 1 FROM pg_database WHERE datname = 'Maps') THEN
		EXECUTE format('GRANT CONNECT ON DATABASE %I TO ddl_user', 'Maps');
		EXECUTE format('GRANT CONNECT ON DATABASE %I TO app_user', 'Maps');
	ELSE
		RAISE NOTICE 'Error. DB "Maps" not found. Please create DB if not exists or try again';
	END IF;
END $$;

-- HACER AL DDL_USER OWNER EL SCHEMA PUBLIC Y DARLE PERMISOS MINIMOS REQUERIDOS A LOS ROLES
ALTER SCHEMA public OWNER TO ddl_user;
GRANT USAGE ON SCHEMA public TO app_user;
GRANT CREATE ON SCHEMA public TO ddl_user;

-- PRIVIGELIOS INICIALES PARA OBJETOS EXISTENTES (Si es que hay)
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_user;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO app_user;

-- DAMOS PERMISOS PARA QUE APP_USER PUEDA USAR TAMBIÉN LAS NUEVAS TABLAS QUE SE CREEN
ALTER DEFAULT PRIVILEGES FOR ROLE ddl_user IN SCHEMA public
	GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_user;