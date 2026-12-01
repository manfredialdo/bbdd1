-- ============================================================================
-- Proyecto: bbdd1 - Laboratorio de Base de Datos I (TUPAD - UTN)
-- Sistema de Turnos
-- Archivo : sql/01 - schemaMaria.sql
-- Motor   : MySQL 8+ / MariaDB 10.6+
-- Modelo  : Relacional normalizado en 3FN (PK, FK, UNIQUE, CHECK, Índices)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bbdd1_lab
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE bbdd1_lab;

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ----------------------------------------------------------------------------
-- 1. CLIENTES
-- Dependencia funcional: id_cliente -> {codigo_cliente, nombre_completo,
--   email, telefono, activo, created_at, updated_at}
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS clientes (
    id_cliente       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_cliente   VARCHAR(20)     NOT NULL,
    nombre_completo  VARCHAR(120)    NOT NULL,
    email            VARCHAR(150)    NOT NULL,
    telefono         VARCHAR(30)     NULL,
    activo           TINYINT(1)      NOT NULL DEFAULT 1,
    created_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_clientes PRIMARY KEY (id_cliente),
    CONSTRAINT uq_clientes_codigo UNIQUE (codigo_cliente),
    CONSTRAINT uq_clientes_email UNIQUE (email),
    CONSTRAINT chk_clientes_activo CHECK (activo IN (0, 1)),
    CONSTRAINT chk_clientes_nombre_no_vacio CHECK (CHAR_LENGTH(TRIM(nombre_completo)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. SERVICIOS
-- Dependencia funcional: id_servicio -> {codigo_servicio, nombre, categoria,
--   duracion_min, precio_base, activo, created_at, updated_at}
-- Nota 3FN: precio_base vive aquí; turnos conserva precio_pactado como dato
-- histórico propio del evento/reserva.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS servicios (
    id_servicio      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_servicio  VARCHAR(20)     NOT NULL,
    nombre           VARCHAR(120)    NOT NULL,
    categoria        VARCHAR(30)     NOT NULL,
    duracion_min     SMALLINT UNSIGNED NOT NULL,
    precio_base      DECIMAL(12, 2)  NOT NULL,
    activo           TINYINT(1)      NOT NULL DEFAULT 1,
    created_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_servicios PRIMARY KEY (id_servicio),
    CONSTRAINT uq_servicios_codigo UNIQUE (codigo_servicio),
    CONSTRAINT chk_servicios_categoria CHECK (categoria IN ('masajes', 'estetica', 'terapias', 'paquetes')),
    CONSTRAINT chk_servicios_duracion CHECK (duracion_min BETWEEN 10 AND 480),
    CONSTRAINT chk_servicios_precio CHECK (precio_base >= 0.00),
    CONSTRAINT chk_servicios_activo CHECK (activo IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. TURNOS
-- Relación N:M resuelta entre clientes y servicios con atributos propios del
-- turno (fecha_programada, precio_pactado, estado).
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS turnos (
    id_turno         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_cliente       BIGINT UNSIGNED NOT NULL,
    id_servicio      BIGINT UNSIGNED NOT NULL,
    fecha_programada DATETIME        NOT NULL,
    precio_pactado   DECIMAL(12, 2)  NOT NULL,
    estado           VARCHAR(20)     NOT NULL DEFAULT 'programado',
    observaciones    VARCHAR(255)    NULL,
    created_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_turnos PRIMARY KEY (id_turno),
    CONSTRAINT fk_turnos_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_turnos_servicio FOREIGN KEY (id_servicio)
        REFERENCES servicios (id_servicio)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_turnos_precio CHECK (precio_pactado >= 0.00),
    CONSTRAINT chk_turnos_estado CHECK (estado IN ('programado', 'confirmado', 'completado', 'cancelado', 'ausente'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_turnos_cliente_fecha ON turnos (id_cliente, fecha_programada);
CREATE INDEX idx_turnos_servicio_estado ON turnos (id_servicio, estado);

-- ----------------------------------------------------------------------------
-- 4. MOVIMIENTOS_CAJA
-- Registra cobros, señas, ajustes o devoluciones asociados a un turno.
-- Usar signo o tipo_movimiento + estado permite conciliar ingresos netos y
-- detectar inconsistencias (ej. cobros en turnos cancelados o saldos impagos).
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS movimientos_caja (
    id_movimiento    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_turno         BIGINT UNSIGNED NOT NULL,
    fecha_movimiento DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_movimiento  VARCHAR(20)     NOT NULL,
    medio_pago       VARCHAR(20)     NOT NULL,
    importe          DECIMAL(12, 2)  NOT NULL,
    estado_mov       VARCHAR(20)     NOT NULL DEFAULT 'confirmado',
    referencia_ext   VARCHAR(80)     NULL,
    created_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_movimientos_caja PRIMARY KEY (id_movimiento),
    CONSTRAINT fk_movimientos_turno FOREIGN KEY (id_turno)
        REFERENCES turnos (id_turno)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_mov_tipo CHECK (tipo_movimiento IN ('cobro', 'sena', 'devolucion', 'ajuste')),
    CONSTRAINT chk_mov_medio CHECK (medio_pago IN ('efectivo', 'transferencia', 'tarjeta', 'billetera')),
    CONSTRAINT chk_mov_importe CHECK (importe > 0.00),
    CONSTRAINT chk_mov_estado CHECK (estado_mov IN ('confirmado', 'pendiente', 'anulado'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_movimientos_turno_estado ON movimientos_caja (id_turno, estado_mov);
CREATE INDEX idx_movimientos_fecha_estado ON movimientos_caja (fecha_movimiento, estado_mov);

-- ----------------------------------------------------------------------------
-- 5. INCIDENCIAS_OPERATIVAS
-- Registra desfasajes, reclamos o novedades sobre un turno para practicar
-- LEFT JOIN, estados de resolución y flujos de soporte/QA.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS incidencias_operativas (
    id_incidencia    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_turno         BIGINT UNSIGNED NOT NULL,
    severidad        VARCHAR(15)     NOT NULL DEFAULT 'media',
    estado_inc       VARCHAR(20)     NOT NULL DEFAULT 'abierta',
    descripcion      VARCHAR(255)    NOT NULL,
    fecha_reporte    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_cierre     DATETIME        NULL,

    CONSTRAINT pk_incidencias_operativas PRIMARY KEY (id_incidencia),
    CONSTRAINT fk_incidencias_turno FOREIGN KEY (id_turno)
        REFERENCES turnos (id_turno)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_inc_severidad CHECK (severidad IN ('baja', 'media', 'alta', 'critica')),
    CONSTRAINT chk_inc_estado CHECK (estado_inc IN ('abierta', 'en_revision', 'resuelta', 'descartada')),
    CONSTRAINT chk_inc_fechas CHECK (fecha_cierre IS NULL OR fecha_cierre >= fecha_reporte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_incidencias_turno_estado ON incidencias_operativas (id_turno, estado_inc);