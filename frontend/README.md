# MedAidConnect Companion Mobile App (Flutter)

Flutter 3.x cross-platform companion client targeting the same Django REST + Channels WebSocket backend as the Next.js web application (`../web/`).

See the root [README.md](../README.md) for backend setup, environment configuration, and API endpoints.

## Running Locally

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/ --dart-define=RAZORPAY_KEY=rzp_test_your_key_id
```

Pass `API_BASE_URL` and `RAZORPAY_KEY` at build/run time via `--dart-define` rather than committing keys into source files.
