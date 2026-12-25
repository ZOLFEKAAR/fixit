# FixIt Architecture, Step 4: Flutter App

**Status:** approved  
**Based on:** approved Requirements and Steps 1 to 3

## 1. Folder tree

```
mobile/lib/
├── main.dart
├── app/                  app widget, root providers, router
├── core/
│   ├── constants/        app_colors, app_theme, spacing, durations
│   ├── network/          api_client, auth_interceptor, api_exception, endpoints
│   │   └── platform/     mobile and web session handling
│   ├── utils/            pref_helper, validators, formatters
│   ├── cache/            cache_store (encrypted hive_ce)
│   ├── polling/          polling_controller
│   └── widgets/          buttons, fields, loading, empty and error views
├── l10n/                 app_ar.arb, app_en.arb
└── features/
    ├── auth/
    ├── profile/          profile, addresses
    ├── catalog/          services, locations
    ├── bookings/         customer create, list, detail
    ├── jobs/             technician offers and active job
    ├── onboarding/       technician application
    ├── notifications/
    └── admin/            applications, users, catalog, bookings, disputes, reports
```

Each feature has the same shape:

```
feature/
├── data/        models and repository
├── providers/   screen state
├── screens/
└── widgets/
```

**Rules:** `core/` never imports from `features/`. Screens talk to providers, providers to repositories, repositories to the API and cache. Customer and Technician share the booking model and detail widgets.

## 2. Providers

| Scope | Provider | Holds |
|---|---|---|
| App | `SessionProvider` | Session state, user, role |
| App | `LocaleProvider` | Current language |
| App | `ConnectivityProvider` | Online or offline hint |
| Signed in | `UnreadCountProvider` | Notification badge |
| Screen | e.g. `BookingDetailProvider`, `OffersProvider` | Data for one screen |

- API client, storage and repositories are created once and injected with `Provider`.
- Screen providers are created with their route and disposed with it.
- Signed-in providers sit under a subtree keyed by user ID, so **sign-out destroys the previous user's state**.
- Every screen state covers loading, data, empty, error and stale (showing cache).
- Buttons come from the server's `allowed_actions` and are disabled while a request is running.
- The connectivity hint never blocks a request; a phone can show "connected" with no working internet.

### Polling

One reusable controller runs only while its screen is visible and the app is in the foreground. It never overlaps its own requests and slows down after errors.

| Screen | Interval |
|---|---|
| Active booking or job | 15 s |
| Job offers | 20 s |
| Unread count, Admin queues | 30 s |

## 3. Role-based routing (`go_router`)

The router listens to `SessionProvider` and redirects from one place.

| Session state | Destination |
|---|---|
| Restoring | Splash |
| Signed out | Sign-in and registration |
| Customer | `/customer`: Services, My bookings, Notifications, Profile |
| Technician, not approved | `/onboarding`: application status and documents |
| Technician, approved | `/technician`: Offers, My jobs, Notifications, Profile |
| Admin | `/admin`: side rail on wide screens, drawer on narrow ones |

- Opening another role's route redirects to the user's own home.
- An unverified Customer can browse, but booking opens the verification screen.
- Tapping a notification opens its record through the same guards.
- The **web build offers Admin sign-in only**.

These guards are for user experience. The server remains the security boundary.

## 4. Sign-in and token refresh

### `pref_helper.dart`
The single entry point for local session data.

| Data | Mobile | Admin web |
|---|---|---|
| Access token | Secure storage | Memory |
| Refresh token | Secure storage | HttpOnly cookie, never read by the app |
| Role and user ID | Secure storage | Memory |
| Language | Shared preferences | Shared preferences |

On start, mobile reads the stored session. Web calls `auth/web/refresh/`. Both then load `me/`; offline mobile users open cached screens with the stored role.

### Interceptor behaviour

```mermaid
flowchart TD
    A[Request returns 401 token_expired] --> B{Refresh already running?}
    B -->|Yes| W[Wait for it]
    B -->|No| R[Refresh once]
    R --> C{Result}
    W --> C
    C -->|Success| OK[Retry the original request once]
    C -->|Refresh rejected| OUT[Clear session and go to sign-in]
    C -->|Network or server error| KEEP[Keep session and show a retry message]
```

- **A weak network must never sign a user out.**
- Refresh uses a separate client without this interceptor, to avoid loops.
- File uploads rebuild their form data before retrying.
- `account_suspended` clears the session and explains why.
- Responses arriving after sign-out are ignored.
- Web requests send cookies and the CSRF header on the web auth endpoints.

## 5. Offline cache

| Cached | Not cached |
|---|---|
| Own bookings or jobs and their details | Job offers |
| Profile, addresses, notifications | Admin data |
| Catalog and locations | ID documents and private photos (not saved to disk) |

- Screens show cached data first, then refresh, with a "last updated" label when offline.
- The encryption key is in secure storage. If the cache cannot be opened, it is deleted and rebuilt.
- Sign-out clears all user data.
- **No offline writes.** Actions are never queued.

### Safe booking submission
The app saves the draft and its `Idempotency-Key` before sending. If the connection drops and the result is unknown, the draft is **locked** and retry sends exactly the same data. This reveals whether the booking exists. Editing with a new key at that point could create a duplicate.

## 6. Localization and theme

- Flutter `gen-l10n` with `app_ar.arb` and `app_en.arb`; no hard-coded UI text.
- Follows the device language, falling back to Arabic. A manual choice is saved and sent to `me/`.
- Direction-aware spacing and alignment, so RTL works without separate layouts.
- Email, phone and password fields stay left to right.
- API error codes map to translated messages, with a general fallback for unknown codes.
- Dates shown in `Asia/Damascus`; Western digits (0-9) in both languages.
- One bundled font (Cairo) covers Arabic and Latin, so it works offline.

**Theme (light only in v1):** deep blue `#1E4E8C` as primary, amber `#F2A33A` as accent, neutral backgrounds, standard green and red for status. All values live in `core/constants/`.

## 7. Main packages

| Purpose | Package |
|---|---|
| State and routing | `provider`, `go_router` |
| Network | `dio`, `connectivity_plus` |
| Storage | `flutter_secure_storage`, `hive_ce`, `shared_preferences` |
| Maps and location | `flutter_map`, `geolocator`, `url_launcher` |
| Files | `image_picker`, `file_picker`, `flutter_image_compress` |
| Other | `intl`, `uuid`, `firebase_messaging` (optional, behind an interface) |

Versions and platform support are checked at project setup.

## 8. Testing

| Level | Focus |
|---|---|
| Unit | Interceptor (concurrent 401s, network failure), repositories, providers |
| Widget | Role redirects, `allowed_actions`, Arabic and English layouts |
| Integration | Sign in, create a booking, complete a job |
