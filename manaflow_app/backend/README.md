# ManaFlow Backend (Express + MySQL)

Minimal backend to support migrating local Hive data to MySQL and serving as the system of record.

## Features

- POST `/api/meals/import`: Bulk import meal records (upsert by `date + type`).
- POST `/api/meals/import-one`: Single import (upsert by `date + type`).
- Auto-creates `meals` table if it does not exist.
- MySQL via `mysql2` pool.
- CORS enabled.

## Environment Variables

Set these in your shell or a `.env` file (not committed):

- `PORT` (default `8000`)
- `MYSQL_HOST` (default `127.0.0.1`)
- `MYSQL_PORT` (default `3306`)
- `MYSQL_USER` (default `root`)
- `MYSQL_PASSWORD` (default `password`)
- `MYSQL_DATABASE` (default `manaflow`)

## Run locally (Node)

```bash
# from backend/
npm install
# optional: create a .env with your DB credentials
# echo "PORT=8000\nMYSQL_HOST=127.0.0.1\nMYSQL_PORT=3306\nMYSQL_USER=root\nMYSQL_PASSWORD=password\nMYSQL_DATABASE=manaflow" > .env
npm start
# server on http://127.0.0.1:8000
```

## Run with Docker Compose

```bash
# from backend/
docker compose up --build
# API on http://127.0.0.1:8000 ; MySQL on 127.0.0.1:3306
# DB creds from docker-compose.yml
```

## Test endpoints

```bash
# Health
curl http://127.0.0.1:8000/api/health

# Single import
curl -X POST http://127.0.0.1:8000/api/meals/import-one \
  -H 'Content-Type: application/json' \
  -d '{
    "date":"2025-09-22",
    "type":"breakfast",
    "title":"Oats",
    "is_detox":false,
    "ingredients":["oats","milk"],
    "steps":"Boil and serve."
  }'

# Bulk import
curl -X POST http://127.0.0.1:8000/api/meals/import \
  -H 'Content-Type: application/json' \
  -d '{
    "items":[
      {"date":"2025-09-21","type":"lunch","title":"Salad","is_detox":true,"ingredients":["lettuce","avocado"],"steps":"Mix."}
    ]
  }'
```

## Point Flutter app to local API

Use `--dart-define` to set `API_BASE`:

```bash
# iOS simulator is fine with localhost
flutter run --dart-define=API_BASE=http://127.0.0.1:8000/api

# Android emulator should use 10.0.2.2 for host machine
flutter run -d emulator-5554 --dart-define=API_BASE=http://10.0.2.2:8000/api
```

On physical devices, use your machine IP on the same network, e.g. `http://192.168.1.50:8000/api` and ensure firewall allows inbound connections.
