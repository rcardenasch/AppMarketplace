-- SCRIPT INICIAL
-- =====================================================
-- 1. EXTENSIONES
-- =====================================================
SELECT version(); --PostgreSQL 18.3 on x86_64-windows, compiled by msvc-19.44.35223, 64-bit

CREATE EXTENSION IF NOT EXISTS vector;

-- =====================================================
-- 2. USUARIOS
-- =====================================================

CREATE TABLE usuarios (
    id BIGSERIAL PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    telefono VARCHAR(20),

    rol VARCHAR(20) NOT NULL
        CHECK (rol IN ('ADMIN', 'CLIENTE', 'PRESTADOR')),

    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 3. CATEGORIAS
-- =====================================================

CREATE TABLE categorias (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    slug VARCHAR(120) UNIQUE NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE
);

-- =====================================================
-- 4. SERVICIOS
-- =====================================================

CREATE TABLE servicios (
    id BIGSERIAL PRIMARY KEY,
    categoria_id BIGINT NOT NULL
        REFERENCES categorias(id),

    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE
);

-- =====================================================
-- 5. PERFIL PROFESIONAL
-- =====================================================

CREATE TABLE perfil_profesional (
    id BIGSERIAL PRIMARY KEY,

    usuario_id BIGINT UNIQUE NOT NULL
        REFERENCES usuarios(id),

    descripcion TEXT NOT NULL,

    experiencia_anios INTEGER DEFAULT 0,

    ciudad VARCHAR(100) NOT NULL,
    distrito VARCHAR(100),

    latitud NUMERIC(10,7),
    longitud NUMERIC(10,7),

    embedding VECTOR(384),

    puntuacion NUMERIC(3,2) DEFAULT 0,
    trabajos_completados INTEGER DEFAULT 0,

    certificado BOOLEAN DEFAULT FALSE,

    estado VARCHAR(20) DEFAULT 'PENDIENTE'
        CHECK (estado IN (
            'PENDIENTE',
            'ACTIVO',
            'SUSPENDIDO',
            'RECHAZADO'
        )),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 6. ESPECIALIDADES DEL PRESTADOR
-- =====================================================

CREATE TABLE perfil_categorias (
    id BIGSERIAL PRIMARY KEY,

    perfil_id BIGINT NOT NULL
        REFERENCES perfil_profesional(id),

    categoria_id BIGINT NOT NULL
        REFERENCES categorias(id),

    UNIQUE(perfil_id, categoria_id)
);

-- =====================================================
-- 7. CERTIFICACIONES
-- =====================================================

CREATE TABLE certificaciones (
    id BIGSERIAL PRIMARY KEY,

    perfil_id BIGINT NOT NULL
        REFERENCES perfil_profesional(id),

    tipo VARCHAR(100) NOT NULL,
    observaciones TEXT,

    estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE'
        CHECK (estado IN (
            'PENDIENTE',
            'APROBADA',
            'RECHAZADA',
            'VENCIDA'
        )),

    fecha_emision DATE,
    fecha_vencimiento DATE,

    evaluador_id BIGINT REFERENCES usuarios(id),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 8. DEMANDAS
-- =====================================================

CREATE TABLE demandas (
    id BIGSERIAL PRIMARY KEY,

    cliente_id BIGINT NOT NULL
        REFERENCES usuarios(id),

    categoria_id BIGINT NOT NULL
        REFERENCES categorias(id),

    servicio_id BIGINT REFERENCES servicios(id),

    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT NOT NULL,

    embedding VECTOR(384),

    ciudad VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,

    latitud NUMERIC(10,7),
    longitud NUMERIC(10,7),

    presupuesto NUMERIC(12,2),

    estado VARCHAR(25) DEFAULT 'PUBLICADA'
        CHECK (estado IN (
            'BORRADOR',
            'PUBLICADA',
            'EN_MATCHING',
            'ASIGNADA',
            'EN_PROCESO',
            'COMPLETADA',
            'CANCELADA'
        )),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 9. MATCHES
-- =====================================================

CREATE TABLE matches (
    id BIGSERIAL PRIMARY KEY,

    demanda_id BIGINT NOT NULL
        REFERENCES demandas(id),

    perfil_id BIGINT NOT NULL
        REFERENCES perfil_profesional(id),

    similitud NUMERIC(8,6),
    score NUMERIC(8,6),

    estado VARCHAR(20) DEFAULT 'PENDIENTE'
        CHECK (estado IN (
            'PENDIENTE',
            'NOTIFICADO',
            'ACEPTADO',
            'RECHAZADO',
            'EXPIRADO'
        )),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE(demanda_id, perfil_id)
);

-- =====================================================
-- 10. CONTRATOS
-- =====================================================

CREATE TABLE contratos (
    id BIGSERIAL PRIMARY KEY,

    demanda_id BIGINT NOT NULL
        REFERENCES demandas(id),

    prestador_id BIGINT NOT NULL
        REFERENCES usuarios(id),

    monto NUMERIC(12,2) NOT NULL,

    estado VARCHAR(20) DEFAULT 'PENDIENTE'
        CHECK (estado IN (
            'PENDIENTE',
            'ACEPTADO',
            'EN_PROCESO',
            'COMPLETADO',
            'CANCELADO'
        )),

    fecha_inicio TIMESTAMP,
    fecha_fin TIMESTAMP,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 11. CALIFICACIONES
-- =====================================================

CREATE TABLE calificaciones (
    id BIGSERIAL PRIMARY KEY,

    contrato_id BIGINT UNIQUE NOT NULL
        REFERENCES contratos(id),

    cliente_id BIGINT NOT NULL
        REFERENCES usuarios(id),

    prestador_id BIGINT NOT NULL
        REFERENCES usuarios(id),

    estrellas INTEGER NOT NULL
        CHECK (estrellas BETWEEN 1 AND 5),

    comentario TEXT,

    hitos JSONB DEFAULT '{}'::JSONB,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 12. INDICES
-- =====================================================

CREATE INDEX idx_perfil_estado
ON perfil_profesional(estado, certificado);

CREATE INDEX idx_perfil_ciudad
ON perfil_profesional(ciudad, distrito);

CREATE INDEX idx_perfil_categorias
ON perfil_categorias(categoria_id, perfil_id);

CREATE INDEX idx_demanda_cliente
ON demandas(cliente_id);

CREATE INDEX idx_demanda_estado
ON demandas(estado);

CREATE INDEX idx_matches_demanda
ON matches(demanda_id, score DESC);

CREATE INDEX idx_certificaciones_vigencia
ON certificaciones(perfil_id, estado, fecha_vencimiento);

-- Índices vectoriales para búsqueda aproximada.
CREATE INDEX idx_perfil_embedding
ON perfil_profesional
USING hnsw (embedding vector_cosine_ops);

CREATE INDEX idx_demanda_embedding
ON demandas
USING hnsw (embedding vector_cosine_ops);

-- SCRIPT CAMIOS

CREATE TABLE ubicaciones (
    id SERIAL PRIMARY KEY,
    perfil_id INTEGER NOT NULL UNIQUE,
    departamento VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    direccion VARCHAR(250),
    referencia VARCHAR(250),
    latitud NUMERIC(10, 7),
    longitud NUMERIC(10, 7),
    radio_atencion_km NUMERIC(6, 2) NOT NULL DEFAULT 10,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT (NOW() AT TIME ZONE 'utc'),
    updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT (NOW() AT TIME ZONE 'utc'),
    
    CONSTRAINT fk_ubicaciones_perfil
        FOREIGN KEY (perfil_id)
        REFERENCES perfil_profesional (id)
        ON DELETE CASCADE
);



-- Índice explícito (aunque UNIQUE ya crea un índice automático en PostgreSQL)
CREATE INDEX idx_ubicaciones_perfil_id ON ubicaciones (perfil_id);

-- Función y trigger para replicar el comportamiento de onupdate=datetime.utcnow
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = (NOW() AT TIME ZONE 'utc');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_ubicaciones_updated_at
    BEFORE UPDATE ON ubicaciones
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();


CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    Descripcion VARCHAR(100) NOT NULL
	
    CONSTRAINT fk_ubicaciones_perfil
        FOREIGN KEY (perfil_id)
        REFERENCES perfil_profesional (id)
        ON DELETE CASCADE
);

select * from perfil_profesional;
select * from perfil_categorias;
select * from usuarios;
select * from roles;

select * from categorias;
select * from servicios;

-- Agregamos la columnas faltantes a servicios
-- 1. Agregar las columnas (usando IF NOT EXISTS por seguridad)
ALTER TABLE servicios
    ADD COLUMN IF NOT EXISTS categoria_id INTEGER,
    ADD COLUMN IF NOT EXISTS nombre VARCHAR(150),
    ADD COLUMN IF NOT EXISTS descripcion TEXT,
    ADD COLUMN IF NOT EXISTS precio_referencial NUMERIC(10, 2),
    ADD COLUMN IF NOT EXISTS activo BOOLEAN DEFAULT TRUE,
    ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT (NOW() AT TIME ZONE 'UTC');

-- 2. Asegurar valores por defecto en registros existentes antes de aplicar NOT NULL
UPDATE servicios SET activo = TRUE WHERE activo IS NULL;
UPDATE servicios SET created_at = (NOW() AT TIME ZONE 'UTC') WHERE created_at IS NULL;

-- 3. Aplicar restricciones NOT NULL y DEFAULT
-- (Asegúrate de que 'categoria_id' y 'nombre' no tengan valores NULL en filas previas)
ALTER TABLE servicios
    ALTER COLUMN categoria_id SET NOT NULL,
    ALTER COLUMN nombre SET NOT NULL,
    ALTER COLUMN activo SET NOT NULL,
    ALTER COLUMN activo SET DEFAULT TRUE,
    ALTER COLUMN created_at SET NOT NULL,
    ALTER COLUMN created_at SET DEFAULT (NOW() AT TIME ZONE 'UTC');

-- 4. Agregar la llave primaria (solo si tu tabla aún no tiene una)
-- ALTER TABLE servicios ADD PRIMARY KEY (id);

-- 5. Agregar la llave foránea hacia categorías
ALTER TABLE servicios
    ADD CONSTRAINT fk_servicios_categoria
    FOREIGN KEY (categoria_id)
    REFERENCES categorias (id)
    ON DELETE RESTRICT;

-- 6. Crear los índices correspondientes
CREATE INDEX IF NOT EXISTS idx_servicios_categoria_id ON servicios (categoria_id);
CREATE INDEX IF NOT EXISTS idx_servicios_activo ON servicios (activo);

-- Agregamos 
-- 1. Crear la columna permitiendo nulos temporalmente
ALTER TABLE perfil_profesional 
ADD COLUMN categoria_id INTEGER;

-- 2. (Opcional) Si ya tienes filas en la tabla, asígnales un ID de categoría existente (ej. 1)
UPDATE perfil_profesional 
SET categoria_id = 1 
WHERE categoria_id IS NULL;

-- 3. Marcar la columna como NOT NULL
ALTER TABLE perfil_profesional 
ALTER COLUMN categoria_id SET NOT NULL;

-- 4. Crear la llave foránea hacia la tabla categorias
ALTER TABLE perfil_profesional
ADD CONSTRAINT fk_perfil_profesional_categoria
FOREIGN KEY (categoria_id) 
REFERENCES categorias(id);


-- 1. Migrar categorías existentes de perfil_profesional a perfil_categorias (si ya tienes datos)
INSERT INTO perfil_categorias (perfil_id, categoria_id)
SELECT id, categoria_id 
FROM perfil_profesional 
WHERE categoria_id IS NOT NULL
ON CONFLICT DO NOTHING;


-- 2. Eliminar la columna redundante categoria_id
ALTER TABLE perfil_profesional DROP COLUMN IF EXISTS categoria_id;

-- 3. Asegurar restricción única en tabla intermedia
ALTER TABLE perfil_categorias
ADD CONSTRAINT uq_perfil_categoria UNIQUE (perfil_id, categoria_id);

--
ALTER TABLE usuarios
    ALTER COLUMN password_hash DROP NOT NULL;

CREATE TABLE IF NOT EXISTS identidades_oauth (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL
        REFERENCES usuarios(id) ON DELETE CASCADE,
    proveedor VARCHAR(30) NOT NULL,
    proveedor_usuario_id VARCHAR(255) NOT NULL,
    email_proveedor VARCHAR(150),
    creado_en TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_identidad_oauth_proveedor_usuario
        UNIQUE (proveedor, proveedor_usuario_id)
);

CREATE INDEX IF NOT EXISTS ix_identidades_oauth_usuario_id
    ON identidades_oauth(usuario_id);

-- crea tabla auditoria
CREATE TABLE auditoria (
    -- Nota: Cambia SERIAL/INTEGER por UUID o BIGINT según el tipo real de tu variable ID_TYPE
    id SERIAL PRIMARY KEY,
    actor_id INTEGER REFERENCES usuarios(id) ON DELETE SET NULL,
    accion VARCHAR(80) NOT NULL,
    entidad VARCHAR(80) NOT NULL,
    entidad_id VARCHAR(80),
    detalles JSONB NOT NULL DEFAULT '{}'::jsonb,
    ip VARCHAR(64),
    user_agent VARCHAR(300),
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

-- Índices definidos en el modelo (index=True)
CREATE INDEX ix_auditoria_accion ON auditoria (accion);
CREATE INDEX ix_auditoria_entidad ON auditoria (entidad);
CREATE INDEX ix_auditoria_entidad_id ON auditoria (entidad_id);
CREATE INDEX ix_auditoria_created_at ON auditoria (created_at);

-- version 3:

-- 2. Asegurar valores por defecto en registros existentes antes de aplicar NOT NULL
UPDATE servicios SET activo = TRUE WHERE activo IS NULL;
UPDATE servicios SET created_at = (NOW() AT TIME ZONE 'UTC') WHERE created_at IS NULL;

-- 3. Aplicar restricciones NOT NULL y DEFAULT
-- (Asegúrate de que 'categoria_id' y 'nombre' no tengan valores NULL en filas previas)
ALTER TABLE servicios
    ALTER COLUMN categoria_id SET NOT NULL,
    ALTER COLUMN nombre SET NOT NULL,
    ALTER COLUMN activo SET NOT NULL,
    ALTER COLUMN activo SET DEFAULT TRUE,
    ALTER COLUMN created_at SET NOT NULL,
    ALTER COLUMN created_at SET DEFAULT (NOW() AT TIME ZONE 'UTC');

-- 4. Agregar la llave primaria (solo si tu tabla aún no tiene una)
-- ALTER TABLE servicios ADD PRIMARY KEY (id);

-- 6. Crear los índices correspondientes
CREATE INDEX IF NOT EXISTS idx_servicios_categoria_id ON servicios (categoria_id);
CREATE INDEX IF NOT EXISTS idx_servicios_activo ON servicios (activo);

-- Agregamos 
-- 1. Crear la columna permitiendo nulos temporalmente
ALTER TABLE perfil_profesional 
ADD COLUMN categoria_id INTEGER;

-- 2. (Opcional) Si ya tienes filas en la tabla, asígnales un ID de categoría existente (ej. 1)
UPDATE perfil_profesional 
SET categoria_id = 1 
WHERE categoria_id IS NULL;

-- 3. Marcar la columna como NOT NULL
ALTER TABLE perfil_profesional 
ALTER COLUMN categoria_id SET NOT NULL;

-- 4. Crear la llave foránea hacia la tabla categorias
ALTER TABLE perfil_profesional
ADD CONSTRAINT fk_perfil_profesional_categoria
FOREIGN KEY (categoria_id) 
REFERENCES categorias(id);


-- 1. Migrar categorías existentes de perfil_profesional a perfil_categorias (si ya tienes datos)
INSERT INTO perfil_categorias (perfil_id, categoria_id)
SELECT id, categoria_id 
FROM perfil_profesional 
WHERE categoria_id IS NOT NULL
ON CONFLICT DO NOTHING;


-- 2. Eliminar la columna redundante categoria_id
ALTER TABLE perfil_profesional DROP COLUMN IF EXISTS categoria_id;


-- SCRIPT MACTCHING_GEOLOCALIZATION

-- ================================================================
-- AppMarketplace: roles múltiples + matching geográfico
-- Ejecutar UNA SOLA VEZ sobre la base existente, después de backup.
-- Compatible con PostgreSQL.
-- ================================================================

CREATE EXTENSION IF NOT EXISTS vector;

-- 1. Catálogo de roles. Se conserva usuarios.rol como rol principal
-- para compatibilidad; usuario_roles almacena todos los roles asignados.
CREATE TABLE IF NOT EXISTS roles (
    id BIGSERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL
);

ALTER TABLE roles ADD COLUMN IF NOT EXISTS codigo VARCHAR(20);
ALTER TABLE roles ADD COLUMN IF NOT EXISTS nombre VARCHAR(80);

-- Si existía una tabla roles antigua/incompleta, conservar sus filas.
UPDATE roles
SET codigo = 'ROL_' || id::text
WHERE codigo IS NULL OR btrim(codigo) = '';

UPDATE roles
SET nombre = COALESCE(NULLIF(btrim(nombre), ''), codigo)
WHERE nombre IS NULL OR btrim(nombre) = '';

ALTER TABLE roles ALTER COLUMN codigo SET NOT NULL;
ALTER TABLE roles ALTER COLUMN nombre SET NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_roles_codigo ON roles(codigo);

INSERT INTO roles (codigo, nombre) VALUES
    ('ADMIN', 'Administrador'),
    ('CLIENTE', 'Cliente'),
    ('PRESTADOR', 'Prestador de servicios')
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- Normalizar el valor heredado y conservarlo como rol principal.
UPDATE usuarios SET rol = upper(rol) WHERE rol IS NOT NULL;

-- Incluir también cualquier rol principal adicional que ya exista.
INSERT INTO roles (codigo, nombre)
SELECT DISTINCT upper(u.rol), initcap(lower(u.rol))
FROM usuarios u
WHERE u.rol IS NOT NULL AND btrim(u.rol) <> ''
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS usuario_roles (
    usuario_id BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    rol_id BIGINT NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (usuario_id, rol_id)
);

CREATE INDEX IF NOT EXISTS ix_usuario_roles_rol_id ON usuario_roles(rol_id);

-- Migración de rol único actual a relación de roles.
INSERT INTO usuario_roles (usuario_id, rol_id)
SELECT u.id, r.id
FROM usuarios u
JOIN roles r ON r.codigo = upper(u.rol)
ON CONFLICT (usuario_id, rol_id) DO NOTHING;

-- 2. Google puede crear usuarios sin contraseña local.
ALTER TABLE usuarios ALTER COLUMN password_hash DROP NOT NULL;

-- 3. Coordenadas de la demanda y referencias de dirección.
ALTER TABLE demandas ADD COLUMN IF NOT EXISTS latitud NUMERIC(10,7);
ALTER TABLE demandas ADD COLUMN IF NOT EXISTS longitud NUMERIC(10,7);
ALTER TABLE demandas ADD COLUMN IF NOT EXISTS direccion VARCHAR(250);
ALTER TABLE demandas ADD COLUMN IF NOT EXISTS referencia VARCHAR(250);

-- 4. Desglose del score de matching.
ALTER TABLE matches ADD COLUMN IF NOT EXISTS reputacion NUMERIC(8,6);
ALTER TABLE matches ADD COLUMN IF NOT EXISTS proximidad NUMERIC(8,6);
ALTER TABLE matches ADD COLUMN IF NOT EXISTS distancia_km NUMERIC(10,3);

-- 5. Tabla de ubicaciones por prestador, si aún no existe.
drop table ubicaciones;
--
CREATE TABLE IF NOT EXISTS ubicaciones (
    id BIGSERIAL PRIMARY KEY,
    perfil_id BIGINT NOT NULL UNIQUE REFERENCES perfil_profesional(id) ON DELETE CASCADE,
    departamento VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    direccion VARCHAR(250),
    referencia VARCHAR(250),
    latitud NUMERIC(10,7),
    longitud NUMERIC(10,7),
    radio_atencion_km NUMERIC(6,2) NOT NULL DEFAULT 10,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITHOUT TIME ZONE
);

CREATE INDEX IF NOT EXISTS ix_ubicaciones_perfil_id ON ubicaciones(perfil_id);
CREATE INDEX IF NOT EXISTS ix_ubicaciones_coordenadas
    ON ubicaciones(latitud, longitud) WHERE activo = TRUE;
CREATE INDEX IF NOT EXISTS ix_demandas_cliente_id ON demandas(cliente_id);
CREATE INDEX IF NOT EXISTS ix_matches_demanda_score ON matches(demanda_id, score DESC);

-- Impide duplicar al mismo prestador dentro de una misma demanda.
-- Si existen duplicados históricos, revisar antes de crear este índice.
CREATE UNIQUE INDEX IF NOT EXISTS uq_matches_demanda_perfil
    ON matches(demanda_id, perfil_id);


-- Ejecutar una sola vez sobre la base de datos existente de AppMarketplace.
-- Las cuentas locales conservan su hash; las cuentas exclusivamente sociales
-- pueden tener password_hash = NULL.

ALTER TABLE usuarios
    ALTER COLUMN password_hash DROP NOT NULL;

CREATE TABLE IF NOT EXISTS identidades_oauth (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL
        REFERENCES usuarios(id) ON DELETE CASCADE,
    proveedor VARCHAR(30) NOT NULL,
    proveedor_usuario_id VARCHAR(255) NOT NULL,
    email_proveedor VARCHAR(150),
    creado_en TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_identidad_oauth_proveedor_usuario
        UNIQUE (proveedor, proveedor_usuario_id)
);

CREATE INDEX IF NOT EXISTS ix_identidades_oauth_usuario_id
    ON identidades_oauth(usuario_id);

-- Migración incremental: soporte de dirección y geolocalización en demandas.
-- Ejecutar una sola vez sobre la base PostgreSQL del proyecto.


ALTER TABLE demandas
    ADD COLUMN IF NOT EXISTS direccion VARCHAR(250),
    ADD COLUMN IF NOT EXISTS referencia VARCHAR(250),
    ADD COLUMN IF NOT EXISTS latitud NUMERIC(10, 7),
    ADD COLUMN IF NOT EXISTS longitud NUMERIC(10, 7);

-- Evita guardar solo una coordenada. Las dos pueden quedar NULL.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'ck_demandas_coordenadas_pareadas'
    ) THEN
        ALTER TABLE demandas
            ADD CONSTRAINT ck_demandas_coordenadas_pareadas
            CHECK ((latitud IS NULL AND longitud IS NULL)
                OR (latitud IS NOT NULL AND longitud IS NOT NULL));
    END IF;
END $$;


-- icono a categoria

ALTER TABLE categorias
 ADD COLUMN IF NOT EXISTS icono VARCHAR(250);


--
-- Ejecutar una sola vez en PostgreSQL.
-- Guarda el servicio específico elegido dentro de la solicitud.
ALTER TABLE demandas
    ADD COLUMN IF NOT EXISTS servicio_id BIGINT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'fk_demandas_servicio_id'
    ) THEN
        ALTER TABLE demandas
            ADD CONSTRAINT fk_demandas_servicio_id
            FOREIGN KEY (servicio_id) REFERENCES servicios(id)
            ON DELETE SET NULL;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS ix_demandas_servicio_id
    ON demandas(servicio_id);


--
-- El modelo Servicio ya contempla precio_referencial; el script inicial no lo crea.
ALTER TABLE servicios
    ADD COLUMN IF NOT EXISTS precio_referencial NUMERIC(10,2);

-- Asegurar columnas de descripción/icono en categorías para que el modelo coincida.
ALTER TABLE categorias
    ADD COLUMN IF NOT EXISTS descripcion TEXT;
ALTER TABLE categorias
    ADD COLUMN IF NOT EXISTS icono VARCHAR(100);

-- Datos de respaldo documental y evaluación de certificaciones.
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS descripcion TEXT;
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS documento_path VARCHAR(500);
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS documento_nombre VARCHAR(255);
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS documento_mime VARCHAR(120);
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS observaciones_admin TEXT;
ALTER TABLE certificaciones
    ADD COLUMN IF NOT EXISTS evaluado_at TIMESTAMP;

-- La solicitud inicial la registra el prestador; el evaluador solo existe al evaluar.
ALTER TABLE certificaciones
    ALTER COLUMN evaluador_id DROP NOT NULL;

CREATE INDEX IF NOT EXISTS ix_servicios_categoria_activo
    ON servicios (categoria_id, activo);
CREATE INDEX IF NOT EXISTS ix_certificaciones_estado_created
    ON certificaciones (estado, created_at DESC);
CREATE INDEX IF NOT EXISTS ix_certificaciones_perfil
    ON certificaciones (perfil_id);

--
ALTER TABLE servicios
    ADD COLUMN IF NOT EXISTS requiere_certificacion BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE servicios
SET requiere_certificacion = FALSE
WHERE requiere_certificacion IS NULL;

ALTER TABLE demandas
    ADD COLUMN IF NOT EXISTS servicio_id BIGINT,
    ADD COLUMN IF NOT EXISTS direccion VARCHAR(250),
    ADD COLUMN IF NOT EXISTS referencia VARCHAR(250),
    ADD COLUMN IF NOT EXISTS latitud NUMERIC(10,7),
    ADD COLUMN IF NOT EXISTS longitud NUMERIC(10,7);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'demandas'::regclass
          AND confrelid = 'servicios'::regclass
          AND contype = 'f'
          AND pg_get_constraintdef(oid) ILIKE '%(servicio_id)%'
    ) THEN
        ALTER TABLE demandas
            ADD CONSTRAINT fk_demandas_servicio_id_servicios
            FOREIGN KEY (servicio_id) REFERENCES servicios(id);
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS ix_servicios_requiere_certificacion
    ON servicios (requiere_certificacion);

CREATE INDEX IF NOT EXISTS ix_demandas_servicio_id
    ON demandas (servicio_id);


--
-- correctamente la ubicación de cada demanda.

ALTER TABLE servicios
    ADD COLUMN IF NOT EXISTS requiere_certificacion BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE demandas
    ADD COLUMN IF NOT EXISTS servicio_id BIGINT NULL REFERENCES servicios(id),
    ADD COLUMN IF NOT EXISTS direccion VARCHAR(250),
    ADD COLUMN IF NOT EXISTS referencia VARCHAR(250),
    ADD COLUMN IF NOT EXISTS latitud NUMERIC(10,7),
    ADD COLUMN IF NOT EXISTS longitud NUMERIC(10,7);

CREATE INDEX IF NOT EXISTS ix_demandas_cliente_created
    ON demandas(cliente_id, created_at DESC);
CREATE INDEX IF NOT EXISTS ix_demandas_servicio
    ON demandas(servicio_id);
CREATE INDEX IF NOT EXISTS ix_matches_demanda_score
    ON matches(demanda_id, score DESC);

--
--
-- Marketplace: ubicación administrativa, búsqueda manual y soporte del mapa.
-- Ejecutar una sola vez sobre la base PostgreSQL existente.

ALTER TABLE demandas
    ADD COLUMN IF NOT EXISTS departamento VARCHAR(100),
    ADD COLUMN IF NOT EXISTS provincia VARCHAR(100);

-- Normalizar registros antiguos para que la comparación textual tenga datos base.
UPDATE demandas
SET departamento = COALESCE(NULLIF(BTRIM(departamento), ''), 'Ayacucho'),
    provincia = COALESCE(NULLIF(BTRIM(provincia), ''), NULLIF(BTRIM(ciudad), ''), 'Huamanga')
WHERE departamento IS NULL OR BTRIM(departamento) = ''
   OR provincia IS NULL OR BTRIM(provincia) = '';

CREATE INDEX IF NOT EXISTS ix_ubicaciones_activa_geo
    ON ubicaciones (activo, latitud, longitud);

CREATE INDEX IF NOT EXISTS ix_demandas_cliente_created
    ON demandas (cliente_id, created_at DESC);

CREATE INDEX IF NOT EXISTS ix_matches_demanda_score
    ON matches (demanda_id, score DESC);

-- Crear una ubicación administrativa básica para perfiles antiguos que no tengan
-- registro en ubicaciones. No se inventan coordenadas; se completan en Mi ubicación.
INSERT INTO ubicaciones (
    perfil_id, departamento, provincia, distrito,
    radio_atencion_km, activo, created_at, updated_at
)
SELECT
    p.id,
    'Ayacucho',
    COALESCE(NULLIF(BTRIM(p.ciudad), ''), 'Huamanga'),
    COALESCE(NULLIF(BTRIM(p.distrito), ''), 'No especificado'),
    10,
    TRUE,
    NOW(),
    NOW()
FROM perfil_profesional p
WHERE NOT EXISTS (
    SELECT 1 FROM ubicaciones u WHERE u.perfil_id = p.id
);

----------

-- Marketplace: iconos de catálogo, flujo de propuestas y monitoreo operativo
-- Ejecutar una sola vez sobre PostgreSQL. Respalda la BD antes de aplicar.

ALTER TABLE servicios
    ADD COLUMN IF NOT EXISTS icono VARCHAR(100);

UPDATE servicios
SET icono = 'bi bi-grid'
WHERE icono IS NULL OR BTRIM(icono) = '';

CREATE TABLE IF NOT EXISTS eventos_demanda (
    id BIGSERIAL PRIMARY KEY,
    demanda_id BIGINT NOT NULL REFERENCES demandas(id) ON DELETE CASCADE,
    matching_id BIGINT NULL REFERENCES matches(id) ON DELETE SET NULL,
    remitente_id BIGINT NOT NULL REFERENCES usuarios(id),
    destinatario_id BIGINT NOT NULL REFERENCES usuarios(id),
    tipo VARCHAR(30) NOT NULL DEFAULT 'MENSAJE',
    mensaje TEXT NOT NULL,
    leido BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS ix_eventos_demanda_demanda_id
    ON eventos_demanda(demanda_id);
CREATE INDEX IF NOT EXISTS ix_eventos_demanda_matching_id
    ON eventos_demanda(matching_id);
CREATE INDEX IF NOT EXISTS ix_eventos_demanda_destinatario_leido
    ON eventos_demanda(destinatario_id, leido);
CREATE INDEX IF NOT EXISTS ix_eventos_demanda_created_at
    ON eventos_demanda(created_at DESC);

-- Estados usados en matches: PENDIENTE, NOTIFICADO, PROPUESTO, ACEPTADO.
-- Estados usados en demandas: PUBLICADA, EN_MATCHING, EN_PROCESO,
-- COMPLETADA, CANCELADA. No se fuerza CHECK para conservar compatibilidad
-- con estados históricos del sistema.

------

-- AppMarketplace: conversación con adjuntos y lectura de mensajes
ALTER TABLE eventos_demanda
    ALTER COLUMN mensaje SET DEFAULT '';

ALTER TABLE eventos_demanda
    ADD COLUMN IF NOT EXISTS archivo_path VARCHAR(500),
    ADD COLUMN IF NOT EXISTS archivo_nombre VARCHAR(255),
    ADD COLUMN IF NOT EXISTS archivo_mime VARCHAR(120),
    ADD COLUMN IF NOT EXISTS archivo_size INTEGER;

-- Especialidades específicas del prestador
CREATE TABLE IF NOT EXISTS perfil_servicios (
    id BIGSERIAL PRIMARY KEY,
    perfil_id BIGINT NOT NULL REFERENCES perfil_profesional(id) ON DELETE CASCADE,
    servicio_id BIGINT NOT NULL REFERENCES servicios(id),
    CONSTRAINT uq_perfil_servicio UNIQUE (perfil_id, servicio_id)
);

CREATE INDEX IF NOT EXISTS ix_perfil_servicios_perfil ON perfil_servicios(perfil_id);
CREATE INDEX IF NOT EXISTS ix_perfil_servicios_servicio ON perfil_servicios(servicio_id);

--


/* SIMILITUD REAL:
Similitud coseno	Interpretación
	0.80 – 1.00			Muy alta
	0.65 – 0.79			Alta
	0.45 – 0.64			Moderada
	0.25 – 0.44			Baja
	Menor de 0.25		Muy baja
*/
SELECT
    1 - (d.embedding <=> p.embedding) AS similitud_coseno,
    d.id AS demanda_id,
    p.id AS perfil_id
FROM demandas d
CROSS JOIN perfil_profesional p
WHERE d.id = 4 --ID_DEMANDA;
  AND p.id = 6; --ID_PERFIL;


--
-- Catálogo sugerido para Perú: Lima y provincias (Ayacucho, Cajamarca, etc.).
-- Revisar nombres y activar solo los servicios que realmente se ofrecen en cada localidad.
BEGIN;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Gasfitería y saneamiento', 'gasfiteria-y-saneamiento', 'Servicios de gasfitería y saneamiento para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-droplet') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Electricidad', 'electricidad', 'Servicios de electricidad para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-lightning-charge') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Construcción y albañilería', 'construccion-y-albanileria', 'Servicios de construcción y albañilería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-bricks') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Pintura y acabados', 'pintura-y-acabados', 'Servicios de pintura y acabados para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-brush') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Carpintería y melamina', 'carpinteria-y-melamina', 'Servicios de carpintería y melamina para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-hammer') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Cerrajería y vidriería', 'cerrajeria-y-vidrieria', 'Servicios de cerrajería y vidriería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-key') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Limpieza y mantenimiento', 'limpieza-y-mantenimiento', 'Servicios de limpieza y mantenimiento para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-stars') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Jardinería y áreas verdes', 'jardineria-y-areas-verdes', 'Servicios de jardinería y áreas verdes para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-flower1') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Refrigeración y climatización', 'refrigeracion-y-climatizacion', 'Servicios de refrigeración y climatización para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-snow') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Electrodomésticos', 'electrodomesticos', 'Servicios de electrodomésticos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-plug') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Informática y tecnología', 'informatica-y-tecnologia', 'Servicios de informática y tecnología para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-laptop') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Transporte y mudanzas', 'transporte-y-mudanzas', 'Servicios de transporte y mudanzas para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-truck') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Mecánica automotriz', 'mecanica-automotriz', 'Servicios de mecánica automotriz para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-car-front') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Maquinaria pesada y equipos', 'maquinaria-pesada-y-equipos', 'Servicios de maquinaria pesada y equipos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-truck-front') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Agricultura y ganadería', 'agricultura-y-ganaderia', 'Servicios de agricultura y ganadería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-tree') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Servicios rurales y agroindustria', 'servicios-rurales-y-agroindustria', 'Servicios de servicios rurales y agroindustria para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-house-gear') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Seguridad electrónica', 'seguridad-electronica', 'Servicios de seguridad electrónica para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-camera-video') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Belleza y cuidado personal', 'belleza-y-cuidado-personal', 'Servicios de belleza y cuidado personal para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-scissors') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Eventos y alimentación', 'eventos-y-alimentacion', 'Servicios de eventos y alimentación para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-cake2') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Educación y apoyo', 'educacion-y-apoyo', 'Servicios de educación y apoyo para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-book') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Cuidado y asistencia', 'cuidado-y-asistencia', 'Servicios de cuidado y asistencia para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-heart-pulse') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Energía solar y telecomunicaciones', 'energia-solar-y-telecomunicaciones', 'Servicios de energía solar y telecomunicaciones para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-sun') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Topografía y servicios técnicos', 'topografia-y-servicios-tecnicos', 'Servicios de topografía y servicios técnicos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-rulers') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Pozo, agua y bombeo', 'pozo-agua-y-bombeo', 'Servicios de pozo, agua y bombeo para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-water') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de fugas de agua', 'Reparación de fugas de agua. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de fugas de agua'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de griferías y sanitarios', 'Instalación de griferías y sanitarios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de griferías y sanitarios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Destape de desagües', 'Destape de desagües. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Destape de desagües'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de termas', 'Instalación de termas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de termas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de tanques y bombas de agua', 'Instalación de tanques y bombas de agua. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de tanques y bombas de agua'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de cisternas y tanques', 'Mantenimiento de cisternas y tanques. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de cisternas y tanques'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de tuberías de agua y desagüe', 'Instalación de tuberías de agua y desagüe. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de tuberías de agua y desagüe'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de pozos sépticos y biodigestores', 'Mantenimiento de pozos sépticos y biodigestores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de pozos sépticos y biodigestores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalaciones eléctricas domiciliarias', 'Instalaciones eléctricas domiciliarias. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalaciones eléctricas domiciliarias'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cortocircuitos', 'Reparación de cortocircuitos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cortocircuitos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de luminarias y tomacorrientes', 'Instalación de luminarias y tomacorrientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de luminarias y tomacorrientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de tableros eléctricos', 'Mantenimiento de tableros eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de tableros eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de puesta a tierra', 'Instalación de puesta a tierra. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de puesta a tierra'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras y sensores eléctricos', 'Instalación de cámaras y sensores eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras y sensores eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cableado de viviendas y locales', 'Cableado de viviendas y locales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cableado de viviendas y locales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento eléctrico comercial', 'Mantenimiento eléctrico comercial. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento eléctrico comercial'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de muros y paredes', 'Construcción de muros y paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de muros y paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tarrajeo y enlucido', 'Tarrajeo y enlucido. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tarrajeo y enlucido'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Enchapado de pisos y paredes', 'Enchapado de pisos y paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Enchapado de pisos y paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de veredas y sardineles', 'Construcción de veredas y sardineles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de veredas y sardineles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Vaciado de concreto y losas', 'Vaciado de concreto y losas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Vaciado de concreto y losas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de cercos y muros perimétricos', 'Construcción de cercos y muros perimétricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de cercos y muros perimétricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de techos y filtraciones', 'Reparación de techos y filtraciones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de techos y filtraciones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Ampliación y remodelación de ambientes', 'Ampliación y remodelación de ambientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Ampliación y remodelación de ambientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintado interior de viviendas', 'Pintado interior de viviendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintado interior de viviendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintado exterior y fachadas', 'Pintado exterior y fachadas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintado exterior y fachadas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Empastado y lijado de paredes', 'Empastado y lijado de paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Empastado y lijado de paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintura de puertas y ventanas', 'Pintura de puertas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintura de puertas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintura de estructuras metálicas', 'Pintura de estructuras metálicas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintura de estructuras metálicas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Barnizado y lacado', 'Barnizado y lacado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Barnizado y lacado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Impermeabilización de techos', 'Impermeabilización de techos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Impermeabilización de techos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acabados decorativos y texturizados', 'Acabados decorativos y texturizados. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acabados decorativos y texturizados'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de muebles a medida', 'Fabricación de muebles a medida. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de muebles a medida'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de muebles de melamina', 'Instalación de muebles de melamina. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de muebles de melamina'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de puertas y ventanas', 'Reparación de puertas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de puertas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de closets y roperos', 'Fabricación de closets y roperos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de closets y roperos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de muebles de cocina', 'Instalación de muebles de cocina. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de muebles de cocina'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Carpintería de madera', 'Carpintería de madera. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Carpintería de madera'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de pisos laminados', 'Instalación de pisos laminados. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de pisos laminados'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Restauración de muebles', 'Restauración de muebles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Restauración de muebles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Apertura de puertas y cambio de cerraduras', 'Apertura de puertas y cambio de cerraduras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Apertura de puertas y cambio de cerraduras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de chapas y cerrojos', 'Instalación de chapas y cerrojos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de chapas y cerrojos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de rejas y portones', 'Reparación de rejas y portones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de rejas y portones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de estructuras metálicas livianas', 'Fabricación de estructuras metálicas livianas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de estructuras metálicas livianas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de mamparas y ventanas', 'Instalación de mamparas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de mamparas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Corte e instalación de vidrios', 'Corte e instalación de vidrios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Corte e instalación de vidrios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de espejos y cristales', 'Instalación de espejos y cristales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de espejos y cristales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de puertas enrollables', 'Mantenimiento de puertas enrollables. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de puertas enrollables'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza profunda de viviendas', 'Limpieza profunda de viviendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza profunda de viviendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de oficinas y locales', 'Limpieza de oficinas y locales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de oficinas y locales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza post construcción', 'Limpieza post construcción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza post construcción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Lavado de muebles y colchones', 'Lavado de muebles y colchones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Lavado de muebles y colchones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de cisternas y reservorios', 'Limpieza de cisternas y reservorios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de cisternas y reservorios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Desinfección de ambientes', 'Desinfección de ambientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Desinfección de ambientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de áreas comunes', 'Mantenimiento de áreas comunes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de áreas comunes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de fachadas y ventanas', 'Limpieza de fachadas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de fachadas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diseño y mantenimiento de jardines', 'Diseño y mantenimiento de jardines. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diseño y mantenimiento de jardines'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Poda de árboles y arbustos', 'Poda de árboles y arbustos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Poda de árboles y arbustos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de grass natural', 'Instalación de grass natural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de grass natural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de riego por goteo', 'Instalación de riego por goteo. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de riego por goteo'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de parques y áreas verdes', 'Mantenimiento de parques y áreas verdes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de parques y áreas verdes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fumigación de jardines', 'Fumigación de jardines. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fumigación de jardines'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Producción y mantenimiento de viveros', 'Producción y mantenimiento de viveros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Producción y mantenimiento de viveros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tala y retiro controlado de árboles', 'Tala y retiro controlado de árboles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tala y retiro controlado de árboles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de refrigeradoras', 'Mantenimiento de refrigeradoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de refrigeradoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de congeladoras', 'Reparación de congeladoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de congeladoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de aire acondicionado', 'Instalación de aire acondicionado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de aire acondicionado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de aire acondicionado', 'Mantenimiento de aire acondicionado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de aire acondicionado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cámaras frigoríficas', 'Reparación de cámaras frigoríficas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cámaras frigoríficas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de vitrinas exhibidoras', 'Mantenimiento de vitrinas exhibidoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de vitrinas exhibidoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Carga y detección de fugas de refrigerante', 'Carga y detección de fugas de refrigerante. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Carga y detección de fugas de refrigerante'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de ventilación y extractores', 'Instalación de ventilación y extractores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de ventilación y extractores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de lavadoras', 'Reparación de lavadoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de lavadoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cocinas y hornos', 'Reparación de cocinas y hornos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cocinas y hornos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de microondas', 'Reparación de microondas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de microondas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de televisores', 'Reparación de televisores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de televisores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de licuadoras y pequeños equipos', 'Mantenimiento de licuadoras y pequeños equipos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de licuadoras y pequeños equipos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de termas eléctricas', 'Reparación de termas eléctricas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de termas eléctricas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de campanas extractoras', 'Instalación de campanas extractoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de campanas extractoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diagnóstico de electrodomésticos', 'Diagnóstico de electrodomésticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diagnóstico de electrodomésticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de computadoras y laptops', 'Mantenimiento de computadoras y laptops. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de computadoras y laptops'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de programas y sistemas', 'Instalación de programas y sistemas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de programas y sistemas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de impresoras', 'Reparación de impresoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de impresoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de redes e internet', 'Configuración de redes e internet. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de redes e internet'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras de videovigilancia', 'Instalación de cámaras de videovigilancia. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras de videovigilancia'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Soporte técnico a domicilio', 'Soporte técnico a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Soporte técnico a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Recuperación y respaldo de información', 'Recuperación y respaldo de información. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Recuperación y respaldo de información'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de alarmas y control de acceso', 'Instalación de alarmas y control de acceso. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de alarmas y control de acceso'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mudanza local y provincial', 'Mudanza local y provincial. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mudanza local y provincial'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Transporte de carga liviana', 'Transporte de carga liviana. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Transporte de carga liviana'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Flete de materiales de construcción', 'Flete de materiales de construcción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Flete de materiales de construcción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Traslado de muebles y electrodomésticos', 'Traslado de muebles y electrodomésticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Traslado de muebles y electrodomésticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Transporte de pasajeros privado', 'Transporte de pasajeros privado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Transporte de pasajeros privado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparto y delivery local', 'Reparto y delivery local. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparto y delivery local'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de camioneta con conductor', 'Alquiler de camioneta con conductor. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de camioneta con conductor'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Traslado interprovincial de encomiendas', 'Traslado interprovincial de encomiendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Traslado interprovincial de encomiendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento preventivo de vehículos', 'Mantenimiento preventivo de vehículos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento preventivo de vehículos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diagnóstico electrónico automotriz', 'Diagnóstico electrónico automotriz. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diagnóstico electrónico automotriz'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de frenos y suspensión', 'Reparación de frenos y suspensión. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de frenos y suspensión'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cambio de aceite y filtros', 'Cambio de aceite y filtros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cambio de aceite y filtros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de sistema eléctrico automotriz', 'Reparación de sistema eléctrico automotriz. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de sistema eléctrico automotriz'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de llantas y neumáticos', 'Servicio de llantas y neumáticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de llantas y neumáticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Auxilio mecánico y batería', 'Auxilio mecánico y batería. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Auxilio mecánico y batería'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de motocicletas y mototaxis', 'Mantenimiento de motocicletas y mototaxis. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de motocicletas y mototaxis'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de excavadora con operador', 'Alquiler de excavadora con operador. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de excavadora con operador'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de retroexcavadora', 'Alquiler de retroexcavadora. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de retroexcavadora'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de cargador frontal', 'Alquiler de cargador frontal. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de cargador frontal'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de volquete', 'Alquiler de volquete. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de volquete'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de maquinaria pesada', 'Mantenimiento de maquinaria pesada. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de maquinaria pesada'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de sistemas hidráulicos', 'Reparación de sistemas hidráulicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de sistemas hidráulicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de tractor agrícola', 'Servicio de tractor agrícola. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de tractor agrícola'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Operación de maquinaria para movimiento de tierras', 'Operación de maquinaria para movimiento de tierras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Operación de maquinaria para movimiento de tierras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Preparación y arado de terrenos', 'Preparación y arado de terrenos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Preparación y arado de terrenos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de tractor agrícola', 'Alquiler de tractor agrícola. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de tractor agrícola'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de riego tecnificado', 'Instalación de riego tecnificado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de riego tecnificado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de canales de riego', 'Mantenimiento de canales de riego. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de canales de riego'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Poda e injerto de frutales', 'Poda e injerto de frutales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Poda e injerto de frutales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Control de plagas agrícolas', 'Control de plagas agrícolas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Control de plagas agrícolas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicios de cosecha y postcosecha', 'Servicios de cosecha y postcosecha. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicios de cosecha y postcosecha'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Asistencia técnica pecuaria', 'Asistencia técnica pecuaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Asistencia técnica pecuaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de cobertizos y corrales', 'Construcción de cobertizos y corrales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de cobertizos y corrales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cercos para parcelas', 'Instalación de cercos para parcelas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cercos para parcelas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de molinos y equipos agrícolas', 'Mantenimiento de molinos y equipos agrícolas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de molinos y equipos agrícolas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de reservorios y geomembranas', 'Instalación de reservorios y geomembranas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de reservorios y geomembranas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Procesamiento artesanal de alimentos', 'Procesamiento artesanal de alimentos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Procesamiento artesanal de alimentos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de establos y galpones', 'Mantenimiento de establos y galpones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de establos y galpones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de bebederos y comederos', 'Instalación de bebederos y comederos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de bebederos y comederos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y descolmatación de canales', 'Limpieza y descolmatación de canales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y descolmatación de canales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras CCTV', 'Instalación de cámaras CCTV. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras CCTV'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de grabadores DVR y NVR', 'Configuración de grabadores DVR y NVR. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de grabadores DVR y NVR'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de alarmas contra intrusión', 'Instalación de alarmas contra intrusión. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de alarmas contra intrusión'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de videoporteros', 'Instalación de videoporteros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de videoporteros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Control de acceso y cerraduras digitales', 'Control de acceso y cerraduras digitales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Control de acceso y cerraduras digitales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de cercos eléctricos', 'Mantenimiento de cercos eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de cercos eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de sensores de movimiento', 'Instalación de sensores de movimiento. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de sensores de movimiento'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Monitoreo y mantenimiento de sistemas', 'Monitoreo y mantenimiento de sistemas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Monitoreo y mantenimiento de sistemas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Corte y peinado a domicilio', 'Corte y peinado a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Corte y peinado a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Maquillaje social y eventos', 'Maquillaje social y eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Maquillaje social y eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Manicure y pedicure', 'Manicure y pedicure. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Manicure y pedicure'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tinte y tratamientos capilares', 'Tinte y tratamientos capilares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tinte y tratamientos capilares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Barbería a domicilio', 'Barbería a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Barbería a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Masajes de relajación no terapéuticos', 'Masajes de relajación no terapéuticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Masajes de relajación no terapéuticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Peinados para novias y quinceañeras', 'Peinados para novias y quinceañeras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Peinados para novias y quinceañeras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado estético básico', 'Cuidado estético básico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado estético básico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de catering', 'Servicio de catering. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de catering'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Preparación de buffet y almuerzos', 'Preparación de buffet y almuerzos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Preparación de buffet y almuerzos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mozos y atención de eventos', 'Mozos y atención de eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mozos y atención de eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Decoración de eventos', 'Decoración de eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Decoración de eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de toldos y mobiliario', 'Alquiler de toldos y mobiliario. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de toldos y mobiliario'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Sonido e iluminación para eventos', 'Sonido e iluminación para eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Sonido e iluminación para eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fotografía y video', 'Fotografía y video. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fotografía y video'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pastelería y tortas personalizadas', 'Pastelería y tortas personalizadas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pastelería y tortas personalizadas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Clases particulares de matemática', 'Clases particulares de matemática. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Clases particulares de matemática'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Refuerzo escolar primaria', 'Refuerzo escolar primaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Refuerzo escolar primaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Refuerzo escolar secundaria', 'Refuerzo escolar secundaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Refuerzo escolar secundaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Clases de inglés', 'Clases de inglés. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Clases de inglés'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alfabetización digital', 'Alfabetización digital. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alfabetización digital'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Asesoría informática básica', 'Asesoría informática básica. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Asesoría informática básica'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Talleres de arte y manualidades', 'Talleres de arte y manualidades. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Talleres de arte y manualidades'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Capacitación técnica y oficios', 'Capacitación técnica y oficios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Capacitación técnica y oficios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acompañamiento de adultos mayores', 'Acompañamiento de adultos mayores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acompañamiento de adultos mayores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado de niños por horas', 'Cuidado de niños por horas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado de niños por horas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Paseo y cuidado de mascotas', 'Paseo y cuidado de mascotas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Paseo y cuidado de mascotas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Baño y peluquería de mascotas', 'Baño y peluquería de mascotas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Baño y peluquería de mascotas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y apoyo doméstico', 'Limpieza y apoyo doméstico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y apoyo doméstico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acompañamiento a citas y trámites', 'Acompañamiento a citas y trámites. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acompañamiento a citas y trámites'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado de mascotas a domicilio', 'Cuidado de mascotas a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado de mascotas a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Apoyo en compras y encargos', 'Apoyo en compras y encargos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Apoyo en compras y encargos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de paneles solares domiciliarios', 'Instalación de paneles solares domiciliarios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de paneles solares domiciliarios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de sistemas fotovoltaicos', 'Mantenimiento de sistemas fotovoltaicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de sistemas fotovoltaicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de termas solares', 'Instalación de termas solares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de termas solares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de antenas de internet rural', 'Instalación de antenas de internet rural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de antenas de internet rural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de enlaces inalámbricos', 'Configuración de enlaces inalámbricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de enlaces inalámbricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cableado estructurado', 'Instalación de cableado estructurado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cableado estructurado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de baterías e inversores', 'Mantenimiento de baterías e inversores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de baterías e inversores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de iluminación solar', 'Instalación de iluminación solar. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de iluminación solar'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Levantamiento topográfico', 'Levantamiento topográfico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Levantamiento topográfico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Replanteo de terrenos y obras', 'Replanteo de terrenos y obras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Replanteo de terrenos y obras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Medición de lotes y parcelas', 'Medición de lotes y parcelas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Medición de lotes y parcelas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Elaboración de planos básicos', 'Elaboración de planos básicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Elaboración de planos básicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Inspección técnica de edificaciones', 'Inspección técnica de edificaciones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Inspección técnica de edificaciones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Metrados y presupuestos de obra', 'Metrados y presupuestos de obra. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Metrados y presupuestos de obra'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Supervisión de trabajos de mantenimiento', 'Supervisión de trabajos de mantenimiento. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Supervisión de trabajos de mantenimiento'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Dibujo técnico y CAD', 'Dibujo técnico y CAD. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Dibujo técnico y CAD'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Perforación de pozos tubulares', 'Perforación de pozos tubulares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Perforación de pozos tubulares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de pozos y bombas', 'Mantenimiento de pozos y bombas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de pozos y bombas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de electrobombas', 'Instalación de electrobombas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de electrobombas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y desinfección de pozos', 'Limpieza y desinfección de pozos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y desinfección de pozos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de sistemas de cloración', 'Instalación de sistemas de cloración. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de sistemas de cloración'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de líneas de conducción', 'Instalación de líneas de conducción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de líneas de conducción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de sistemas de agua rural', 'Mantenimiento de sistemas de agua rural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de sistemas de agua rural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de bombas sumergibles', 'Reparación de bombas sumergibles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de bombas sumergibles'));
COMMIT;


