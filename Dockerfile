# Wicker CMS — obraz kontenera (paczka startowa, v0.101.1).
# Pełna instalacja zależności i build w obrazie: aplikacja startuje
# jako zwykły proces Node (next start), a baza SQLite żyje w wolumenie
# (patrz docker-compose.yml), więc dane przetrwają każdą aktualizację.
#
# Bezpieczeństwo obrazu: CAŁY proces budowania i działania biegnie
# jako użytkownik `node`, nie root. Wolumeny nazwane (baza, zdjęcia)
# dziedziczą własność plików z obrazu, więc działają bez doglądania
# uprawnień — a gdyby ktoś wszedł do kontenera, nie dostaje roota.
# Port na hoście publikuje wyłącznie localhost: do internetu stronę
# wystawia Twój reverse proxy (HTTPS) — patrz docker-compose.yml.
FROM node:22-alpine

# better-sqlite3 ma natywny moduł — potrzebne narzędzia budowania.
RUN apk add --no-cache python3 make g++

# /app zakłada root (jedyny krok wymagający go), od razu oddajemy
# katalog użytkownikowi node — dalej nic już nie biegnie jako root.
WORKDIR /app
RUN chown node:node /app
USER node

# Najpierw manifesty: warstwa zależności jest cache'owana,
# dopóki package.json się nie zmieni.
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

# Potem reszta kodu (to, co wykluczył .dockerignore, nie trafia do obrazu).
COPY --chown=node:node . .

# Pusta baza ze schematem — /blog renderowany przy budowaniu musi
# umieć odczytać bazę. Wolumen z docker-compose.yml zakryje ten plik
# w czasie działania; pierwsze uruchomienie inicjuje bazę ponownie
# (patrz ADMIN_SETUP.md, krok 4). Katalogi pod wolumeny tworzymy jawnie
# jako właściciel `node` — Docker przejmuje ich własność przy pierwszym
# zamontowaniu nazwanego wolumenu (dlatego bez chown w runtime).
RUN mkdir -p db public/uploads && npm run db:init && npm run build

# Entrypoint doprowadza bazę do aktualnego schematu przed startem
# (db:init — SQLite jak dotychczas, PostgreSQL po DATABASE_URL).
COPY --chown=node:node docker-entrypoint.sh docker-entrypoint.sh
RUN chmod +x docker-entrypoint.sh

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

ENTRYPOINT ["/app/docker-entrypoint.sh"]
