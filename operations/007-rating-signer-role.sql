--liquibase formatted sql

--changeset fumiga:operations-007-signer-role
-- Cargo de quien firma el cierre (auditorias): opcional, las firmas viejas quedan sin cargo.
ALTER TABLE operations.signature ADD COLUMN signer_role VARCHAR(100);
--rollback ALTER TABLE operations.signature DROP COLUMN signer_role;

--changeset fumiga:operations-007-service-rating
-- Calificacion del servicio por el cliente (1 a 5 y comentario), una por orden finalizada; sirve para medir a los tecnicos.
CREATE TABLE operations.service_rating (
    order_id     UUID PRIMARY KEY REFERENCES operations.service_order (id) ON DELETE CASCADE,
    stars        SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    comment      VARCHAR(500),
    rated_by     UUID NOT NULL,
    rated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
--rollback DROP TABLE operations.service_rating;
