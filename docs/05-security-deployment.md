# FixIt Architecture, Step 5: Security and Deployment

**Status:** approved  
**Based on:** approved Requirements and Steps 1 to 4

## 1. Main threats

| Threat | Defence |
|---|---|
| Guessing passwords or codes | Rate limits, password validators, expiring codes with attempt limits |
| Reading another user's data | Queries filtered by owner; other people's records return 404 |
| Acting outside one's role | Deny by default; explicit permission on every endpoint |
| Stolen token | 15-minute access tokens, rotating refresh tokens, secure storage |
| Forged web requests | SameSite=Strict cookie plus CSRF token |
| Malicious uploads | Type checked from content, size limit, images re-encoded (removes location metadata), random file names |
| Injection and scripts | Django ORM, serializer validation, user text never rendered as HTML |
| Double acceptance or duplicates | Row locks, database constraints, idempotency keys |
| Fake accounts and bookings | Email verification, rate limits, suspension |

## 2. Security controls

**Sessions**
- Password reset or change revokes refresh tokens and invalidates access tokens.
- Suspension applies on the next request.
- After sign-out, an already issued access token can remain valid for up to 15 minutes.
- A reused refresh token is rejected. This does not by itself end the session created from it.
- Verification codes are stored as keyed hashes (HMAC), because short codes are easy to crack from a plain hash.

**Server**
- HTTPS only, HSTS and secure cookies; debug off outside development.
- Security headers, including a content security policy that allows only our own files and map tiles.
- The Flutter web build bundles its engine files and fonts, so that policy can stay strict.
- The built-in Django admin site is **disabled** outside development. It would bypass business rules and the audit log.
- The API process runs as a non-root user; the database is not exposed to the internet.
- The proxy passes the real client address, so rate limits cannot be fooled.

**Secrets and logs**
- Secrets live in environment variables. The repository holds only `.env.example`.
- The Android signing key stays out of Git and is backed up separately. Losing it blocks app updates.
- Logs carry a request ID, never passwords, tokens, codes, phone numbers or file contents.

**Privacy**
- Consent screen and privacy notice in both languages.
- Collect only what a feature needs; deletion follows Step 2, section 8.
- Real users are not invited until risks R2 to R4 have had local legal advice.

**Supply chain**
- Pinned versions with lock files; avoid releases only days old.
- Dependency alerts and secret scanning enabled on GitHub.

## 3. Environments

| | Development | Demo |
|---|---|---|
| Where | Directly on your Windows PC | A host chosen after testing |
| Database | PostgreSQL installed on Windows | PostgreSQL |
| Email | Printed to console | Free email service |
| Files | Local volume | Persistent volume or object storage |
| Data | Seed script | Fictional data only |

```mermaid
flowchart LR
    U[App or browser] -->|HTTPS| P[Reverse proxy]
    P -->|"/"| W[Admin web files]
    P -->|"/api/"| A[Django with Gunicorn]
    A --> D[(PostgreSQL)]
    A --> F[Private files]
    S[Scheduler: runs the command every minute] --> D
```

This gives the Admin web and API one address. In development the Flutter web server runs on a different port, so credentialed cross-origin requests are allowed **in development only**.

**Docker** is not needed for local development. A `docker-compose.yml` may be added later.

## 4. Choosing a host (later)

A candidate must pass all of these, tested before we commit:

1. Reachable from Syrian networks, if you can find a tester.
2. Managed or persistent PostgreSQL.
3. Uploaded files survive restarts.
4. Scheduled commands can run.
5. Admin web and API can share one address, with HTTPS.
6. Acceptable sleep and wake-up behaviour within a free tier.

No free option may meet all six. The fallback is running the demo locally and showing a recorded walkthrough in the README.

## 5. CI and releases

**On every pull request (GitHub Actions)**
- Backend: format and lint checks, tests against PostgreSQL, missing-migration check.
- Mobile: format check, `flutter analyze`, tests, web build.

**Release:** tag a version → build a signed Android APK → attach it to GitHub Releases. Server deployment stays manual at first.

**Database changes:** back up, migrate, then check health. Migrations are committed with the code that needs them.

## 6. Operations

- `GET /api/v1/health/` reports whether the API and database respond.
- The scheduled command records its last successful run, shown by the health check.
- Demo backups: a database dump plus uploaded files, with one restore actually tested.
- The demo Admin password is **never published**. A public Admin login would let anyone alter or wipe the demo.

## 7. Implementation roadmap

Each milestone is split into small steps with a summary after each, and ends with your review.

| # | Milestone | Done when |
|---|---|---|
| M0 | Repository, local setup, CI, project skeletons | Both apps run; CI passes |
| M1 | Auth, roles, profiles | All three roles sign in and reach their home |
| M2 | Locations and catalog | Admin manages them; customers browse in both languages |
| M3 | Technician onboarding | Apply, review, approve |
| M4 | Bookings, dispatch, lifecycle | A job runs from Pending to Completed |
| M5 | Admin bookings, cancellations, disputes | Every queue can be resolved |
| M6 | Ratings, notifications, reports, commission | All remaining requirements in scope |
| M7 | Hardening, demo deployment, README | Security checklist passes; APK released |

Tests are written inside each milestone, not saved for the end. Offline cache and Arabic/English are built in from the start.

## 8. Confirmed decisions

| # | Item |
|---|---|
| S1 | Disable Django's built-in admin outside development |
| S2 | **API addition:** the public `health/` endpoint |
| S3 | Demo Admin credentials are shared privately only |
