# BuildBook Backend API

Node.js + Express + Prisma ORM backend for BuildBook, configured for Neon PostgreSQL and Railway deployment.

## 1. Environment Setup

Copy `backend/.env.example` to `backend/.env` and fill in your values:

```bash
cp .env.example .env
```

Put your **Neon pooled PostgreSQL connection string** (with `sslmode=require`) in `backend/.env`:

```env
PORT=4000
NODE_ENV=development
DATABASE_URL="postgresql://USER:PASSWORD@HOST-pooler.REGION.aws.neon.tech/neondb?sslmode=require"
JWT_SECRET="replace-with-a-long-random-64-char-secret"
JWT_EXPIRES_IN="30d"
CORS_ORIGIN="*"
```

> **Note:** Never commit `backend/.env` to git. It is already listed in `.gitignore`.

## 2. Database Migration & Seed (Local or Against Neon)

Run from inside `backend/`:

```bash
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run prisma:seed
```

Default seeded owner login (override via `SEED_OWNER_*` env vars if desired):
- **Phone / Username:** `9876543210` or `owner`
- **PIN:** `1234`

Sample data seeded: 3 sites, 6 workers, 7+ days of attendance, client payments, worker payments, and material expenses.

## 3. Run Locally

```bash
npm run dev
```

Health check:
- `GET http://localhost:4000/health`
- `GET http://localhost:4000/api/health`

Run automated tests:
```bash
npm test
```

## 4. Deploy to Railway

`backend/railway.json` and `postinstall` (`prisma generate`) are preconfigured for Railway.

Create a new **Service** on Railway from your GitHub repo (or via Railway CLI):
- **Root Directory:** `backend`
- **Build Command:** `npm install && npx prisma generate` (configured in `railway.json`)
- **Start Command:** `npx prisma migrate deploy && npm start` (configured in `railway.json`)
- **Health Check Path:** `/health`
- **Variables** (in Railway Service -> **Variables**):
  - `NODE_ENV` = `production`
  - `DATABASE_URL` = your Neon pooled connection string (`...?sslmode=require`)
  - `JWT_SECRET` = strong random secret (e.g., `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`)
  - `JWT_EXPIRES_IN` = `30d`
  - `CORS_ORIGIN` = `*`
- Under **Settings -> Networking**, click **Generate Domain** to get your `https://<your-service>.up.railway.app` URL.

*(Note: Railway automatically injects `PORT` at runtime, so do not hardcode `PORT` in Railway Variables unless required.)*

To seed your Neon database once (from your local machine with `.env` pointing to Neon):
```bash
cd backend
npm run prisma:seed
```

## 5. API Endpoints (All under `/api`)

- `GET /health` & `GET /api/health` (public)
- `POST /api/auth/login` (public) — `{ identifier, pin }` (or `{ phone, pin }` / `{ username, pin }`)
- `GET /api/auth/me` (JWT)
- `POST /api/auth/change-pin` (JWT)
- `GET/POST /api/sites`, `GET/PUT/PATCH/DELETE /api/sites/:id`, `GET /api/sites/:id/summary`
- `GET/POST /api/client-payments`, `GET/PUT/PATCH/DELETE /api/client-payments/:id`
- `GET/POST /api/workers`, `GET/PUT/PATCH/DELETE /api/workers/:id`, `GET /api/workers/:id/statement?month=YYYY-MM`
- `POST /api/attendance/bulk`, `GET /api/attendance?date=&siteId=`, `DELETE /api/attendance/:id`
- `GET/POST /api/worker-payments`, `GET/PUT/PATCH/DELETE /api/worker-payments/:id`
- `GET/POST /api/expenses`, `GET/PUT/PATCH/DELETE /api/expenses/:id`
- `GET /api/dashboard`
- `GET /api/reports/profit?from=&to=`
