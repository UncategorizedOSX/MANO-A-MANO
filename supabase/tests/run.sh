#!/usr/bin/env bash
# Ejecuta stub + migraciones + pruebas sobre una base PostgreSQL vacía.
# Uso: supabase/tests/run.sh <nombre_de_base>   (requiere psql/createdb en PATH)
set -euo pipefail
DB="${1:-mam_test}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
dropdb --if-exists "$DB"
for r in anon authenticated service_role; do psql -d postgres -qc "drop role if exists $r" ; done
createdb "$DB"
cat "$DIR/tests/supabase_stub.sql" "$DIR"/migrations/*.sql "$DIR/tests/rls_test.sql" \
  | psql -v ON_ERROR_STOP=1 -q -d "$DB" 2>&1 \
  | grep -vE '^ *(set_config|-+|0000.*|\(1 row\)|expect_error|delete_my_account)? *$'
