--liquibase formatted sql

--changeset fumiga:operations-011-survey-aspects
-- Encuesta de satisfaccion (aclaracion del dueño 2026-12-13): ademas de las estrellas, el cliente marca que le gusto y que
-- se puede mejorar (puntualidad, atencion del tecnico, explicacion, orden y limpieza, resultado). Codigos separados por coma.
ALTER TABLE operations.service_rating ADD COLUMN liked VARCHAR(120);
ALTER TABLE operations.service_rating ADD COLUMN improve VARCHAR(120);
--rollback ALTER TABLE operations.service_rating DROP COLUMN improve; ALTER TABLE operations.service_rating DROP COLUMN liked;
