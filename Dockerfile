# Wicker CMS — obraz kontenera (paczka startowa, v0.78.0).
# Pełna instalacja zależności i build w obrazie: aplikacja startuje
# jako zwykły proces Node (next start), a baza SQLite żyje w wolumenie
# (patrz docker-compose.yml), więc dane przetrwają każdą aktualizację.
FROM node:22-alpine

# better-sqlite3 ma natywny moduł — potrzebne narzędzia budowania.
RUN apk add --no-cache python3 make g++

WORKDIR /app

# Najpierw manifesty: warstwa zależności jest cache'owana,
# dopóki package.json się nie zmieni.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

# Potem reszta kodu (to, co wykluczył .dockerignore, nie trafia do obrazu).
COPY . .

# Pusta baza ze schematem — /blog renderowany przy budowaniu musi
# umieć odczytać bazę. Wolumen z docker-compose.yml zakryje ten plik
# w czasie działania; pierwsze uruchomienie inicjuje bazę ponownie
# (patrz ADMIN_SETUP.md, krok 4).
RUN npm run db:push && npm run build

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

CMD ["npm", "run", "start"]
