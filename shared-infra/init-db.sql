CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
                                     id BIGSERIAL PRIMARY KEY,
                                     name VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_users_role
    CHECK (role IN ('ADMINISTRADOR', 'COLABORADOR'))
    );

CREATE TABLE IF NOT EXISTS spaces (
                                      id BIGSERIAL PRIMARY KEY,
                                      name VARCHAR(120) NOT NULL,
    type VARCHAR(40) NOT NULL,
    capacity INT NOT NULL,
    floor INT NOT NULL,
    location VARCHAR(160) NOT NULL,
    has_projector BOOLEAN NOT NULL DEFAULT FALSE,
    has_air_conditioning BOOLEAN NOT NULL DEFAULT FALSE,
    has_whiteboard BOOLEAN NOT NULL DEFAULT FALSE,
    has_monitor BOOLEAN NOT NULL DEFAULT FALSE,
    other_resources VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_spaces_type
    CHECK (type IN ('SALA_JUNTAS', 'ESCRITORIO_INDIVIDUAL')),

    CONSTRAINT chk_spaces_status
    CHECK (status IN ('ACTIVO', 'INACTIVO')),

    CONSTRAINT chk_spaces_capacity
    CHECK (capacity > 0)
    );

CREATE TABLE IF NOT EXISTS bookings (
                                        id BIGSERIAL PRIMARY KEY,
                                        user_id BIGINT NOT NULL,
                                        space_id BIGINT NOT NULL,
                                        booking_date DATE NOT NULL,
                                        start_time TIME NOT NULL,
                                        end_time TIME NOT NULL,
                                        attendees INT NOT NULL,
                                        status VARCHAR(20) NOT NULL DEFAULT 'ACTIVA',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_bookings_user
    FOREIGN KEY (user_id) REFERENCES users(id),

    CONSTRAINT fk_bookings_space
    FOREIGN KEY (space_id) REFERENCES spaces(id),

    CONSTRAINT chk_bookings_status
    CHECK (status IN ('ACTIVA', 'CANCELADA', 'FINALIZADA')),

    CONSTRAINT chk_bookings_attendees
    CHECK (attendees > 0),

    CONSTRAINT chk_bookings_time_range
    CHECK (end_time > start_time)
    );

CREATE INDEX IF NOT EXISTS idx_bookings_space_date_time
    ON bookings(space_id, booking_date, start_time, end_time);

CREATE INDEX IF NOT EXISTS idx_bookings_user
    ON bookings(user_id);

CREATE INDEX IF NOT EXISTS idx_bookings_status
    ON bookings(status);

CREATE INDEX IF NOT EXISTS idx_spaces_type_capacity_status
    ON spaces(type, capacity, status);

INSERT INTO users (id, name, email, password, role, active)
VALUES
    (1, 'Mario Juarez', 'admin@corporativoalpha.com', crypt('Admin123', gen_salt('bf', 10)), 'ADMINISTRADOR', TRUE),
    (2, 'Carlos Méndez', 'carlos.mendez@corporativoalpha.com', crypt('User123', gen_salt('bf', 10)), 'COLABORADOR', TRUE),
    (3, 'Ana Torres', 'ana.torres@corporativoalpha.com', crypt('User123', gen_salt('bf', 10)), 'COLABORADOR', TRUE)
    ON CONFLICT (email) DO UPDATE SET
    name = EXCLUDED.name,
                               password = EXCLUDED.password,
                               role = EXCLUDED.role,
                               active = EXCLUDED.active,
                               updated_at = CURRENT_TIMESTAMP;

TRUNCATE TABLE bookings, spaces RESTART IDENTITY CASCADE;

