# Wicker CMS — paczka startowa wdrożenia (Docker)

To repozytorium jest techniczną wizytówką **Wicker CMS**: zawiera dokładnie te pliki wdrożeniowe, które dostaje klient przy uruchomieniu produktu na własnej infrastrukturze. Kod źródłowy samego CMS-a jest własnością autora i w tym repozytorium nie występuje — tutaj zobaczysz, jak wygląda czyste, powtarzalne wdrożenie i na jakich zasadach działa system.

## Czym jest Wicker CMS

Lekki system zarządzania treścią dla małych i średnich firm oraz organizacji: panel administracyjny w 100% po polsku, strony publiczne składane z gotowych elementów (klocków), bez ciężkich kreatorów i podatnych wtyczek. Filozofia produktu jest prosta: strona klienta ma być szybka, prosta w prowadzeniu i bezpieczna, a nie „konfigurowalna we wszystko”.

## Co znajduje się w paczce

| Plik | Rola |
| :--- | :--- |
| `Dockerfile` | Obraz kontenera na bazie `node:22-alpine`: pełna instalacja zależności i budowa aplikacji w obrazie, baza SQLite w wolumenie (dane przetrwają każdą aktualizację). |
| `docker-compose.yml` | Jedna usługa `wicker`, trwałe wolumeny na dane (`wicker-db` na bazę SQLite, `wicker-uploads` na przesłane zdjęcia), polityka `restart: unless-stopped`. |
| `.dockerignore` | Lista wykluczeń gwarantująca, że do obrazu nie trafią lokalne bazy testowe, sekrety ani pliki robocze. |
| `.env.example` | Szablon zmiennych środowiskowych z polskimi komentarzami (m.in. tryb `noindex` dla instalacji wewnętrznych i profil demonstracyjny dla działów IT). |
| `ADMIN_SETUP.md` | Instrukcja wdrożenia krok po kroku (uruchomienie w 3 minuty), inicjowanie bazy i pierwszego konta administratora, uwagi dla audytorów (izolacja `/admin` na reverse proxy, backup przez `VACUUM INTO`). |

> **Jak przebiega właściwe wdrożenie?** Powyższe pliki stanowią szkielet środowiska uruchomieniowego. Po ustaleniu zakresu współpracy klient uruchamia system na własnym serwerze z prywatnej kopii kodu poleceniem `docker compose up -d --build`. Szczegóły opisuje plik `ADMIN_SETUP.md`.

## Architektura w pigułce

- **TypeScript `strict` w całym kodzie** — włącznie z flagą `noUncheckedIndexedAccess`.
- **Wąski stos technologiczny:** Next.js 16 (App Router) + React 19 oraz zaledwie 7 zależności produkcyjnych — tyle, ile system naprawdę potrzebuje.
- **SQLite + Drizzle ORM:** cała treść serwisu mieści się w jednym pliku bazy, który kopiujesz razem z backupem. Zero osobnego silnika bazodanowego do utrzymania (z możliwością migracji na PostgreSQL przy wdrożeniach korporacyjnych).
- **Ścisła walidacja I/O:** schematy `Zod` sprawdzają każdą daną wejściową i wyjściową (treści, linki, ustawienia) przed zapisem oraz przy każdym odczycie z bazy.
- **Statyczny front niemal bez JavaScriptu:** ~120 kB HTML + jeden arkusz CSS, zero wtyczek i brak bazy danych po stronie publicznej. Skrypty pojawiają się wyłącznie tam, gdzie są niezbędne (np. menu mobilne).
- **Bezpieczeństwo warstwowe:** hasła hashowane funkcją `scrypt` (`node:crypto`), sesje `httpOnly`, deterministyczne białe listy protokołów i znaczników HTML (`safe-url`, `safe-text`, `safe-scripts`), skaner skryptów śledzących, ochrona przed SSRF oraz podpis `HMAC-SHA256` w webhooku powiadomień, a także kontrola dostępu RBAC (`admin` / `redaktor` / `autor` / `obserwator`).
- **RODO od podstaw:** wbudowany moduł zgód na cookies (Google Consent Mode v2) — skrypty analityczne pozostają uśpione do czasu zgody odwiedzającego, a zewnętrzne widżety (mapy, systemy rezerwacji) ładują się dopiero po akceptacji.

## Zobacz na żywo

- **Środowisko dla działów IT i bezpieczeństwa:** [it-demo.wickerwork.pl](https://it-demo.wickerwork.pl) — konta demonstracyjne ról RBAC, historia zmian z przywracaniem, poligon skanera skryptów (instancja resetuje się do czystego stanu co 3 godziny).
- **Pełne demo produktowe dla firm:** [demo.wickerwork.pl](https://demo.wickerwork.pl/admin/logowanie) (panel: login `demo`, hasło `demo1234`).
- **Strona produktu, architektura i kontakt:** [wickerwork.pl](https://wickerwork.pl) oraz [wickerwork.pl/dla-it](https://wickerwork.pl/dla-it).

## Chcesz uruchomić Wickera u siebie?

Napisz przez formularz na [wickerwork.pl](https://wickerwork.pl). Wdrożenie obejmuje skonfigurowaną instancję, strukturę pod Twoje treści oraz przekazanie sterów — po uruchomieniu prowadzisz stronę samodzielnie z polskiego panelu, bez wiedzy technicznej.

## Licencja

Pliki wdrożeniowe w tym repozytorium udostępniono na licencji MIT (patrz plik `LICENSE`). Nazwa **Wicker CMS**, kod źródłowy produktu oraz jego dokumentacja wewnętrzna pozostają wyłączną własnością autora.
