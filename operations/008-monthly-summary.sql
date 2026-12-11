--liquibase formatted sql

--changeset fumiga:operations-008-monthly-summary
-- Resumen mensual al cliente (Stitch "Configuración"): recuerda a qué empresa ya se le publicó el resumen de cada mes,
-- para que el job no lo repita si corre dos veces o se reinicia.
CREATE TABLE operations.monthly_summary_sent (
    customer_id  UUID       NOT NULL,
    period       CHAR(7)    NOT NULL,   -- 'YYYY-MM'
    sent_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (customer_id, period)
);
--rollback DROP TABLE operations.monthly_summary_sent;
