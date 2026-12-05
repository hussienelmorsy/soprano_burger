# Soprano Burger API

Small Node.js backend for products, offers, social links, and owner-only admin CRUD.

## Local Run

```powershell
cd backend
$env:OWNER_EMAIL="owner@sopranoburger.com"
$env:OWNER_PASSWORD="change-this-password"
$env:JWT_SECRET="change-this-long-random-secret"
npm start
```

API base URL:

```text
http://127.0.0.1:8080
```

Owner login:

```http
POST /api/auth/login
{
  "email": "owner@sopranoburger.com",
  "password": "change-this-password"
}
```

## Deploy

This backend can run on Render, Railway, Fly.io, or any Node.js host.

Set these environment variables in production:

```text
PORT
CORS_ORIGIN=https://your-frontend-domain.com
JWT_SECRET=<long random secret>
OWNER_EMAIL=<owner email>
OWNER_PASSWORD=<strong password>
```

The starter backend stores data in `backend/data/database.json`. For real production traffic, move the same API surface to PostgreSQL/Supabase/Firebase so data survives host restarts and supports backups.
