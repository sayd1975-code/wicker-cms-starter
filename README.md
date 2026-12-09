# Wicker CMS — paczka startowa wdrożenia (Docker)

To repozytorium jest techniczną wizytówką **Wicker CMS**: zawiera dokładnie te pliki wdrożeniowe, które dostaje klient przy uruchomieniu produktu na własnej infrastrukturze. Kod źródłowy samego CMS-a jest własnością autora i w tym repozytorium nie występuje — tutaj zobaczysz, jak wygląda czyste, powtarzalne wdrożenie i na jakich zasadach działa system.

## Czym jest Wicker CMS

Lekki system zarządzania treścią dla małych i średnich firm oraz organizacji: panel administracyjny w 100% po polsku, strony publiczne składane z gotowych elementów (klocków), bez ciężkich kreatorów i podatnych wtyczek. Filozofia produktu jest prosta: strona klienta ma być szybka, prosta w prowadzeniu i bezpieczna, a nie „konfigurowalna we wszystko”.

## Co znajduje się w paczce

| Plik | Rola |
| :--- | :--- |
| `Dockerfile` | Obraz kontenera na bazie `node:22-alpine`: pełna instalacja zależności i budowa aplikacji w obrazie (w tym `db:init` — pusta baza ze schematem dla czasu budowy), baza SQLite w wolumenie (dane przetrwają każdą aktualizację). Całość działa jako użytkownik `node`, nie root. |
| `docker-compose.yml` | Jedna usługa `wicker`, trwałe wolumeny na dane (`wicker-db` na bazę SQLite, `wicker-uploads` na przesłane zdjęcia), polityka `restart: unless-stopped`; opcjonalny profil `postgres` (kontener `postgres:17-alpine` dla wdrożeń korporacyjnych). Port publikowany wyłącznie na localhost hosta — na świat stronę wystawia Twój reverse proxy (HTTPS). |
| `docker-entrypoint.sh` | Skrypt startowy kontenera: przed uruchomieniem aplikacji wykonuje idempotentne `db:init` (SQLite jak dotychczas, PostgreSQL po `DATABASE_URL`), więc każda aktualizacja obrazu sama doprowadza schemat bazy do aktualnej wersji. |
| `.dockerignore` | Lista wykluczeń gwarantująca, że do obrazu nie trafią lokalne bazy testowe, sekrety ani pliki robocze. |
| `.env.example` | Szablon zmiennych środowiskowych z polskimi komentarzami: tryb `noindex` dla instalacji wewnętrznych, profil demonstracyjny dla działów IT, własne hasło pierwszego administratora, logowanie firmowe SSO (OpenID Connect / LDAP / hybrid), logowanie biometryczne (passkeys/WebAuthn) oraz wybór silnika bazy (SQLite albo PostgreSQL przez `DATABASE_URL`). |
| `ADMIN_SETUP.md` | Instrukcja wdrożenia krok po kroku (uruchomienie w 3 minuty), inicjowanie bazy i pierwszego konta administratora, opcjonalny profil PostgreSQL, uwagi dla audytorów (izolacja `/admin` na reverse proxy, CSP, multi-site, backup przez `VACUUM INTO`). |

> **Jak przebiega właściwe wdrożenie?** Powyższe pliki stanowią szkielet środowiska uruchomieniowego. Po ustaleniu zakresu współpracy klient uruchamia system na własnym serwerze z prywatnej kopii kodu poleceniem `docker compose up -d --build`. Szczegóły opisuje plik `ADMIN_SETUP.md`.

## Architektura w pigułce

