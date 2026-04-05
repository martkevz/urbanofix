-- Ejecutar esta extensión como usuario Postgre o Superusuario
-- CREATE EXTENSION IF NOT EXISTS "pgcrypto";       -- gen_random_uuid()
-- CREATE EXTENSION IF NOT EXISTS postgis;          -- PostGIS

-- A partir de aquí, ejecutar como el usuario encargado de las migraciones

-- ENUMS:
CREATE TYPE user_role AS ENUM (
    'CITIZEN',
    'TECHNICIAN',
    'MANAGER',
    'ADMIN'
);

CREATE TYPE notification_channel AS ENUM (
    'EMAIL',
    'SMS',
    'PUSH'
);

CREATE TYPE report_state AS ENUM (
    'REPORTED',
    'VALIDATED',
    'REJECTED',
    'ASSIGNED',
    'IN_TRANSIT',
    'IN_PROGRESS',
    'RESOLVED',
    'NO_PROCEDE'
);

CREATE TYPE severity_t AS ENUM (
    'LOW',
    'MEDIUM',
    'HIGH'
);

-- TABLAS:

CREATE TABLE users (
	user_id VARCHAR(100) NOT NULL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'CITIZEN',
    phone VARCHAR(20),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

-- Trigger simple para updated_at en users
CREATE OR REPLACE FUNCTION fn_update_timestamp() RETURNS trigger AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();

CREATE TABLE categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL,
    code VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

INSERT INTO categories(code,name) VALUES
    ('pothole','Bache'),
    ('pipe','Tubería'),
    ('pole','Poste'),
    ('other','Otro');

CREATE TABLE zones (
    zone_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    geom geometry(Polygon, 4326) NOT NULL,
    metadata JSONB,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
);

CREATE INDEX zones_geom_gist ON zones USING GIST(geom);

CREATE TABLE reports (
    report_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category_id INTEGER NOT NULL REFERENCES categories(category_id),
    zone_id UUID REFERENCES zones(zone_id), -- opcional: puede ser NULL si la zona no está mapeada.,
    severity severity_t NOT NULL DEFAULT 'LOW',
    state report_state NOT NULL DEFAULT 'REPORTED',
    reporter_id VARCHAR(255) NOT NULL REFERENCES users(user_id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
    occurred_at TIMESTAMP WITH TIME ZONE,
    location geography(Point, 4326) NOT NULL,
    location_text VARCHAR(255),
    duplicate_of UUID REFERENCES reports(report_id),
    priority INTEGER NOT NULL DEFAULT 0,
    metadata JSONB,
	tsv tsvector,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_duplicate_self CHECK (duplicate_of IS NULL OR duplicate_of <> report_id)
);

-- INDICES PARA REPORT:

CREATE INDEX reports_location_gist ON reports USING GIST(location);
CREATE INDEX idx_reports_state ON reports(state);
CREATE INDEX idx_reports_reporter ON reports(reporter_id);
CREATE INDEX idx_reports_priority ON reports(priority);

-- Full text search index on title+description
CREATE INDEX idx_reports_tsv ON reports USING GIN(tsv);

--  tsvector trigger (búsqueda full-text) when title/description change
CREATE FUNCTION reports_tsv_trigger() RETURNS trigger AS $$
begin
    new.tsv := to_tsvector('spanish', coalesce(new.title,'') || ' ' || coalesce(new.description,''));
    return new;
end
$$ LANGUAGE plpgsql;

----------------------------------------------------------------------------------------------------------------------------
CREATE TRIGGER trg_reports_tsv BEFORE INSERT OR UPDATE ON reports
FOR EACH ROW EXECUTE FUNCTION reports_tsv_trigger();
----------------------------------------------------------------------------------------------------------------------------
-- Trigger para actualizar updated_at en reports
CREATE TRIGGER trg_reports_updated_at BEFORE UPDATE ON reports
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();
----------------------------------------------------------------------------------------------------------------------------

CREATE TABLE report_photos (
    report_photo_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    report_id UUID NOT NULL REFERENCES reports(report_id) ON DELETE CASCADE,
    uploaded_by VARCHAR(255) NOT NULL REFERENCES users(user_id),
    url TEXT NOT NULL,
    thumbnail_url TEXT,
    mime_type TEXT,
    size_bytes BIGINT,
    uploaded_at TIMESTAMPTZ,
    metadata JSONB,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_report_photos_report ON report_photos(report_id);

CREATE TABLE assignments (
    assignment_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    report_id UUID NOT NULL REFERENCES reports(report_id) ON DELETE CASCADE,
    assigned_by VARCHAR(255) REFERENCES users(user_id),
    assigned_at TIMESTAMPTZ,
    accepted_at TIMESTAMPTZ,
    status report_state NOT NULL DEFAULT 'ASSIGNED',
    notes TEXT,
    metadata JSONB
);

-- tabla puente simple: N:M 
CREATE TABLE assignment_technicians (
    assignment_id UUID NOT NULL REFERENCES assignments(assignment_id) ON DELETE CASCADE,
    technician_id VARCHAR(255) NOT NULL REFERENCES users(user_id),
    PRIMARY KEY (assignment_id, technician_id)
);

CREATE INDEX idx_assignment_technicians_user ON assignment_technicians(technician_id);

CREATE TABLE comments (
    comment_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    report_id UUID REFERENCES reports(report_id) ON DELETE CASCADE,
    author_id VARCHAR(255) REFERENCES users(user_id),
    is_public BOOLEAN NOT NULL DEFAULT TRUE,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY NOT NULL DEFAULT gen_random_uuid(),
    user_id VARCHAR(255) REFERENCES users(user_id),
    notification_channel notification_channel NOT NULL,
    payload JSONB,
    status TEXT,
    created_at TIMESTAMPTZ
);

CREATE TABLE report_history (
    report_history_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL,
    report_id UUID REFERENCES reports(report_id) ON DELETE CASCADE,
    performed_by VARCHAR(255) REFERENCES users(user_id),
    action TEXT NOT NULL,
    old_state TEXT,
    new_state TEXT,
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL,
    metadata JSONB
);

----------------------------------------------------------------------------------------------------------------------------
-- 11. Simple trigger to log state changes (ejemplo)
CREATE OR REPLACE FUNCTION fn_log_report_history() RETURNS trigger AS $$
DECLARE
    actor_uuid UUID := NULL;
BEGIN
    -- intentar leer usuario desde la connection setting.
    BEGIN
        actor_uuid := current_setting('app.current_user', true)::UUID;
        EXCEPTION WHEN others THEN
        actor_uuid := NULL;
    END;

    IF (TG_OP = 'UPDATE') THEN
        IF NEW.state IS DISTINCT FROM OLD.state OR NEW.updated_at IS DISTINCT FROM OLD.updated_at THEN
        INSERT INTO report_history(report_id, action, old_state, new_state, performed_by, created_at)
        VALUES (NEW.report_id, 'update', OLD.state::text, NEW.state::text, actor_uuid, now());
    END IF;
RETURN NEW;
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO report_history(report_id, action, old_state, new_state, performed_by, created_at)
        VALUES (NEW.report_id, 'create', NULL, NEW.state::text, actor_uuid, now());
        RETURN NEW;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_report_history AFTER INSERT OR UPDATE ON reports
FOR EACH ROW EXECUTE FUNCTION fn_log_report_history();

----------------------------------------------------------------------------------------------------------------------------
-- VIEWS IMPORTANTES --------------------------------------------------------------------------------------------------
CREATE VIEW recent_reports AS
SELECT report_id, title, state, severity, created_at, location
FROM reports
WHERE created_at > now() - INTERVAL '30 days';

-- SELECT * FROM recent_reports;