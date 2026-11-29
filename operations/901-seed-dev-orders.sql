--liquibase formatted sql

-- Ordenes de DESARROLLO con fechas relativas a hoy (siempre hay trabajo del dia). Solo --contexts=dev.
-- La copia del alcance se toma de customers.station: lectura entre esquemas permitida SOLO en este seed de desarrollo;
-- en ejecucion operations la obtiene por CustomerCatalog (ADR-001).
-- OS-125 (Roberto, hoy, Bodega 42, 28 estaciones) es la orden de la demo para la app del tecnico.

--changeset fumiga:operations-901-seed-dev-orders context:dev
WITH o(id, num, customer_id, site_id, customer_name, site_name, site_address, contact_name, contact_phone, service_type,
       day_offset, slot_start, slot_end, technician_id, status, cancel_reason) AS (VALUES
  ('00000000-0000-0000-0000-00000000a124'::uuid, 124, '00000000-0000-0000-0000-00000000c005'::uuid, '00000000-0000-0000-0000-000000005501'::uuid,
   'Piscicola Botero', 'Granja Km 14', 'Via Neiva - Palermo Km 14, Neiva', 'Patricia Botero', '+57 608 870 3344', 'Control perimetral de roedores',
   -1, '08:00'::time, '11:00'::time, '00000000-0000-0000-0000-000000000410'::uuid, 'cancelled', 'Lluvia fuerte: acceso inundado'),
  ('00000000-0000-0000-0000-00000000a125'::uuid, 125, '00000000-0000-0000-0000-00000000c001'::uuid, '00000000-0000-0000-0000-000000005101'::uuid,
   'Empresa Ejemplo S.A.', 'Bodega 42', 'Parque Industrial Norte, Bodega 42, Bogota', 'Carlos Mendoza', '+57 300 111 2233', 'Control integral de roedores',
   0, '09:00'::time, '11:00'::time, '00000000-0000-0000-0000-000000000402'::uuid, 'scheduled', NULL),
  ('00000000-0000-0000-0000-00000000a126'::uuid, 126, '00000000-0000-0000-0000-00000000c002'::uuid, '00000000-0000-0000-0000-000000005201'::uuid,
   'Industrias Alimenticias S.A.', 'Planta Principal', 'Av. El Dorado # 68C-61, Bogota', 'Laura Gomez', '+57 601 482 9100', 'Control de voladores',
   0, '14:00'::time, '16:00'::time, '00000000-0000-0000-0000-000000000408'::uuid, 'scheduled', NULL),
  ('00000000-0000-0000-0000-00000000a127'::uuid, 127, '00000000-0000-0000-0000-00000000c004'::uuid, '00000000-0000-0000-0000-000000005401'::uuid,
   'Supermercados El Amanecer', 'Sede Centro', 'Calle 13 # 5-40, Cali', 'Hernando Pardo', '+57 602 555 1020', 'Control de rastreros',
   0, '15:30'::time, '17:00'::time, '00000000-0000-0000-0000-000000000410'::uuid, 'scheduled', NULL),
  ('00000000-0000-0000-0000-00000000a128'::uuid, 128, '00000000-0000-0000-0000-00000000c003'::uuid, '00000000-0000-0000-0000-000000005301'::uuid,
   'Colegio San Martin', 'Campus Principal', 'Calle 10 # 43-20, Medellin', 'Andres Restrepo', '+57 604 321 4455', 'Fumigacion general',
   2, '08:00'::time, '10:00'::time, NULL, 'scheduled', NULL),
  ('00000000-0000-0000-0000-00000000a129'::uuid, 129, '00000000-0000-0000-0000-00000000c001'::uuid, '00000000-0000-0000-0000-000000005102'::uuid,
   'Empresa Ejemplo S.A.', 'Sede Norte', 'Autopista Norte Km 19, Bodega 7, Bogota', 'Carlos Mendoza', '+57 300 111 2233', 'Control integral de roedores',
   7, '09:00'::time, '11:00'::time, '00000000-0000-0000-0000-000000000402'::uuid, 'scheduled', NULL),
  ('00000000-0000-0000-0000-00000000a130'::uuid, 130, '00000000-0000-0000-0000-00000000c005'::uuid, '00000000-0000-0000-0000-000000005501'::uuid,
   'Piscicola Botero', 'Granja Km 14', 'Via Neiva - Palermo Km 14, Neiva', 'Patricia Botero', '+57 608 870 3344', 'Control perimetral de roedores',
   3, '08:00'::time, '12:00'::time, '00000000-0000-0000-0000-000000000408'::uuid, 'scheduled', NULL)
)
INSERT INTO operations.service_order (id, code, customer_id, site_id, customer_name, site_name, site_address, contact_name,
  contact_phone, service_type, scheduled_date, slot_start, slot_end, technician_id, status, cancel_reason)
SELECT id, 'OS-' || extract(year FROM CURRENT_DATE + day_offset)::int || '-' || num, customer_id, site_id, customer_name,
       site_name, site_address, contact_name, contact_phone, service_type, CURRENT_DATE + day_offset, slot_start, slot_end,
       technician_id, status, cancel_reason
FROM o;

INSERT INTO operations.order_station (order_id, station_id, type, code, zone, qr_code)
SELECT so.id, s.id, s.type, s.code, s.zone, s.qr_code
FROM operations.service_order so
JOIN customers.station s ON s.site_id = so.site_id AND s.status <> 'retired';

-- Productos previstos: rodenticida en las ordenes de roedores, gel en la de rastreros, deltametrina en voladores.
INSERT INTO operations.order_planned_product (order_id, product_id, dose) VALUES
  ('00000000-0000-0000-0000-00000000a125', '00000000-0000-0000-0000-0000000b0001', '20 g / estacion'),
  ('00000000-0000-0000-0000-00000000a125', '00000000-0000-0000-0000-0000000b0003', '0.5 g / punto'),
  ('00000000-0000-0000-0000-00000000a126', '00000000-0000-0000-0000-0000000b0002', '10 ml / L'),
  ('00000000-0000-0000-0000-00000000a127', '00000000-0000-0000-0000-0000000b0003', '0.5 g / punto'),
  ('00000000-0000-0000-0000-00000000a129', '00000000-0000-0000-0000-0000000b0001', '20 g / estacion'),
  ('00000000-0000-0000-0000-00000000a130', '00000000-0000-0000-0000-0000000b0001', '20 g / estacion');
--rollback DELETE FROM operations.order_planned_product; DELETE FROM operations.order_station; DELETE FROM operations.service_order;
