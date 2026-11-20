# Application architecture

Sakani starts with an empty local database. Android SQLite owns rental records. GetStorage owns language and appearance. Android secure storage owns the PIN verifier.

| Layer | Responsibility |
|---|---|
| Domain | Immutable entities and repository interfaces for apartments, tenants, contracts, payments and preferences. |
| Data | Each feature maps SQLite rows into domain entities. Repository implementations delegate persistence to local sources. RentalStore owns transactions, expiry and schema creation. |
| Presentation | Route-scoped controllers load data and coordinate mutations. Screens bind reactive state, collect validated input and present translated feedback. |
| Composition | InitialBinding installs repository factories and the catalog facade. Each named route creates its controller on demand. |

RentalCatalog builds display snapshots from the four repositories for cross-feature labels and billing. Shared list, detail and form widgets reuse this representation. Save operations await the transaction and reload before reporting success. Dashboard totals use a dedicated aggregate query. The five tabs are named routes with one active tab at a time.

## Startup and session

StorageService initializes through Get.putAsync. SQLite opens before repositories are registered. SessionService reads the secure verifier and starts locked if one exists. SplashController.onReady chooses the next route. PinGuard checks the in-memory session on protected routes. Unlocking does not persist beyond process restart.

A random 16-byte salt and a PBKDF2-HMAC-SHA256 verifier with 120,000 iterations are kept in flutter_secure_storage. The PIN protects the app interface. Device security, filesystem access and the strength of the chosen PIN affect local protection. Rental data uses ordinary SQLite. Android backup is disabled for this application.

ApiClient is a lazy GetConnect client with an optional token provider. Core operations use local repositories. Settings change through SettingsRepository. The theme worker applies changes immediately, and localization follows the saved language through Get.updateLocale.
