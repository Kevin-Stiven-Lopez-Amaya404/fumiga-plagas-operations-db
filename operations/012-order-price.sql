--liquibase formatted sql

--changeset fumiga:operations-012-order-price
-- Cobro por servicio (dueño, 2026-12-13): no hay tarifa fija; el administrador pone el valor de cada orden (antes de IVA).
-- Lo lee billing para emitir la cuenta de cobro al finalizar. El tecnico no lo ve (no sale en /me/*).
ALTER TABLE operations.service_order ADD COLUMN price_cop BIGINT CHECK (price_cop >= 0);
--rollback ALTER TABLE operations.service_order DROP COLUMN price_cop;
