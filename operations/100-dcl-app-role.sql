--liquibase formatted sql

-- DCL (2026-12-13): el servicio operations se conecta con su propio rol, operations_app, que solo puede leer y escribir datos
-- de su esquema. No crea ni cambia tablas (eso lo hace Liquibase con el usuario dueno) ni ve los otros esquemas.
-- La clave del rol NO va aqui: la pone infra (deploy/db-roles.sh) desde el .env del servidor.

--changeset fumiga:operations-100-app-role splitStatements:false
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'operations_app') THEN
        CREATE ROLE operations_app NOLOGIN;
    END IF;
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO operations_app', current_database());
END
$$;
--rollback DROP OWNED BY operations_app; DROP ROLE IF EXISTS operations_app;

--changeset fumiga:operations-100-app-grants runOnChange:true
GRANT USAGE ON SCHEMA operations TO operations_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA operations TO operations_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA operations TO operations_app;
-- Las tablas y secuencias que Liquibase cree despues en este esquema quedan con los mismos permisos.
ALTER DEFAULT PRIVILEGES IN SCHEMA operations GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO operations_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA operations GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO operations_app;
--rollback REVOKE ALL ON ALL TABLES IN SCHEMA operations FROM operations_app; REVOKE ALL ON ALL SEQUENCES IN SCHEMA operations FROM operations_app; REVOKE USAGE ON SCHEMA operations FROM operations_app;
