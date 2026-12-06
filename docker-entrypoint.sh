#!/bin/sh
# Wicker CMS — entrypoint kontenera (Etap 2, PostgreSQL).
# Wykrywa silnik po DATABASE_URL i doprowadza bazę do aktualnego schematu
# (db:init) przed startem aplikacji. Bez DATABASE_URL działa jak dotychczas
# (SQLite w wolumenie) — zero zmian dla standardowego docker compose up -d.
set -e

echo "Wicker: inicjalizacja bazy przed startem (db:init)"
npm run db:init

exec npm run start
