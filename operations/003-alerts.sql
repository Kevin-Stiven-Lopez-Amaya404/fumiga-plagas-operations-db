--liquibase formatted sql

--changeset fumiga:operations-003-alerts
-- HU-ADM-012 / HU-CLI-004: alertas automaticas (al finalizar una orden, RN-OPS-09) y manuales, con visita correctiva.
CREATE SEQUENCE operations.alert_seq;

CREATE TABLE operations.alert (
    id                   UUID PRIMARY KEY,
    code                 VARCHAR(20)  NOT NULL UNIQUE,
    customer_id          UUID         NOT NULL,
    site_id              UUID         NOT NULL,
    customer_name        VARCHAR(200) NOT NULL,  -- copia para listar sin llamar a customers
    site_name            VARCHAR(200) NOT NULL,
    order_id             UUID REFERENCES operations.service_order (id),
    station_id           UUID,
    station_code         VARCHAR(20),
    type                 VARCHAR(30)  NOT NULL CHECK (type IN ('rodent_captured', 'high_captures', 'station_damaged',
                             'station_missing', 'lamp_failure', 'station_not_inspected', 'manual', 'customer_request')),
    severity             VARCHAR(10)  NOT NULL CHECK (severity IN ('high', 'medium', 'low')),
    title                VARCHAR(200) NOT NULL,
    description          VARCHAR(1000),
    status               VARCHAR(12)  NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'scheduled', 'resolved')),
    corrective_order_id  UUID REFERENCES operations.service_order (id),
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    due_at               TIMESTAMPTZ  NOT NULL,
    resolved_at          TIMESTAMPTZ,
    resolution_note      VARCHAR(500)
);
CREATE INDEX alert_status_idx ON operations.alert (status, severity, due_at);
CREATE INDEX alert_customer_idx ON operations.alert (customer_id, created_at DESC);
-- Una alerta automatica por estacion y orden (si el tecnico corrige la inspeccion no se duplica)
CREATE UNIQUE INDEX alert_auto_once ON operations.alert (order_id, station_id, type) WHERE order_id IS NOT NULL AND station_id IS NOT NULL;
--rollback DROP TABLE operations.alert; DROP SEQUENCE operations.alert_seq;
