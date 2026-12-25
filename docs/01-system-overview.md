# FixIt Architecture, Step 1: System Overview and Key Decisions

**Status:** approved  
**Based on:** Requirements Document v1.0

## 1. The big picture

```mermaid
flowchart LR
    subgraph Clients["One Flutter codebase"]
        M["Android / iOS<br/>Customer, Technician"]
        W["Web / Tablet<br/>Admin"]
    end
    subgraph Server["Backend"]
        API["Django REST API"]
        JOB["Scheduled command"]
        DB[("PostgreSQL")]
        FS["Private file storage"]
    end
    M -->|HTTPS + JSON| API
    W -->|HTTPS + JSON| API
    API --> DB
    API --> FS
    JOB --> DB
    API -.->|best effort| FCM["Firebase push"]
    JOB -.->|best effort| FCM
    API -.-> MAIL["Email service"]
    M -.-> OSM["OpenStreetMap tiles"]
    W -.-> OSM
```

Solid lines are essential. Dotted lines are outside services; if one fails, booking still works (email is still needed for registration and password reset).

**The server is the single source of truth.** The app displays data and requests changes. The server decides whether each change is allowed.

## 2. Backend

### 2.1 A modular monolith
One Django project, split into modules with clear responsibilities. It is one thing to run and deploy, which suits a solo developer. Microservices would add cost and complexity with no benefit at this scale.

| Django app | Owns |
|---|---|
| `accounts` | Users, roles, sign-in, password reset |
| `locations` | Governorates, districts, saved addresses |
| `catalog` | Categories and services |
| `technicians` | Applications, documents, skills, coverage, availability |
| `bookings` | Lifecycle, dispatch, extra charges, disputes, cash records |
| `ratings` | Ratings and moderation |
| `notifications` | In-app list, device tokens, push |
| `reports` | Admin reports, commission, audit log |
| `common` | Shared permissions, errors, pagination |

### 2.2 Layers inside each app

| Layer | Job |
|---|---|
| Views | Receive the request, check permission, return the response |
| Serializers | Validate input and shape output |
| Services | Business rules and transactions |
| Models | Data and database constraints |

Every booking status change goes through one service, so the lifecycle rules live in one place and are easy to test.

## 3. Flutter app

The code is organised **by feature**, with shared code in `lib/core/`.

| Layer | Job |
|---|---|
| Screens and widgets | Draw the UI |
| Providers | Hold screen state: loading, data, error |
| Repositories | Decide between network and cache |
| API client and storage | Dio, secure storage, local cache |

Screens never call Dio directly. This keeps the UI testable and lets us change the data source without rewriting screens. The detailed folder tree comes in Step 4.

## 4. Key decisions

| # | Decision | Why | Trade-off |
|---|---|---|---|
| D1 | REST under `/api/v1/` | Simple, well supported, versionable | Some screens need more than one call |
| D2 | JWT with `simplejwt`, rotating refresh tokens with a blacklist | Sessions can be revoked | Needs database storage; a lost response on a weak network may force a new sign-in |
| D3 | Role and suspension read from the database on each request | Suspension takes effect at once | One small query per request |
| D4 | Database lock when accepting a job | Only one technician can win | Simultaneous requests wait briefly |
| D5 | Unique request key on booking creation | Retries do not create duplicates | The app must generate and reuse the key |
| D6 | Polling, only on visible active screens | Easy to host | Updates can lag 15 to 30 seconds |
| D7 | Scheduled Django command, safe to run twice | No Redis or Celery | Alerts are only as punctual as the schedule |
| D8 | Save the in-app notification with the change, send push afterwards | A push failure never undoes a booking | Push may be missed |
| D9 | Private files behind a storage interface, downloaded only after a permission check | Protects ID documents and home photos | Downloads pass through the API |
| D10 | API returns stable error codes and notification types | The app translates them into Arabic or English | Every new code needs two translations |
| D11 | Catalog and locations return both `ar` and `en` names | Language switches work offline | Slightly larger responses |
| D12 | Money as exact decimals, times in UTC | No rounding drift or timezone confusion | Convert for display |
| D13 | `flutter_map` with OpenStreetMap; external app for directions | No paid map key | Public tile servers have usage limits |
| D14 | Encrypted Hive (`hive_ce`) read-only cache on mobile | Offline reading of bookings | Must be cleared at sign-out |

### D4 in plain words
Two technicians tap **Accept** at the same moment. The server locks that booking row, lets the first request assign it, then lets the second one look. The second sees it is taken and gets "No longer available". The technician's record is locked too, so one person cannot accept two overlapping jobs at once.

The server also checks expiry at the moment of acceptance, so correctness never depends on the scheduled command having run.

### Sign-in on mobile and Admin web

| | Mobile | Admin web |
|---|---|---|
| Access token (15 min) | Secure storage | Memory only |
| Refresh token | Secure storage, 30 days | HttpOnly cookie, 8 hours |
| `pref_helper.dart` | Reads and writes tokens and role | Keeps only non-secret preferences |

If several requests fail with "expired" together, the Dio interceptor performs **one** refresh and the others wait. Without this, token rotation would sign users out at random.

**Constraint this creates:** the Admin web app and the API should be served from the **same origin** (same web address). Separate free-host subdomains can make browsers block the cookie. The web build therefore needs cookie protection against forged requests (CSRF) as well.

## 5. Environments

| Environment | Setup |
|---|---|
| Development | PostgreSQL, Django and Flutter run directly on Windows. Docker Compose may be added later |
| CI | GitHub Actions: lint and tests for `backend/` and `mobile/` |
| Demo | Chosen later, after testing free hosts |

Library versions will be current stable releases, pinned when we set up the project.

## 6. Repository layout

```
fixit/
├── mobile/     Flutter app (all three roles)
├── backend/    Django project
├── docs/       Requirements and architecture
└── .github/    CI workflows
```

## 7. Risks introduced or sharpened by this design

| Risk | Response |
|---|---|
| A free host may not run scheduled commands | Make this a test when choosing the host |
| A free host may erase uploaded files on restart | Storage interface lets us switch providers |
| Same-origin requirement narrows hosting choices | Serve the web build and API behind one address |
| The Admin web build includes the same app code as mobile | Server permissions protect the data; hiding screens does not |
| Development differs from the demo server | CI runs tests on Linux against PostgreSQL |
