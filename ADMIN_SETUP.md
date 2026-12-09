# Wicker CMS — czysta instancja w Dockerze (3 minuty)

Ta paczka zawiera wyłącznie pliki wdrożeniowe: `Dockerfile`,
`docker-compose.yml`, `docker-entrypoint.sh`, `.dockerignore`,
`.env.example` i tę instrukcję. Zero danych testowych, zero baz w
środku — stawiasz własną, czystą instancję Wicker CMS u siebie.

## Czego potrzebujesz

- Docker z docker compose (wersja z wtyczką Compose v2),
- kopia kodu Wicker CMS (repozytorium projektu).

## Kroki

1. **Katalog aplikacji.** Skopiuj pliki z tej paczki do katalogu
   głównego kopii kodu Wicker CMS (tam, gdzie leży `package.json`).

2. **(Opcjonalnie) zmienne środowiskowe.** Zajrzyj do `.env.example` —
   dla instalacji wewnętrznej odkomentuj `DEMO_MODE=1`, żeby ukryć
   serwis przed wyszukiwarkami; dla logowania firmowego ustaw `AUTH_MODE`
   i dane dostawcy (OpenID Connect albo LDAP). Chcesz od razu ustawić
   swoje hasło administratora? Dodaj `WICKER_ADMIN_PASSWORD` do
   `environment` usługi w `docker-compose.yml` (minimum 8 znaków).

3. **Zbuduj i uruchom:**

   ```bash
   docker compose up -d --build
   ```

   Pierwszy build trwa kilka minut (instalacja zależności i budowa
   aplikacji). Kontener nasłuchuje na localhost:3000 — port jest
   publikowany wyłącznie lokalnie, świat widzi stronę dopiero przez
   Twój reverse proxy (HTTPS). Cały proces w kontenerze działa jako
   użytkownik `node`, nie root. Entrypoint (`docker-entrypoint.sh`)
   przed startem doprowadza bazę do aktualnego schematu
   (`npm run db:init`) — bezpiecznie przy każdej aktualizacji.

4. **Zainicjuj bazę i konto administratora (jednorazowo).** Wolumen
   `wicker-db` startuje pusty, więc po pierwszym uruchomieniu utwórz
   schemat i pierwsze konto:

   ```bash
   docker compose exec wicker npm run db:init
   docker compose exec wicker npm run db:seed
   ```

   `db:seed` wypisze w terminalu **wygenerowane hasło pierwszego
   administratora** (login: `admin`). Zapisz je od razu. Jeśli
   ustawiłeś `WICKER_ADMIN_PASSWORD`, seed użyje Twojego hasła
   i nie wypisze go w terminalu.

5. **Zaloguj się i zmień hasło.** Otwórz
   `http://localhost:3000/admin/logowanie`, zaloguj się danymi
   administratora i w panelu (Konto) ustaw własne, silne hasło.
   Możesz też dodać klucz biometryczny (passkey): w „Moje konto”
   zapisz klucz z telefonu lub komputera i loguj się bez hasła.

## Opcjonalnie: PostgreSQL zamiast SQLite (Etap 2)

Standardowe `docker compose up -d` działa na SQLite — zero zmian.
Dla wdrożeń korporacyjnych możesz postawić bazę PostgreSQL jednym
poleceniem:

```bash
docker compose --profile postgres up -d --build
```

Profil `postgres` dokłada kontener `postgres:17-alpine`. Ustaw
`POSTGRES_PASSWORD` w `.env` (compose odmówi startu bez niego),
odkomentuj `DATABASE_URL` w usłudze `wicker` (w `docker-compose.yml`),
a aplikacja przełączy się z SQLite na postgres.js; entrypoint sam
wykona migracje przed startem. Zgodność schematów obu silników
pilnuje test kontraktowy w każdym `npm run verify`.

## Opcjonalnie: logowanie firmowe (SSO)

