# Practicas 9-12 - VitalMed Pharmacy database

![CI](https://github.com/alejamartin/Practica-9-10-y-11/actions/workflows/ci.yml/badge.svg)

## Run everything with one command

```bash
docker compose up --exit-code-from runner
```

Requirements: Docker with Compose v2. It asks for nothing. The command:

1. starts PostgreSQL 17 and waits until it answers;
2. drops and recreates the database `vitalmed_db`, then applies the numbered migrations in order (schema, data, normalization, views, triggers, stored procedures, roles and permissions, history table) and prints the row count of every table;
3. runs every query of Part 3 (`practica9-12/consultas/`), printing its question and its result, in order;
4. runs the tests (`practica9-12/pruebas/`: views, batch edit, triggers, stored procedures and permissions) and **exits with an error if any of them fails**.

If everything works, the last line is `TODO CORRECTO: ...` and the exit code is 0.

## Inspect the database with pgAdmin or psql

```bash
docker compose up -d db
docker compose run --rm --entrypoint bash runner /work/scripts/recrear-base.sh   # exercise 2.1: rebuild from scratch
docker compose port db 5432                                                      # shows the local port to connect to
```

Connect to `localhost` on that port, database `vitalmed_db`, user `vitalmed`, password `vitalmed`. Stop everything with `docker compose down -v`.

## Repository layout

```text
compose.yaml                     db + runner services
scripts/recrear-base.sh          DROP/CREATE DATABASE + migrations + row counts
scripts/run-all.sh               the single command: rebuild, queries, tests
.github/workflows/ci.yml         GitHub Actions: runs the same script on every pull request
practica9-12/
  calculo.md                     Part 1 - relational calculus
  vistas.md                      Exercise 2.2 - views
  lote.md                        Exercise 2.4 - batch edit in one transaction
  consultas.md, consultas/       Part 3 - 27 queries (one .sql file each)
  disparadores.md                Part 4.2 - triggers
  procedimientos.md              Part 4.3 - stored procedures
  permisos.md                    Part 4.4 - permissions on procedures
  migraciones/                   numbered migrations (001 ... 008)
  pruebas/                       tests: views, batch edit, triggers, procedures, permissions
  evidencias/                    screenshots
```

## Continuous integration

The workflow in `.github/workflows/ci.yml` runs on every pull request: it starts a PostgreSQL service, rebuilds the schema from the versioned scripts, loads the sample data, runs the queries and the tests, and checks one query explicitly (8 rows in `persona`).

## Team

- Malagon Granados Rene Alejandro
- Martinez Vazquez Alejandra
- Valdez Adame Naxxini Giovani

Escuela Superior de Computo (ESCOM), Instituto Politecnico Nacional - Ingenieria en Sistemas Computacionales.

## Generative AI use declaration

The team used a generative AI assistant (Claude, by Anthropic) to help draft and explain SQL statements, migrations, tests, shell scripts, the Docker Compose file, the GitHub Actions workflow and the documentation. The team ran every query, trigger, stored procedure, view and test in its own PostgreSQL database; the results and screenshots reported come from those runs, not from the assistant. Each member is responsible for understanding the work and for the individual files under `practica9-12/integrantes/`.
