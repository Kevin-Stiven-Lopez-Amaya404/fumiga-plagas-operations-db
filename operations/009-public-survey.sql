--liquibase formatted sql

--changeset fumiga:operations-009-public-survey
-- Cliente 2026-12-12: encuesta por enlace (correo y WhatsApp) sin iniciar sesion; esas calificaciones no tienen usuario.
-- source dice de donde vino: APP (portal del cliente) o LINK (enlace publico).
ALTER TABLE operations.service_rating ALTER COLUMN rated_by DROP NOT NULL;
ALTER TABLE operations.service_rating ADD COLUMN source VARCHAR(10) NOT NULL DEFAULT 'APP' CHECK (source IN ('APP', 'LINK'));
--rollback ALTER TABLE operations.service_rating DROP COLUMN source; ALTER TABLE operations.service_rating ALTER COLUMN rated_by SET NOT NULL;
