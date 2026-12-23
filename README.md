# BuildBook

Mobile app + REST API for home-renovation builders in India to track sites, client payments, daily worker attendance, worker advances/salaries, month-end settlements (with PDF & WhatsApp sharing), material expenses, and real profit — in **English, Hindi, and Marathi**.

---

## Project Structure

```text
BuildBook/
  backend/                  # Node.js + Express + Prisma ORM (Neon PostgreSQL + Railway)
    prisma/
      schema.prisma
      migrations/
      seed.js               # Sample data (1 owner, 3 sites, 6 workers, attendance, payments, expenses)
      clear-fake-data.js    # Clears sample rows while keeping the owner User row
    src/
      routes/
      controllers/
      services/
      middleware/
      utils/
    tests/
  frontend/                 # Flutter (Material 3, Riverpod, dio, go_router, fl_chart, pdf, share_plus)
    assets/
      images/               # Stitch glossy 3D action icons
      fonts/                # NotoSans & NotoSansDevanagari for multilingual PDFs
    lib/
      core/
        config/             # API URL configuration (local + Railway)
        localization/       # app_en.arb, app_hi.arb, app_mr.arb
        network/            # Dio client + JWT storage + Render cold-start auto-retry
        theme/              # Central Stitch theme tokens (colors, spacing, radii, typography)
        utils/              # Indian Rupee formatter (₹1,42,500) & date helpers
        widgets/
      features/
        auth/
        dashboard/
        sites/
        workers/
        attendance/
        expenses/
        reports/
        settings/
      routing/
```

---

## 1. Run Locally (Backend + Flutter)

### A. Backend (`backend/`)
1. Create `backend/.env` from `backend/.env.example`:
   ```powershell
   Copy-Item backend\.env.example backend\.env
   ```
2. Fill in `backend/.env`:
   - `DATABASE_URL`: Your **Neon pooled connection string** with `?sslmode=require`
   - `JWT_SECRET`: Generate a random secret with:
     ```powershell
     node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
     ```
   - `PORT=4000`
3. Install, migrate, optionally seed, and start:
   ```powershell
   cd backend
   npm install
   npx prisma generate
   npx prisma migrate dev --name init
   npm run prisma:seed      # Optional: adds 3 sites, 6 workers, sample data
   npm run dev
   ```
   *(To clear sample rows later while keeping your login `User`, run `npm run db:clear`.)*

### B. Flutter App (`frontend/`)
```powershell
cd frontend
flutter pub get
flutter gen-l10n
flutter run
```
- **Android Emulator** connects automatically to `http://10.0.2.2:4000/api`.
- **Physical phone on same Wi-Fi**: open **Settings** (gear icon on Login or Home) and set the API Server URL to `http://<YOUR_PC_LOCAL_IP>:4000/api` (or pass `--dart-define=API_BASE_URL=http://<YOUR_PC_LOCAL_IP>:4000/api`).

---

## 2. Deploy Backend to Railway & Connect the App

`backend/railway.json` is already configured for Railway (`prisma generate` during build, `npx prisma migrate deploy && npm start` on boot, `/health` health check).

1. Push your repository to GitHub (confirm `backend/.env` is **not** committed — it is in `.gitignore`).
2. In **Railway Dashboard** -> **New Project** -> **Deploy from GitHub Repo**:
   - In Service **Settings -> Source**, set **Root Directory** to `backend`.
   - In Service **Variables**, add:
     - `NODE_ENV` = `production`
     - `DATABASE_URL` = your Neon pooled connection string (`...?sslmode=require`)
     - `JWT_SECRET` = strong random 64-char hex string
     - `JWT_EXPIRES_IN` = `30d`
     - `CORS_ORIGIN` = `*`
     - *(Do not set `PORT` manually; Railway injects it automatically.)*
   - In Service **Settings -> Networking**, click **Generate Domain**.
3. Verify your live backend by opening `https://<your-service>.up.railway.app/health`.
4. **Connect the Flutter app to Railway**:
   - Inside the installed app: tap the **Settings (gear) icon** on the Login screen and enter `https://<your-service>.up.railway.app/api`.
   - Or bake it into a release build:
     ```powershell
     flutter run --dart-define=API_BASE_URL=https://<your-service>.up.railway.app/api
     ```

---

## 3. Build a Release APK for Your Phone

### Prerequisites (First-Time Android Setup)
If `flutter doctor` reports `Unable to locate Android SDK`:
1. Install **Android Studio** (which installs the Android SDK & Command-line Tools).
2. Accept licenses:
   ```powershell
   flutter doctor --android-licenses
   ```
3. Verify `flutter doctor` shows `[√] Android toolchain`.

### Option A: Quick Release APK (Install directly on your phone)
Run from `frontend/`, pointing to your live Railway URL:

```powershell
cd frontend
flutter build apk --release --dart-define=API_BASE_URL=https://<your-service>.up.railway.app/api
```

The APK is generated at:
```text
frontend/build/app/outputs/flutter-apk/app-release.apk
```

Copy `app-release.apk` to your Android phone (via USB or WhatsApp/Drive) and tap it to install (allow *"Install unknown apps"* when prompted).

*(You can also split per ABI for a smaller APK: `flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=https://<your-service>.up.railway.app/api`.)*

### Option B: Custom Release Keystore Signing (Recommended for long-term updates / Play Store)
1. Generate a keystore once:
   ```powershell
   keytool -genkey -v -keystore buildbook-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias buildbook
   ```
2. Create `frontend/android/key.properties` (already ignored in `.gitignore`):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=buildbook
   storeFile=../../buildbook-release.jks
   ```
3. Configure `signingConfigs.create("release")` in `frontend/android/app/build.gradle.kts`, then run `flutter build apk --release --dart-define=API_BASE_URL=...`.

---

## 4. Verification Commands

```powershell
# Backend unit & HTTP tests
cd backend
npm test

# Flutter static analysis & tests
cd ../frontend
flutter analyze
flutter test
```
