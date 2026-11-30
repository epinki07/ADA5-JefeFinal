# ADA5 Jefe Final

A Flutter point-of-sale app and Spring Boot API for the ADA5 integrative assignment. The app uses the product catalog to register sales in PostgreSQL, deduct stock, and display each internal receipt and the sales history.

The [November 30 handoff](docs/HANDOFF.md) lists the Hito 2 evidence, checks and outstanding device verification. The earlier [Android demo release](https://github.com/epinki07/ADA5-JefeFinal/releases/tag/demo-android-v0.2.0) includes a video, the emulator APK, the Spring Boot JAR, and the evidence package.

## Layout

- `app/`: Flutter app with Rive login, Firebase Authentication, catalog, sales, and receipts.
- `backend/`: Spring Boot catalog, purchase, and sales endpoints.
- `docs/`: source inventory, [phase plan](docs/PHASE_PLAN.md), phase logs, rubric trace, and decisions.
- [Delivery checklist](docs/DELIVERY_CHECKLIST.md): evidence, Git dates, external setup, and Teams draft.
- [Deployment guide](docs/DEPLOYMENT.md) for the protected API, Cloudflare, and iOS builds.
- [Handoff notes](docs/HANDOFF.md) for mobile delivery, current verification and remaining actions.
- `CHANGELOG.md`: English record of each integration change.

## Current implementation

The Flutter app includes Firebase authentication, product browsing and editing, and network retry. Spring Boot exposes the product API and runs against PostgreSQL for assignment demonstrations. See the [rubric trace](docs/RUBRIC_TRACE.md) for verification and remaining work.

## Sales demonstration

1. Start PostgreSQL, the Spring Boot API, Firebase Auth Emulator, and Android using the [local demonstration guide](app/README.md#android-demonstration-with-local-firebase).
2. Sign in, open **Ventas**, and choose **Nueva venta**. Select product quantities and a payment method, then register the sale.
3. The app shows the folio, line items, and total in MXN. Open the same receipt from sales history or use `GET /sales/{id}` in [local Swagger](http://localhost:8090/swagger-ui.html).

The API verifies current price and stock when it records a sale, saves the receipt and stock change in one transaction, and handles retries using the original request ID. Product names and prices are preserved on saved receipts. The receipt is an internal sales document. Payment processing and CFDI stamping require separate integrations.

Follow the [full development plan](docs/PHASE_PLAN.md). Each implemented phase gets a log based on [the template](docs/PHASE_LOG_TEMPLATE.md), including source movement, tests, failures, and the exit gate.

## Local setup

1. For real Firebase authentication, follow the [Android configuration guide](app/README.md#android-with-a-firebase-project). For the self-contained demo, use Firebase Auth Emulator instead.
2. From `backend/`, run `./gradlew bootRun`; the checked-in default configuration uses H2 on port 8090 for local development.
3. Run `flutter pub get` and the matching Flutter command in the Android configuration or emulator guide. Set `API_BASE_URL` for a physical phone.

For PostgreSQL, create a database and provide `DB_URL`, `DB_USER`, and `DB_PASSWORD` as local environment variables. From `backend/`, run `./gradlew bootRun --args=--spring.profiles.active=postgres`. After JPA creates the schema, apply `backend/sql/seed-postgres.sql` with `psql`; it adds ten market products without duplicating them on a second run. Keep database credentials outside Git.

Apply `backend/sql/catalog-images-postgres.sql` after the seed to display the included product images. It fills missing image URLs without overwriting URLs already assigned by the owner. To use a public Supabase bucket instead, follow the [product image setup](docs/PRODUCT_IMAGES.md).

The assistant calls an inference API with the current PostgreSQL catalog. Set `GEMINI_API_KEY` on Spring Boot for Gemini or use the verified local model below. The app keeps each question and answer on screen. Use an authorized operator account with the production API.

### Run the assistant without a cloud key

1. Download the [Gemma 3 1B instruction model (Q4_K_M)](https://huggingface.co/ggml-org/gemma-3-1b-it-GGUF) and a [llama.cpp release](https://github.com/ggml-org/llama.cpp/releases) for the demonstration computer.
2. Run `llama-server -m /path/to/gemma-3-1b-it-Q4_K_M.gguf --host 127.0.0.1 --port 8091 -c 4096 -np 1 --alias ada5-gemma`.
3. Start Spring Boot with the PostgreSQL variables described above and `ASSISTANT_PROVIDER=local`. Apply `backend/sql/seed-postgres.sql` and `backend/sql/catalog-images-supabase.sql` to the demonstration database.
4. Open **Asistente de compras** on the phone and ask for the cheapest bakery item or for three items below a budget. Spring Boot fetches current inventory for every question. Only Spring Boot connects to the model.

See [the final verification log](docs/phase-logs/13-final-acceptance.md) for results.

## Ownership

The Git author identity is inherited from the owner's local Git configuration. This repository does not add a collaborator or bot account.