- **TypeScript `strict` w całym kodzie** — włącznie z flagą `noUncheckedIndexedAccess`.
- **Wąski stos technologiczny:** Next.js 16 (App Router) + React 19 oraz 12 zależności produkcyjnych — tyle, ile system naprawdę potrzebuje.
- **SQLite + Drizzle ORM (opcjonalnie PostgreSQL):** cała treść serwisu mieści się w jednym pliku bazy, który kopiujesz razem z backupem. Zero osobnego silnika bazodanowego do utrzymania; przy wdrożeniach korporacyjnych ta sama instalacja przełącza się na PostgreSQL jedną zmienną `DATABASE_URL` (profil `postgres` w compose), ze zgodnością schematów pilnowaną testem kontraktowym.
- **Logowanie lokalne, firmowe SSO albo biometria:** domyślnie login + hasło (hasła hashowane `scrypt` z `node:crypto`); opcjonalnie OpenID Connect (Microsoft Entra ID, Keycloak) lub LDAP/Active Directory — z mapowaniem grup dostawcy na role panelu i automatycznym zakładaniem kont przy pierwszym logowaniu. Dodatkowo logowanie biometryczne: passkeys (WebAuthn) — klucz zapisany w telefonie lub komputerze zamiast hasła.
- **Wygląd bez programisty:** gotowe presety motywów (m.in. korporacyjny, kancelaria, eko, ciemny), fonty WOFF2 z polskimi znakami serwowane z własnej domeny (zero zewnętrznych CDN), żywy podgląd motywu w panelu, podgląd strony Desktop 1280 px / Mobile 375 px oraz dodawanie elementów strony z kafelków z miniaturami układów.
- **Ścisła walidacja I/O:** schematy `Zod` sprawdzają każdą daną wejściową i wyjściową (treści, linki, ustawienia) przed zapisem oraz przy każdym odczycie z bazy.
- **Statyczny front niemal bez JavaScriptu:** zweryfikowane pliki statyczne (HTML, CSS, niezbędny JavaScript i media), zero wtyczek i brak bazy danych po stronie publicznej. Skrypty pojawiają się wyłącznie tam, gdzie są niezbędne (np. menu mobilne).
- **API dla integracji:** REST na trasach `/-/api/v1` (odczyt i zapis treści, media) z kluczami tworzonymi w panelu i osobnymi zakresami uprawnień — klucz do odczytu nie może przemalować serwisu, klucz do treści nie ruszy wyglądu. Interaktywna dokumentacja z przykładami i limitami (`/api-docs`) wchodzi w skład każdej instalacji.
- **Serwer MCP dla agentów AI:** czternaście narzędzi po protokole MCP (HTTP `/-/mcp` albo stdio) — agent AI może przeczytać serwis, napisać szkic, złożyć elementy strony, opublikować, wgrać zdjęcia i zmienić motyw. Zmiany wyglądu pilnuje walidacja kontrastu WCAG (nieczytelna paleta nie wejdzie), a operacje przechodzą przez te same klucze, zakresy i limity co panel.
- **Interfejs publiczny po polsku i angielsku:** język serwisu ustawisz w panelu; wbudowane słowniki interfejsu publicznego obsługują PL i EN.
- **Wyszukiwarka i publikacja zaplanowana:** pełnotekstowa wyszukiwarka stron i wpisów na trasie `/szukaj` oraz wejście wersji roboczej na żywo o wybranej dacie i godzinie.
- **Terminy ważności elementów:** każdy element strony (baner, ogłoszenie, sekcja promocyjna) może mieć zakres „widoczny od – do” — sam pojawia się i znika o wyznaczonej godzinie, a redaktor widzi w panelu znaczek „poza terminem”. Serwer liczy widoczność przy renderowaniu: zero zegarów w bazie i zero dodatkowego JavaScriptu na stronie.

- **CSP generowana z konfiguracji:** polityka Content-Security-Policy powstaje z ustawień serwisu — własne skrypty Wickera wchodzą jako hashe `sha256` (bez `'unsafe-inline'`), a domeny zewnętrznych dostawców tylko wtedy, gdy realnie ich używasz. Gotowy nagłówek trafia do `csp-header.txt` paczki eksportu.
- **Bezpieczeństwo warstwowe:** sesje `httpOnly`, ogranicznik prób logowania (rate limiting), pełny zestaw nagłówków bezpieczeństwa HTTP (HSTS, Permissions-Policy, X-Content-Type-Options, Referrer-Policy), deterministyczne białe listy protokołów i znaczników HTML (`safe-url`, `safe-text`, `safe-scripts`), skaner skryptów śledzących, ochrona przed SSRF oraz podpis `HMAC-SHA256` w webhooku powiadomień, a także kontrola dostępu RBAC (`admin` / `redaktor` / `autor` / `obserwator`).
- **Multi-site:** jedna instalacja prowadzi wiele serwisów — treści i uprawnienia należą do konkretnego serwisu, role użytkowników ustawia się per serwis, a izolacja danych działa w warstwie kwerend (ochrona przed IDOR między serwisami).
- **RODO od podstaw:** wbudowany moduł zgód na cookies (Google Consent Mode v2) — skrypty analityczne pozostają uśpione do czasu zgody odwiedzającego, a zewnętrzne widżety (mapy, systemy rezerwacji) ładują się dopiero po akceptacji.

## Zobacz na żywo

- **Środowisko dla działów IT i bezpieczeństwa:** [it-demo.wickerwork.pl](https://it-demo.wickerwork.pl) — konta demonstracyjne ról RBAC, historia zmian z przywracaniem, poligon skanera skryptów (instancja resetuje się do czystego stanu co 3 godziny).
- **Pełne demo produktowe dla firm:** [demo.wickerwork.pl](https://demo.wickerwork.pl/admin/logowanie) (panel: login `demo`, hasło `demo1234`).
- **Strona produktu, architektura i kontakt:** [wickerwork.pl](https://wickerwork.pl) oraz [wickerwork.pl/dla-it](https://wickerwork.pl/dla-it).

## Chcesz uruchomić Wickera u siebie?

Napisz przez formularz na [wickerwork.pl](https://wickerwork.pl). Wdrożenie obejmuje skonfigurowaną instancję, strukturę pod Twoje treści oraz przekazanie sterów — po uruchomieniu prowadzisz stronę samodzielnie z polskiego panelu, bez wiedzy technicznej.

## Licencja
Pliki wdrożeniowe w tym repozytorium udostępniono na licencji MIT (patrz plik `LICENSE`). Nazwa **Wicker CMS**, kod źródłowy produktu oraz jego dokumentacja wewnętrzna pozostają wyłączną własnością autora.
