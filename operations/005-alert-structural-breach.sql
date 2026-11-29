--liquibase formatted sql

--changeset fumiga:operations-005-alert-structural-breach
-- RN-OPS-08 (documento): el tecnico marca una brecha estructural -> alerta alta.
ALTER TABLE operations.alert DROP CONSTRAINT alert_type_check;
ALTER TABLE operations.alert ADD CONSTRAINT alert_type_check CHECK (type IN ('rodent_captured', 'structural_breach', 'high_bait_consumption',
    'high_captures', 'station_damaged', 'station_missing', 'lamp_failure', 'station_not_inspected', 'manual', 'customer_request'));
--rollback ALTER TABLE operations.alert DROP CONSTRAINT alert_type_check;
