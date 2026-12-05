# Wicker CMS — czysta instancja w Dockerze (3 minuty)

Ta paczka zawiera wyłącznie pliki wdrożeniowe: `Dockerfile`,
`docker-compose.yml`, `.dockerignore`, `.env.example` i tę instrukcję.
Zero danych testowych, zero baz w środku — stawiasz własną, czystą
instancję Wicker CMS u siebie.

## Czego potrzebujesz

- Docker z docker compose (wersja z wtyczką Compose v2),
- kopia kodu Wicker CMS (repozytorium projektu).

## Kroki

1. **Katalog aplikacji.** Skopiuj pliki z tej paczki do katalogu
   głównego kopii kodu Wicker CMS (tam, gdzie leży `package.json`).

2. **(Opcjonalnie) zmienne środowiskowe.** Zajrzyj do `.env.example` —
   dla instalacji wewnętrznej odkomentuj `DEMO_MODE=1`, żeby ukryć
   serwis przed wyszukiwarkami.

3. **Zbuduj i uruchom:**

   ```bash
   docker compose up -d --build
   ```

   Pierwszy build trwa kilka minut (instalacja zależności i budowa
   aplikacji). Kontener nasłuchuje na porcie 3000.

4. **Zainicjuj bazę (jednorazowo).** Wolumen `wicker-db` startuje pusty,
   więc po pierwszym uruchomieniu utwórz schemat i pierwsze konto:

   ```bash
   docker compose exec wicker npm run db:push
   docker compose exec wicker npm run db:seed
   ```

   `db:seed` wypisze w terminalu **wygenerowane hasło pierwszego
   administratora** (login: `admin`). Zapisz je od razu.

5. **Zaloguj się i zmień hasło.** Otwórz
   `http://localhost:3000/admin/logowanie`, zaloguj się danymi
   administratora i w panelu (Konto) ustaw własne, silne hasło.

## Gdzie żyją Twoje dane

- `wicker-db` — baza SQLite (treści, konta, sesje),
- `wicker-uploads` — przesłane zdjęcia.

Obie w wolumenach Docker: przetrwają `docker compose down`,
rebuild i aktualizacje obrazu.

## Aktualizacja

```bash
git pull            # nowa wersja kodu w Twojej kopii
docker compose up -d --build
```

Baza i zdjęcia zostają na miejscu; aplikacja buduje się od nowa
na świeżym kodzie.

## Uwagi dla audytorów

- Panel to zwykła usługa HTTP — dostęp do `/admin` możesz dodatkowo
  ograniczyć na poziomie reverse proxy (allowlist IP/VPN).
- Skrypty śledzące przechodzą skaner `safe-scripts.ts` i startują
  dopiero po zgodzie gościa (Consent Mode v2).
- Backup to kopia wolumenu `wicker-db` (jeden plik SQLite; poza
  ruchem aplikacji użyj `VACUUM INTO` dla spójnej kopii na żywo).
