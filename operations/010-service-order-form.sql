--liquibase formatted sql

--changeset fumiga:operations-010-service-order-form
-- Formato en papel FMP-SST-F-037 (orden de servicio, revisado 2026-12-13).
-- Tipos de servicio: el formato marca varias casillas; se guardan separadas por coma en service_type.
ALTER TABLE operations.service_order ALTER COLUMN service_type TYPE VARCHAR(250);
-- Percepcion de infestacion y hallazgos generales de la visita.
ALTER TABLE operations.service_order ADD COLUMN infestation_level VARCHAR(6) CHECK (infestation_level IN ('HIGH', 'MEDIUM', 'LOW', 'NONE'));
ALTER TABLE operations.service_order ADD COLUMN findings VARCHAR(2000);
-- Por producto aplicado: organismo objetivo, metodo y tipo de control (la dosis es quantity y el sitio es area).
ALTER TABLE operations.application ADD COLUMN target_pest VARCHAR(100);
ALTER TABLE operations.application ADD COLUMN method VARCHAR(60);
ALTER TABLE operations.application ADD COLUMN control_type VARCHAR(8) CHECK (control_type IN ('CHEMICAL', 'PHYSICAL'));
-- Cedula de quien firma (FIRMA / CC).
ALTER TABLE operations.signature ADD COLUMN signer_document VARCHAR(20);
--rollback ALTER TABLE operations.signature DROP COLUMN signer_document; ALTER TABLE operations.application DROP COLUMN control_type; ALTER TABLE operations.application DROP COLUMN method; ALTER TABLE operations.application DROP COLUMN target_pest; ALTER TABLE operations.service_order DROP COLUMN findings; ALTER TABLE operations.service_order DROP COLUMN infestation_level; ALTER TABLE operations.service_order ALTER COLUMN service_type TYPE VARCHAR(100);