Wicker obsługuje OpenID Connect (Microsoft Entra ID, Keycloak) oraz
LDAP/Active Directory — tryby `oidc`, `ldap` i `hybrid` (SSO +
awaryjne logowanie lokalne dla administratora technicznego).
Konfiguracja to wyłącznie zmienne środowiskowe z `.env.example`:
`AUTH_MODE`, dane dostawcy i mapowanie grup na role panelu
(`admin` / `redaktor` / `autor` / `obserwator`). Bez `AUTH_MODE` nic
się nie zmienia: logowanie lokalne login + hasło. Szczegóły opisuje
dokumentacja wdrażana razem z kopią kodu.

## Integracje i automatyzacja: REST API i serwer MCP

Wicker można obsługiwać programowo — z integracji firmowych, skryptów
albo agentów AI. Wszystko kręci się wokół jednego pojęcia: klucza API
z zakresami, który tworzysz w panelu (Ustawienia → API).

- **Klucz dostaje tylko te zakresy, które nadasz** (odczyt treści, media,
  publikacja, wygląd/motywy) — klucz do odczytu nie zmieni ani litery,
  klucz do treści nie przemaluje wyglądu serwisu.
- **REST API**: trasy `/-/api/v1` pokrywają odczyt i zapis stron, wpisów
  i mediów (nagłówek `Authorization: Bearer <klucz>`). Pełna, interaktywna
  dokumentacja z przykładami, kodami błędów i limitami żyje w Twojej
  instalacji pod adresem `/api-docs`.
- **Serwer MCP** (protokół dla agentów AI): czternaście narzędzi po HTTP
  pod `/-/mcp` (ten sam klucz i zakresy) — agent może przeczytać treści,
  napisać szkic, złożyć elementy strony, opublikować, wgrać zdjęcia,
  przeszukać serwis i zmienić wygląd. Zmiany motywu pilnuje wbudowana
  walidacja kontrastu WCAG, a każdy zapis zostawia migawkę w historii
  wyglądu. Do pracy lokalnej wariant stdio: `npm run mcp:stdio`.
- **Limity i bezpieczeństwo wspólne z panelem**: klucze API dzielą
  limity z resztą systemu, w każdej chwili da się je unieważnić
  w panelu, a webhooki powiadomień podpisuje HMAC-SHA256.

## Gdzie żyją Twoje dane

- `wicker-db` — baza SQLite (treści, konta, sesje),
- `wicker-uploads` — przesłane zdjęcia.

Obie w wolumenach Docker: przetrwają `docker compose down`,
rebuild i aktualizacje obrazu. W profilu postgres baza żyje w
`./data/pg` na hoście.

## Aktualizacja

```bash
git pull            # nowa wersja kodu w Twojej kopii
docker compose up -d --build
```

Baza i zdjęcia zostają na miejscu; entrypoint przed startem
doprowadza schemat do aktualnej wersji (`db:init` — idempotentne).

## Uwagi dla audytorów

- Panel to zwykła usługa HTTP — dostęp do `/admin` możesz dodatkowo
  ograniczyć na poziomie reverse proxy (allowlist IP/VPN).
- Kontener działa jako użytkownik `node` (nie root), a port
  publikujemy wyłącznie na localhost hosta — na świat wystawia
  stronę dopiero Twój reverse proxy (HTTPS).
- Skrypty śledzące przechodzą skaner `safe-scripts.ts` i startują
  dopiero po zgodzie gościa (Consent Mode v2).
- Polityka CSP witryny publicznej powstaje z konfiguracji serwisu:
  własne skrypty Wickera wchodzą jako hashe `sha256` (bez
  `'unsafe-inline'`), a domeny dostawców tylko tam, gdzie realnie
  ich używasz. Gotowy nagłówek dostajesz w `csp-header.txt` paczki
  eksportu (przykłady dla Nginx/Caddy/Apache w środku).
- Multi-site: każda treść i uprawnienie należy do konkretnego serwisu —
  panel weryfikuje rolę użytkownika per serwis, a kwerendy filtrują
  po `siteId` (izolacja między serwisami jest w warstwie danych,
  nie w dobrej woli interfejsu).
- Backup to kopia wolumenu `wicker-db` (jeden plik SQLite; poza
  ruchem aplikacji użyj `VACUUM INTO` dla spójnej kopii na żywo).
  W profilu postgres — standardowe narzędzia `pg_dump`.
