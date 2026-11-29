--liquibase formatted sql

-- Datos semilla de DESARROLLO. Solo --contexts=dev. Los UUID de tecnico coinciden con iam.app_user.technician_id.
-- Las fechas que dependen de "hoy" son relativas (CURRENT_DATE) para que la demo no envejezca:
-- Carlos Perez siempre tiene el CAP "por vencer" y la Deltametrina siempre esta por vencerse y con stock bajo.

--changeset fumiga:operations-900-seed-dev context:dev
INSERT INTO operations.technician (id, code, full_name, document, phone, email, zone, daily_capacity) VALUES
  ('00000000-0000-0000-0000-000000000402', 'TEC-402', 'Roberto Mendoza', '80123402', '+57 310 402 0402', 'roberto.mendoza@fumigaplagas.co', 'Zona Industrial Occidente', 4),
  ('00000000-0000-0000-0000-000000000405', 'TEC-405', 'Carlos Perez',    '79123405', '+57 310 405 0405', 'carlos.perez@fumigaplagas.co',    'Zona Norte',                4),
  ('00000000-0000-0000-0000-000000000408', 'TEC-408', 'Maria Gomez',     '52123408', '+57 310 408 0408', 'maria.gomez@fumigaplagas.co',     'Centro Metropolitano',      4),
  ('00000000-0000-0000-0000-000000000410', 'TEC-410', 'Luis Martinez',   '10123410', '+57 310 410 0410', 'luis.martinez@fumigaplagas.co',   'Corredor Sur',              3);

INSERT INTO operations.license (id, technician_id, number, issuer, issued_on, expires_on) VALUES
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000402', 'CAP-2024-892', 'Secretaria Distrital de Salud de Bogota', CURRENT_DATE - 700, CURRENT_DATE + 365),
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000405', 'CAP-2023-415', 'Secretaria Distrital de Salud de Bogota', CURRENT_DATE - 1000, CURRENT_DATE + 18),
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000408', 'CAP-2025-108', 'Secretaria Seccional de Salud de Antioquia', CURRENT_DATE - 300, CURRENT_DATE + 460),
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000410', 'CAP-2023-662', 'Secretaria de Salud del Valle del Cauca', CURRENT_DATE - 900, CURRENT_DATE + 45);

INSERT INTO operations.product (id, commercial_name, active_ingredient, registry_number, category, unit, min_stock) VALUES
  ('00000000-0000-0000-0000-0000000b0001', 'Rodenticida Bromadiolona Bloque 20 g', 'Bromadiolona 0.005%',        'Reg. ICA 4821-CO',   'Rodenticida',   'kg',  5),
  ('00000000-0000-0000-0000-0000000b0002', 'Deltametrina 2.5% EC',                 'Deltametrina 25 g/L',        'Reg. ICA 9104-CO',   'Insecticida',   'L',   8),
  ('00000000-0000-0000-0000-0000000b0003', 'Gel Cucarachicida Fipronil',           'Fipronil 0.05%',             'Reg. ICA 3390-CO',   'Gel',           'und', 10),
  ('00000000-0000-0000-0000-0000000b0004', 'Cipermetrina 200 EC',                  'Cipermetrina 20%',           'Reg. ICA 7812-CO',   'Insecticida',   'L',   5),
  ('00000000-0000-0000-0000-0000000b0005', 'Amonio Cuaternario 5ta Generacion',    'Cloruro de benzalconio 10%', 'INVIMA 2021V-0012',  'Desinfectante', 'L',   15),
  ('00000000-0000-0000-0000-0000000b0006', 'Difethialone Pellets',                 'Difethialone 0.0025%',       'Reg. ICA 5520-CO',   'Rodenticida',   'kg',  4);

INSERT INTO operations.product_lot (id, product_id, lot_number, expires_on, stock) VALUES
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0001', 'BR-2025-09', CURRENT_DATE + 720, 18.5),
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0002', 'DL-2024-11', CURRENT_DATE + 17,  2.0),
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0003', 'FP-2025-04', CURRENT_DATE + 830, 35),
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0004', 'CP-2025-10', CURRENT_DATE + 660, 5.5),
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0005', 'AC-2025-02', CURRENT_DATE + 780, 42),
  (gen_random_uuid(), '00000000-0000-0000-0000-0000000b0006', 'DF-2025-06', CURRENT_DATE + 700, 12);
--rollback DELETE FROM operations.product_lot; DELETE FROM operations.product; DELETE FROM operations.license; DELETE FROM operations.technician;