--
-- Mejoras del flujo de contratación y calificación.
-- Ejecutar una sola vez en la base PostgreSQL existente.

-- Una solicitud solo puede generar una contratación confirmada.
CREATE INDEX IF NOT EXISTS ix_contratos_demanda_id
    ON contratos (demanda_id);

-- Una contratación solo puede recibir una calificación.
CREATE UNIQUE INDEX IF NOT EXISTS uq_calificaciones_contrato_id
    ON calificaciones (contrato_id);

CREATE INDEX IF NOT EXISTS ix_eventos_destinatario_no_leido
    ON eventos_demanda (destinatario_id, leido, created_at DESC);

CREATE INDEX IF NOT EXISTS ix_calificaciones_prestador
    ON calificaciones (prestador_id, created_at DESC);

--el 18/12/2026
-- Ejecutar una sola vez en PostgreSQL después de realizar backup.
ALTER TABLE contratos
    ADD COLUMN IF NOT EXISTS pagado BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE perfil_profesional
    ADD COLUMN IF NOT EXISTS foto_url VARCHAR(255),
    ADD COLUMN IF NOT EXISTS premium_hasta TIMESTAMP WITHOUT TIME ZONE,
    ADD COLUMN IF NOT EXISTS plan_premium VARCHAR(20);

