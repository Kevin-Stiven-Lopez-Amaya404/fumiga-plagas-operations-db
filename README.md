# fumiga-plagas-operations-db

Migraciones **Liquibase** del esquema `operations` de PostgreSQL. Dueño: [`fumiga-plagas-operations-service`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-operations-service) (ADR-004). Ningún otro servicio lee ni escribe este esquema.

- `changelog-master.yaml`: lista ordenada de cambios.
- `operations/0xx-*.sql`: estructura (corre en todos los entornos).
- `operations/9xx-seed-dev*.sql`: datos de prueba, solo con `--contexts=dev`.

Reglas: un changeset aplicado **no se edita**; se agrega uno nuevo. Cada changeset lleva su `--rollback`.

Se ejecuta desde [`fumiga-plagas-infra`](https://github.com/Kevin-Stiven-Lopez-Amaya404/fumiga-plagas-infra): `docker compose run --rm liquibase-operations`.
