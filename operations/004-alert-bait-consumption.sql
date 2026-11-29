--liquibase formatted sql

--changeset fumiga:operations-004-alert-bait-consumption
-- RN-OPS-08 (documento): consumo de cebo >= 75 % crea una alerta de severidad media.
ALTER TABLE operations.alert DROP CONSTRAINT alert_type_check;
ALTER TABLE operations.alert ADD CONSTRAINT alert_type_check CHECK (type IN ('rodent_captured', 'high_bait_consumption', 'high_captures',
    'station_damaged', 'station_missing', 'lamp_failure', 'station_not_inspected', 'manual', 'customer_request'));
--rollback ALTER TABLE operations.alert DROP CONSTRAINT alert_type_check;
