--liquibase formatted sql

--changeset fumiga:operations-002-orders
-- Orden de servicio (RN-OPS-01..06). Guarda una copia (snapshot) de los datos de la sede y del alcance para que
-- el tecnico trabaje sin conexion y para que la orden no cambie si luego se edita el cliente (ADR-003).
CREATE SEQUENCE operations.order_code_seq START 131;

CREATE TABLE operations.service_order (
    id                   UUID PRIMARY KEY,
    code                 VARCHAR(20) NOT NULL UNIQUE,               -- OS-2026-125
    customer_id          UUID NOT NULL,                             -- id en customers (sin FK entre esquemas)
    site_id              UUID NOT NULL,
    customer_name        VARCHAR(200) NOT NULL,
    site_name            VARCHAR(150) NOT NULL,
    site_address         VARCHAR(250) NOT NULL,
    contact_name         VARCHAR(150),
    contact_phone        VARCHAR(30),
    service_type         VARCHAR(100) NOT NULL,
    scheduled_date       DATE NOT NULL,
    slot_start           TIME NOT NULL,
    slot_end             TIME NOT NULL CHECK (slot_end > slot_start),
    technician_id        UUID REFERENCES operations.technician (id),   -- NULL = sin asignar
    status               VARCHAR(20) NOT NULL CHECK (status IN ('scheduled', 'en_route', 'in_progress', 'finalized', 'cancelled')),
    cancel_reason        VARCHAR(300),
    recurrence_group_id  UUID,
    started_at           TIMESTAMPTZ,
    finalized_at         TIMESTAMPTZ,
    no_application       BOOLEAN NOT NULL DEFAULT false,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT cancelled_has_reason CHECK (status <> 'cancelled' OR cancel_reason IS NOT NULL)
);
CREATE INDEX order_tech_date_idx ON operations.service_order (technician_id, scheduled_date);
CREATE INDEX order_date_idx ON operations.service_order (scheduled_date);

-- Alcance: estaciones a inspeccionar (copia de customers.station al crear la orden).
CREATE TABLE operations.order_station (
    order_id               UUID NOT NULL REFERENCES operations.service_order (id) ON DELETE CASCADE,
    station_id             UUID NOT NULL,
    type                   VARCHAR(2) NOT NULL CHECK (type IN ('EC', 'UV', 'TP')),
    code                   VARCHAR(10) NOT NULL,
    zone                   VARCHAR(100),
    qr_code                VARCHAR(40) NOT NULL,
    not_inspected_reason   VARCHAR(300),
    PRIMARY KEY (order_id, station_id)
);

CREATE TABLE operations.order_planned_product (
    order_id    UUID NOT NULL REFERENCES operations.service_order (id) ON DELETE CASCADE,
    product_id  UUID NOT NULL REFERENCES operations.product (id),
    dose        VARCHAR(100),
    PRIMARY KEY (order_id, product_id)
);

-- Registros de campo. El id lo genera el telefono (ADR-003): reenviar el mismo id = duplicado, se ignora.
CREATE TABLE operations.inspection (
    id                  UUID PRIMARY KEY,
    order_id            UUID NOT NULL REFERENCES operations.service_order (id),
    station_id          UUID NOT NULL,
    station_type        VARCHAR(2) NOT NULL,
    data                JSONB NOT NULL,
    observation         VARCHAR(1000),
    device_recorded_at  TIMESTAMPTZ NOT NULL,
    server_received_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT one_inspection_per_station UNIQUE (order_id, station_id)
);

CREATE TABLE operations.application (
    id                  UUID PRIMARY KEY,
    order_id            UUID NOT NULL REFERENCES operations.service_order (id),
    product_lot_id      UUID NOT NULL REFERENCES operations.product_lot (id),
    quantity            NUMERIC(12, 3) NOT NULL CHECK (quantity > 0),
    area                VARCHAR(200),
    device_recorded_at  TIMESTAMPTZ NOT NULL,
    server_received_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE operations.signature (
    id                  UUID PRIMARY KEY,
    order_id            UUID NOT NULL REFERENCES operations.service_order (id),
    signer              VARCHAR(20) NOT NULL CHECK (signer IN ('technician', 'customer')),
    signer_name         VARCHAR(150) NOT NULL,
    svg_path            TEXT NOT NULL,                        -- trazo de la firma (path SVG): pesa poco y no necesita archivo
    signed_at           TIMESTAMPTZ NOT NULL,
    CONSTRAINT one_signature_per_signer UNIQUE (order_id, signer)
);

CREATE TABLE operations.photo (
    id           UUID PRIMARY KEY,
    order_id     UUID NOT NULL REFERENCES operations.service_order (id),
    station_id   UUID,
    object_key   VARCHAR(300) NOT NULL,                       -- RNF-05: el archivo vive fuera de la BD
    content_type VARCHAR(50) NOT NULL,
    taken_at     TIMESTAMPTZ NOT NULL
);

-- Idempotencia de la sincronizacion: cada elemento procesado (por su id de cliente) con su resultado.
CREATE TABLE operations.sync_receipt (
    client_id     UUID PRIMARY KEY,
    technician_id UUID NOT NULL,
    type          VARCHAR(30) NOT NULL,
    result        VARCHAR(20) NOT NULL,
    reason        VARCHAR(300),
    received_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
--rollback DROP TABLE operations.sync_receipt, operations.photo, operations.signature, operations.application, operations.inspection, operations.order_planned_product, operations.order_station, operations.service_order; DROP SEQUENCE operations.order_code_seq;
