--liquibase formatted sql

--changeset fumiga:operations-006-order-tracking splitStatements:false
-- Seguimiento en vivo (decision del dueno 2026-11-30): solo durante la visita, desde "Voy en camino" hasta finalizar.
-- Se guarda UNA posicion por orden (la ultima), no el recorrido; al finalizar o cancelar la orden se borra.
CREATE TABLE operations.order_tracking (
    order_id       UUID PRIMARY KEY REFERENCES operations.service_order (id) ON DELETE CASCADE,
    technician_id  UUID NOT NULL REFERENCES operations.technician (id),
    lat            DOUBLE PRECISION NOT NULL CHECK (lat BETWEEN -90 AND 90),
    lng            DOUBLE PRECISION NOT NULL CHECK (lng BETWEEN -180 AND 180),
    accuracy_m     INTEGER CHECK (accuracy_m >= 0),
    recorded_at    TIMESTAMPTZ NOT NULL,
    received_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE FUNCTION operations.forget_tracking() RETURNS trigger AS $$
BEGIN
    IF NEW.status IN ('finalized', 'cancelled') THEN
        DELETE FROM operations.order_tracking WHERE order_id = NEW.id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER order_tracking_forget AFTER UPDATE OF status ON operations.service_order
    FOR EACH ROW WHEN (OLD.status IS DISTINCT FROM NEW.status) EXECUTE FUNCTION operations.forget_tracking();
--rollback DROP TRIGGER order_tracking_forget ON operations.service_order; DROP FUNCTION operations.forget_tracking(); DROP TABLE operations.order_tracking;