CREATE INDEX IF NOT EXISTS ix_perfil_profesional_premium_hasta
    ON perfil_profesional (premium_hasta);

CREATE TABLE IF NOT EXISTS pagos (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuarios(id),
    contrato_id BIGINT NULL REFERENCES contratos(id),
    tipo VARCHAR(30) NOT NULL,
    plan VARCHAR(20),
    monto NUMERIC(12,2) NOT NULL,
    moneda VARCHAR(3) NOT NULL DEFAULT 'PEN',
    estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    external_reference VARCHAR(80) NOT NULL UNIQUE,
    preference_id VARCHAR(100),
    payment_id VARCHAR(100) UNIQUE,
    checkout_url TEXT,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_pagos_usuario_id ON pagos(usuario_id);
CREATE INDEX IF NOT EXISTS ix_pagos_contrato_id ON pagos(contrato_id);
CREATE INDEX IF NOT EXISTS ix_pagos_tipo ON pagos(tipo);
CREATE INDEX IF NOT EXISTS ix_pagos_estado ON pagos(estado);

--
-- Normalización de estado intermedio heredado.
-- EN_MATCHING era un estado técnico de la búsqueda; en el flujo de negocio
-- corresponde a PUBLICADA. Los estados EN_PROCESO históricos se conservan
-- porque no es posible inferir si el trabajo ya había comenzado.
UPDATE demandas
SET estado = 'PUBLICADA'
WHERE estado = 'EN_MATCHING';

-- el 19/12/2026
-- Suscripciones Web Push por usuario y dispositivo.
CREATE TABLE IF NOT EXISTS push_subscriptions (
    id BIGSERIAL PRIMARY KEY,
    usuario_id BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    endpoint TEXT NOT NULL UNIQUE,
    p256dh VARCHAR(255) NOT NULL,
    auth VARCHAR(255) NOT NULL,
    user_agent VARCHAR(500),
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS ix_push_subscriptions_usuario_id
    ON push_subscriptions(usuario_id);

-- Imagen personalizable para las categorías del catálogo de Chamba.
ALTER TABLE categorias ADD COLUMN IF NOT EXISTS imagen_url VARCHAR(500);


select * from usuarios;
select * from perfil_profesional;
select * from perfil_categorias order by 1 desc;
select * from perfil_servicios;
select * from servicios;
select * from demandas;
select * from eventos_demanda;
select * from ubicaciones;
select * from categorias;
select * from certificaciones;
select * from auditoria; 
select * from contratos;
select * from pagos;
select * from demandas order by 1 desc;

select pp.descripcion,s.categoria_id,s.nombre from perfil_profesional pp 
inner join perfil_servicios ps on pp.id=ps.perfil_id
inner join servicios s on ps.servicio_id=s.id
;

-- Actualizado al: 23/12/2026

