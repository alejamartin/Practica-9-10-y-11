#!/usr/bin/env bash
# Ejercicio 2.1: borra y vuelve a crear la base completa (DROP DATABASE + CREATE DATABASE),
# ejecuta las migraciones numeradas en orden (esquema, datos, normalizacion, disparadores,
# procedimientos) y muestra el conteo de renglones por tabla. Se puede ejecutar varias veces.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB="${DB_NAME:-vitalmed_db}"
export PGHOST="${PGHOST:-db}" PGPORT="${PGPORT:-5432}" PGUSER="${PGUSER:-vitalmed}" PGPASSWORD="${PGPASSWORD:-vitalmed}"
PSQL=(psql -X -q -v ON_ERROR_STOP=1)

echo ">> Esperando al servidor PostgreSQL en ${PGHOST}:${PGPORT} ..."
for i in $(seq 1 60); do
  if pg_isready -q -h "$PGHOST" -p "$PGPORT" -U "$PGUSER"; then break; fi
  if [ "$i" = 60 ]; then echo "ERROR: el servidor no respondio en 60 segundos"; exit 1; fi
  sleep 1
done

echo ">> DROP DATABASE / CREATE DATABASE ${DB}"
"${PSQL[@]}" -d postgres -c "DROP DATABASE IF EXISTS ${DB} WITH (FORCE)"
"${PSQL[@]}" -d postgres -c "CREATE DATABASE ${DB}"

cd "$ROOT/practica9-12"
for f in $(ls migraciones/*.sql | LC_ALL=C sort); do
  echo ">> Migracion: ${f}"
  PGOPTIONS='--client-min-messages=warning' "${PSQL[@]}" -d "$DB" -f "$f"
done

echo ">> Renglones por tabla:"
"${PSQL[@]}" -d "$DB" -c "
SELECT table_name AS tabla,
       (xpath('/row/c/text()',
              query_to_xml(format('SELECT count(*) AS c FROM %I.%I', table_schema, table_name),
                           false, true, '')))[1]::text::int AS renglones
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;"
echo ">> Base ${DB} lista."
