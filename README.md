# Wicker CMS — paczka startowa wdrożenia (Docker)

To repozytorium jest **techniczną wizytówką** Wicker CMS: zawiera dokładnie te
pliki wdrożeniowe, które dostaje klient przy wdrożeniu produktu. Kod samego
CMS-a jest własnością autora i w tym repo nie występuje — tutaj zobaczysz,
jak wygląda czyste, powtarzalne wdrożenie i na jakich zasadach działa system.

## Czym jest Wicker CMS

Lekki system zarządzania treścią dla małych firm i organizacji: panel
administracyjny w 100% po polsku, strony publiczne składane z gotowych
elementów (klocków), bez ciężkich kreatorów typu Elementor. Filozofia
produktu: **strona klienta ma być szybka, prosta w prowadzeniu i bezpieczna**,
a nie „konfigurowalna we wszystko”.

## Co tu leży

| Plik | Rola |
| --- | --- |
| `Dockerfile` | Obraz kontenera: pełna instalacja zależności i budowa aplikacji w obrazie, baza SQLite w wolumenie |
| `docker-compose.yml` | Jedna usługa `wicker`, dwa wolumeny (baza + zdjęcia), `restart: unless-stopped` |
| `.dockerignore` | Co nie trafia do obrazu: zależności, bazy, sekrety, dane instalacji |
| `.env.example` | Zmienne środowiskowe z polskimi komentarzami (m.in. tryb noindex dla instalacji wewnętrznych) |
| `ADMIN_SETUP.md` | Instrukcja wdrożenia krok po kroku (3 minuty) + uwagi dla audytorów |

Paczka zakłada kopię kodu Wicker CMS (repozytorium projektu) — pliki kładzie
się do katalogu głównego aplikacji i uruchamia `docker compose up -d --build`.
Szczegóły: `ADMIN_SETUP.md`.

## Architektura w pigułce

- **TypeScript strict** w całym kodzie (włącznie z `noUncheckedIndexedAccess`).
- **Next.js 16** (App Router) + **React 19**; łącznie siedem zależności
  produkcyjnych — tyle, ile naprawdę potrzebuje.
- **SQLite + Drizzle ORM**: cała treść serwisu to jeden plik bazy, który
  kopiujesz razem z backupem. Zero osobnego serwera bazy do utrzymania.
- **Zod** sprawdza każdą daną wejściową (treści, linki, ustawienia) przed
  zapisem i przy każdym odczycie z bazy.
- **Publiczna strona niemal bez JavaScriptu**: ~120 kB HTML + CSS, zero
  wtyczek, brak bazy danych po stronie publicznej. Skrypty pojawiają się
  tylko tam, gdzie są naprawdę potrzebne (np. rozwijane menu na telefonie).
- **Bezpieczeństwo warstwowe**: hasła w scrypt z `node:crypto`, sesje
  httpOnly, białe listy protokołów i znaczników HTML (`safe-url`, `safe-text`,
  `safe-scripts`), skaner skryptów śledzących, ochrona przed SSRF i podpis
  HMAC w webhooku powiadomień, role RBAC (admin / redaktor / autor / obserwator).
- **RODO od podstaw**: moduł zgód na cookies (Google Consent Mode v2),
  skrypty analityczne śpią do czasu zgody gościa, osadzone widżety (mapy,
  rezerwacje) ładują się dopiero po akceptacji.

## Zobacz na żywo

- **[it-demo.wickerwork.pl](https://it-demo.wickerwork.pl)** — środowisko
  testowe dla działów IT i bezpieczeństwa: konta demonstracyjne trzech ról
  RBAC, historia zmian z przywracaniem, poligon skanera skryptów, paczka
  Docker do pobrania. Instancja resetuje się do czystego stanu co 3 godziny.
- **[demo.wickerwork.pl](https://demo.wickerwork.pl)** — pełne demo produktowe
  dla właścicieli firm (panel: login `demo`, hasło `demo1234`).
- **[wickerwork.pl](https://wickerwork.pl)** — strona produktu, oferta i kontakt.

## Chcesz Wickera u siebie?

Napisz przez [wickerwork.pl](https://wickerwork.pl). Wdrożenie obejmuje
skonfigurowaną instancję, Twoje treści i przekazanie sterów: po domknięciu
prowadzisz stronę samodzielnie z panelu, bez wiedzy technicznej.

## Licencja

Pliki wdrożeniowe w tym repozytorium udostępniono na licencji **MIT**
(patrz `LICENSE`). Nazwa Wicker CMS, kod produktu i jego dokumentacja
pozostają własnością autora.