INSERT INTO spaces (
    name, type, capacity, floor, location,
    has_projector, has_air_conditioning, has_whiteboard, has_monitor, other_resources, status, created_at, updated_at
)
VALUES
    ('Sala Cierre de Ventas', 'SALA_JUNTAS', 6, 1, 'Edificio A - Zona Ventas', true, true, true, false, 'Teléfono de conferencia', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala de Presentaciones', 'SALA_JUNTAS', 12, 1, 'Edificio A - Zona Ventas', true, true, true, true, 'Sistema de audio', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Onboarding', 'SALA_JUNTAS', 4, 1, 'Edificio A - Zona Ventas', false, true, true, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 01', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 02', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 03', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 04', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 05', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 06', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ventas 07', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio A - Zona Ventas', false, true, false, true, 'Silla ergonómica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Creativa', 'SALA_JUNTAS', 8, 2, 'Edificio A - Zona Marketing', true, true, true, true, 'Apple TV, Pufs', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Focus Group', 'SALA_JUNTAS', 15, 2, 'Edificio A - Zona Marketing', true, true, true, true, 'Cámara Gesell, Micrófonos', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Diseño 01', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, 'Monitor 4K', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Diseño 02', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, 'Monitor 4K', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Diseño 03', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, 'Monitor 4K', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Marketing 01', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Marketing 02', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Marketing 03', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Marketing 04', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Marketing 05', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio A - Zona Marketing', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Scrum Master', 'SALA_JUNTAS', 10, 1, 'Edificio B - Zona Desarrollo', true, true, true, true, 'Pantalla táctil', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Code Review', 'SALA_JUNTAS', 5, 1, 'Edificio B - Zona Desarrollo', false, true, true, true, 'Doble monitor', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala War Room', 'SALA_JUNTAS', 20, 1, 'Edificio B - Zona Desarrollo', true, true, true, true, 'Múltiples pizarrones', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 01', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 02', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 03', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 04', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 05', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 06', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Dev 07', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Stand-up desk, Monitor Ultrawide', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio QA 01', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Dispositivos de prueba', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio QA 02', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Dispositivos de prueba', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio SysAdmin 01', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Acceso a rack', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio SysAdmin 02', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, true, 'Acceso a rack', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Cabina Silenciosa', 'ESCRITORIO_INDIVIDUAL', 1, 1, 'Edificio B - Zona Desarrollo', false, true, false, false, 'Aislamiento acústico', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Junta Directiva', 'SALA_JUNTAS', 25, 3, 'Edificio C - Zona Ejecutiva', true, true, true, true, 'Sistema de videoconferencia Polycom', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Estrategia', 'SALA_JUNTAS', 12, 3, 'Edificio C - Zona Ejecutiva', true, true, true, true, 'Servicio de cafetería', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Entrevistas A', 'SALA_JUNTAS', 3, 2, 'Edificio C - Zona Recursos Humanos', false, true, false, false, 'Ambiente relajado', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Sala Entrevistas B', 'SALA_JUNTAS', 3, 2, 'Edificio C - Zona Recursos Humanos', false, true, false, false, 'Ambiente relajado', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ejecutivo 01', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Vista panorámica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ejecutivo 02', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Vista panorámica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ejecutivo 03', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Vista panorámica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Ejecutivo 04', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Vista panorámica', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio RRHH 01', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio C - Zona Recursos Humanos', false, true, false, true, 'Archivero con llave', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio RRHH 02', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio C - Zona Recursos Humanos', false, true, false, true, 'Archivero con llave', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio RRHH 03', 'ESCRITORIO_INDIVIDUAL', 1, 2, 'Edificio C - Zona Recursos Humanos', false, true, false, true, null, 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Finanzas 01', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Calculadora financiera', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Finanzas 02', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Doble monitor', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Legal 01', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Impresora local', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Escritorio Legal 02', 'ESCRITORIO_INDIVIDUAL', 1, 3, 'Edificio C - Zona Ejecutiva', false, true, false, true, 'Impresora local', 'ACTIVO', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

SELECT setval('users_id_seq', COALESCE((SELECT MAX(id) FROM users), 1), (SELECT COUNT(*) > 0 FROM users));
SELECT setval('spaces_id_seq', COALESCE((SELECT MAX(id) FROM spaces), 1), (SELECT COUNT(*) > 0 FROM spaces));
SELECT setval('bookings_id_seq', COALESCE((SELECT MAX(id) FROM bookings), 1), (SELECT COUNT(*) > 0 FROM bookings));