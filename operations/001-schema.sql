--liquibase formatted sql

--changeset fumiga:operations-001-schema
CREATE SCHEMA IF NOT EXISTS operations;

CREATE TABLE operations.technician (
    id              UUID PRIMARY KEY,
    code            VARCHAR(10) NOT NULL UNIQUE CHECK (code ~ '^TEC-\d{3,}$'),
    full_name       VARCHAR(150) NOT NULL,
    document        VARCHAR(30)  NOT NULL UNIQUE,
    phone           VARCHAR(30),
    email           VARCHAR(254),
    zone            VARCHAR(100),
    daily_capacity  INT NOT NULL DEFAULT 4 CHECK (daily_capacity BETWEEN 1 AND 8),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- CAP: carne de aplicador de plaguicidas (RN-OPS-02). Se guarda el historial; el vigente es el de vencimiento mas lejano.
CREATE TABLE operations.license (
    id             UUID PRIMARY KEY,
    technician_id  UUID NOT NULL REFERENCES operations.technician (id),
    number         VARCHAR(50)  NOT NULL,
    issuer         VARCHAR(150) NOT NULL,
    issued_on      DATE NOT NULL,
    expires_on     DATE NOT NULL CHECK (expires_on > issued_on)
);
CREATE INDEX license_technician_idx ON operations.license (technician_id, expires_on DESC);

CREATE TABLE operations.product (
    id                 UUID PRIMARY KEY,
    commercial_name    VARCHAR(150) NOT NULL,
    active_ingredient  VARCHAR(150),
    registry_number    VARCHAR(60)  NOT NULL UNIQUE,
    category           VARCHAR(60),
    unit               VARCHAR(10)  NOT NULL,
    min_stock          NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK (min_stock >= 0)
);

CREATE TABLE operations.product_lot (
    id          UUID PRIMARY KEY,
    product_id  UUID NOT NULL REFERENCES operations.product (id),
    lot_number  VARCHAR(40) NOT NULL,
    expires_on  DATE NOT NULL,
    stock       NUMERIC(12, 3) NOT NULL CHECK (stock >= 0),
    CONSTRAINT lot_per_product UNIQUE (product_id, lot_number)
);

CREATE TABLE operations.outbox (
    id            UUID PRIMARY KEY,
    type          VARCHAR(100) NOT NULL,
    version       INT NOT NULL DEFAULT 1,
    payload       JSONB NOT NULL,
    occurred_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at  TIMESTAMPTZ
);
--rollback DROP SCHEMA operations CASCADE;
