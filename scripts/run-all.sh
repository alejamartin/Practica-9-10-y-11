#!/usr/bin/env bash
# Comando unico del equipo: recrea la base, ejecuta cada consulta de la Parte 3 mostrando su
# pregunta y su resultado, ejecuta las pruebas de la Parte 4, ejecuta las consultas individuales
# de cada integrante y termina con error si alguna falla. No pide nada al usuario.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB="${DB_NAME:-vitalmed_db}"
export PGHOST="${PGHOST:-db}" PGPORT="${PGPORT:-5432}" PGUSER="${PGUSER:-vitalmed}" PGPASSWORD="${PGPASSWORD:-vitalmed}"
PSQL=(psql -X -q -v ON_ERROR_STOP=1)

echo "================ 1. Base desde cero ================"
bash "$ROOT/scripts/recrear-base.sh"

cd "$ROOT/practica9-12"

echo
echo "================ 2. Consultas de la Parte 3 ================"
for f in $(ls consultas/*.sql | LC_ALL=C sort); do
  echo
  echo "----------------------------------------------------------------"
  head -n 1 "$f" | sed 's/^-- //'
  grep -m 1 '^-- Pregunta:' "$f" | sed 's/^-- //' || true
  "${PSQL[@]}" -d "$DB" -f "$f"
done

echo
echo "================ 3. Pruebas de vistas, lote, disparadores, procedimientos y permisos ================"
for f in $(ls pruebas/*.sql | LC_ALL=C sort); do
  echo ">> ${f}"
  "${PSQL[@]}" -d "$DB" -f "$f" 2>&1
done

echo
echo "================ 4. Consultas individuales de cada integrante ================"
for f in $(ls integrantes/*.sql 2>/dev/null | LC_ALL=C sort || true); do
  echo
  echo ">> ${f}"
  "${PSQL[@]}" -d "$DB" -f "$f"
done

echo
echo "================ TODO CORRECTO: consultas y pruebas terminaron sin errores ================"
