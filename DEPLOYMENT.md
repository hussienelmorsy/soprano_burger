# Soprano Burger Deployment

The project can be deployed as one Docker service:

- `/` serves the Flutter Web app.
- `/admin` serves the owner panel.
- `/api/*` serves the backend API.

## Required Environment Variables

```text
PORT=8080
JWT_SECRET=<long random secret>
OWNER_EMAIL=<owner email>
OWNER_PASSWORD=<strong password>
CORS_ORIGIN=*
```

For persistent JSON storage on hosts that support disks:

```text
DATA_FILE=/data/database.json
```

## Render/Railway/Fly.io

1. Create a new Web Service from this repository.
2. Choose Docker deployment.
3. Set the environment variables above.
4. Expose port `8080`.
5. Deploy.

For production beyond the first launch, move `backend/data/database.json` to a managed database such as Supabase/PostgreSQL/Firebase so product and offer changes have backups and survive redeploys.

## Local Production Preview

```powershell
flutter build web --release --dart-define=API_BASE_URL=
cd backend
$env:OWNER_EMAIL="owner@sopranoburger.com"
$env:OWNER_PASSWORD="admin12345"
$env:JWT_SECRET="local-dev-soprano-secret-change-me"
node server.mjs
```

Open:

```text
http://127.0.0.1:8080
http://127.0.0.1:8080/admin
```
