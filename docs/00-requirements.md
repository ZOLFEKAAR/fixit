# FixIt: Requirements Document

**Version:** 1.0 (approved)  
**Date:** 25 December 2026  
**Phase:** 2, Requirements Analysis (no database design or code)

---

## 1. Overview

FixIt connects customers in Syria with independent, Admin-approved technicians for maintenance, technical support and home services.

| Item | Decision |
|---|---|
| Client | One Flutter app (Provider), three roles |
| Backend | Django REST Framework with JWT |
| Platforms | Android and iOS; Web and tablet for Admin |
| Languages | Arabic (RTL) and English (LTR) |
| Currency | Syrian Pound (SYP) |
| Payment (v1) | Cash |
| Team and budget | Solo developer, free tiers only |

**Out of scope for v1:** online payments, SMS OTP, in-app chat, live map tracking, remote support, multiple admin levels, one account holding two roles.

**Priority key:** **M** = must have for v1, **S** = should have, **C** = could have.

---

## 2. User Roles and Permissions

- **Customer:** self-registers, books services, pays cash, rates.
- **Technician:** self-registers, must be approved before receiving jobs.
- **Admin:** created by the server owner, never through public registration.

| Action | Customer | Technician | Admin |
|---|:---:|:---:|:---:|
| Register publicly | Yes | Yes | No |
| Browse services | Yes | Yes | Yes |
| Create a booking | Yes | No | No (v1) |
| View bookings | Own | Assigned and eligible offers | All |
| Accept an offered job | No | If approved and available | No |
| Assign or reassign | No | No | Yes |
| Update job progress | No | Own assigned job | Override with reason |
| Propose an extra charge | No | Own assigned job | No |
| Approve an extra charge | Own booking | No | No |
| Cancel | Own, before On the Way | Releases own job before In Progress | Any open job, with reason |
| Open a dispute | Own, within 48 h | No (v1) | Resolves |
| Rate | Own completed job | No | Hides abusive ratings |
| Manage categories and prices | No | No | Yes |
| Approve or suspend users | No | No | Yes |
| View reports | No | Own earnings | All |

The backend enforces every row. Hiding a button in Flutter is not a permission check.

---

## 3. Functional Requirements

### 3.1 Auth and Profiles

| ID | Requirement | P |
|---|---|:---:|
| AUTH-01 | Register with name, email, phone, password and role (Customer or Technician) | M |
| AUTH-02 | Sign in with email and password; receive JWT access and refresh tokens | M |
| AUTH-03 | Refresh the access token silently; sign out if the refresh fails | M |
| AUTH-04 | Sign out revokes the refresh token and unregisters the device for push | M |
| AUTH-05 | Route to the correct home screen by the role returned by the server | M |
| AUTH-06 | Reset a forgotten password with an emailed, expiring, single-use code | M |
| AUTH-07 | Verify email at registration | S |
| AUTH-08 | View and edit own profile, photo and language | M |
| AUTH-09 | Customer saves addresses with a map pin | S |
| AUTH-10 | Request account deletion | S |
| AUTH-11 | Authentication method can be extended with phone OTP later without changing the booking modules | M |

### 3.2 Services and Categories

| ID | Requirement | P |
|---|---|:---:|
| SRV-01 | Admin creates, edits and deactivates categories and services | M |
| SRV-02 | Each service has Arabic and English name and description, base price in SYP and estimated duration | M |
| SRV-03 | Customers browse and search active services in the chosen language | M |
| SRV-04 | Deactivating a service blocks new bookings and leaves existing ones unchanged | M |
| SRV-05 | A booking keeps the price agreed at creation, even if the list price changes | M |
| SRV-06 | Service areas cover all Syrian governorates and their districts (Governorate, then District), with Arabic and English names, managed by Admin | M |

### 3.3 Bookings

| ID | Requirement | P |
|---|---|:---:|
| BKG-01 | Create a booking: service, description, up to 5 photos, address, map pin, immediate or scheduled time | M |
| BKG-02 | Offer a new booking to all eligible technicians; the first valid acceptance wins | M |
| BKG-03 | Only one technician can ever be assigned, even if several accept at the same instant | M |
| BKG-04 | Alert Admin if unaccepted after 15 minutes (immediate) or 2 hours (scheduled) | M |
| BKG-05 | Expire a booking still unaccepted at its start time | M |
| BKG-06 | Every status change records who, when and why | M |
| BKG-07 | Extra charges need the Customer's in-app approval | M |
| BKG-08 | Retrying a failed request must not create a duplicate booking | M |
| BKG-09 | Booking history with filters by status and date | M |

**Eligible technician:** approved, not suspended, marked available, offers that service, covers that area, and has no conflicting job.

#### Booking lifecycle

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Accepted: technician accepts or Admin assigns
    Pending --> Cancelled: customer, Admin or expiry
    Accepted --> OnTheWay: technician departs
    Accepted --> Pending: technician releases
    Accepted --> Cancelled: customer or Admin
    OnTheWay --> InProgress: technician starts work
    OnTheWay --> Pending: technician releases
    OnTheWay --> Cancelled: Admin only
    InProgress --> Completed: technician marks done
    InProgress --> Cancelled: Admin only
    Completed --> [*]
    Cancelled --> [*]
```

**Lifecycle rules**

- Skipping or reversing states is rejected, except the release back to Pending and an audited Admin override.
- "Expired" is Cancelled with the reason `expired`, so your status list stays unchanged.
- "Disputed" is a marker on a Completed booking, not a new status.
- Admin reassignment moves the job to Accepted under the new technician and notifies everyone involved.

### 3.4 Technicians

| ID | Requirement | P |
|---|---|:---:|
| TEC-01 | Submit ID document and proof of skill | M |
| TEC-02 | Approval states: Submitted, Approved, Rejected (with reason), Suspended | M |
| TEC-03 | Choose offered services and covered areas | M |
| TEC-04 | Toggle availability on or off | M |
| TEC-05 | See job offers without the customer's exact address or phone | M |
| TEC-06 | See exact address and phone only after assignment | M |
| TEC-07 | At most one job On the Way or In Progress; scheduled jobs must not overlap | M |
| TEC-08 | Update job status and record cash collected | M |
| TEC-09 | View job history, earnings and commission owed | S |

### 3.5 Admin Dashboard

| ID | Requirement | P |
|---|---|:---:|
| ADM-01 | Review and approve or reject technician applications | M |
| ADM-02 | Search, view, suspend and reactivate users | M |
| ADM-03 | Manage categories, services, prices and service areas | M |
| ADM-04 | View, filter, assign, reassign and cancel bookings | M |
| ADM-05 | Queue of unaccepted bookings, cancellation requests and disputes | M |
| ADM-06 | Resolve a dispute with a recorded decision | M |
| ADM-07 | Set the commission percentage; it applies to new bookings only | M |
| ADM-08 | Reports: bookings by status, completion and cancellation rates, revenue, commission | S |
| ADM-09 | Mark commission as settled | S |
| ADM-10 | Audit log of Admin actions | M |

### 3.6 Ratings and Notifications

| ID | Requirement | P |
|---|---|:---:|
| RAT-01 | One rating per completed booking: 1 to 5 stars, optional comment | M |
| RAT-02 | Technician profile shows average and count, excluding hidden ratings | M |
| RAT-03 | Admin can hide an abusive rating, with a reason | M |
| NOT-01 | Notify on: new offer, acceptance, status change, extra charge, cancellation, approval result, dispute decision | M |
| NOT-02 | In-app notification list with read and unread state; this is the reliable record | M |
| NOT-03 | Push notifications as a best-effort addition | S |
| NOT-04 | Notification text follows the recipient's language | M |
| NOT-05 | Refresh active booking screens periodically and on demand, so the app works without push | M |

NOT-03 is **S** rather than M because Firebase access from Syria is unconfirmed (risk R1).

---

## 4. Non-Functional Requirements

Targets assume under 10,000 users and 200 bookings a day.

### Performance
- 95% of normal API reads complete server processing in under 500 ms on a warm server.
- Lists are paginated (default 20 items).
- Photos are compressed on the device, target under 500 KB each.
- The app stays usable on slow and unstable mobile networks: timeouts, retry and clear loading states.

### Security
- HTTPS only.
- Passwords stored with Django's salted hashing.
- Short-lived access token; rotating, revocable refresh token.
- Mobile tokens in `flutter_secure_storage`. Web storage is weaker (risk R7).
- Role **and ownership** checks on every endpoint.
- Server-side validation of all input, including file type and size.
- Rate limits on sign-in, registration and password reset.
- ID documents and job photos are private and served only to authorised users.
- Secrets kept out of the GitHub repository; no personal data in logs or demo data.

### Scalability
- Stateless API, so more instances can be added.
- Versioned API (`/api/v1/`).
- File storage, notifications and authentication sit behind replaceable interfaces.

### Availability and reliability
- Portfolio target: best effort, no uptime guarantee on free hosting.
- A real launch target would be 99.5% with daily backups and tested restore.
- Offline: cached bookings are readable and marked with their last update time; changes need a connection.
- Cache is cleared at sign-out.

### Maintainability and usability
- `lib/core/` for shared code, with features separated by module.
- No hard-coded UI text; full RTL and LTR layouts.
- Times stored in UTC and shown in `Asia/Damascus`.
- Automated tests for permissions, lifecycle transitions and concurrent acceptance.
- API documentation and a README with setup steps.

---

## 5. Core Use Cases

### UC-1: Register and get approved

**Actor:** Technician (Customer follows steps 1 to 3), Admin  
**Goal:** Obtain an account that can receive jobs

**Steps**
1. User chooses Customer or Technician and submits details.
2. System validates the data and creates the account.
3. User verifies email and signs in.
4. Technician selects services and areas, then uploads documents.
5. Admin reviews the application and approves it.
6. Technician is notified and can switch availability on.

**Alternate and error flows**
- Email or phone already used: registration is rejected with a clear message.
- Invalid or oversized file: upload is rejected, other entries are kept.
- Verification email not received: user can resend, with a rate limit.
- Admin rejects: technician sees the reason and can resubmit.
- Suspended user: access is blocked on the next request, not only at next sign-in.

### UC-2: Create a booking

**Actor:** Customer  
**Goal:** Request a technician

**Steps**
1. Customer picks a category and service and sees the base price.
2. Adds description, photos, address and map pin.
3. Chooses "now" or a scheduled time.
4. Reviews and confirms; cash is the payment method.
5. System creates a Pending booking and offers it to eligible technicians.

**Alternate and error flows**
- Connection drops on submit: retrying does not create a duplicate.
- Photo upload fails: customer retries or removes the photo.
- Time in the past: rejected.
- Area not covered: customer is told before submitting.
- No eligible technician: booking is created and Admin is alerted at once.
- Location permission denied: customer places the pin and types the address manually.

### UC-3: Accept a job

**Actor:** Technician  
**Goal:** Take an offered job

**Steps**
1. Technician opens the offers list or a notification.
2. Reviews service, photos, approximate area, time and price.
3. Accepts.
4. System checks eligibility and that the job is still Pending.
5. Assigns the job and reveals address and phone.
6. Customer is notified with technician name, rating and phone.

**Alternate and error flows**
- Someone else accepted first: "No longer available", list refreshes.
- Customer cancelled meanwhile: same result.
- Schedule conflict or active job: acceptance is rejected with the reason.
- Nobody accepts: Admin is alerted, may assign an eligible technician, else the booking expires.
- Technician offline: acceptance is not queued; it needs a live connection.

### UC-4: Perform and complete a job

**Actor:** Technician, Customer  
**Goal:** Finish the work and settle payment

**Steps**
1. Technician sets On the Way and opens external maps.
2. On arrival, sets In Progress.
3. If needed, proposes an extra charge with amount and reason.
4. Customer approves or declines.
5. Technician marks Completed and records cash collected.
6. Customer is notified, sees the total and rates the technician.

**Alternate and error flows**
- Extra charge declined: technician finishes the original scope, or Admin cancels if the work cannot be done.
- No reply to extra charge: it counts as not approved.
- Customer absent or refuses to pay: technician contacts Admin, who records the outcome.
- Customer disagrees with completion or amount: dispute within 48 hours.
- Status update fails offline: the app shows it was not saved and asks to retry.

### UC-5: Cancel or dispute, then resolve

**Actor:** Customer or Technician, Admin  
**Goal:** End or challenge a booking fairly

**Steps (cancellation)**
1. Customer selects Cancel and gives a reason.
2. If Pending or Accepted, the system cancels immediately, free of charge.
3. Affected parties are notified.

**Steps (dispute)**
1. Customer opens a dispute on a Completed booking with a description.
2. Admin reviews the history and contacts both sides.
3. Admin records a decision; both are notified.

**Alternate and error flows**
- Customer cancels after On the Way: this becomes a request for Admin to decide. The job continues until then.
- Technician releases a job: it returns to Pending and is offered again, excluding that technician.
- Technician cannot continue after starting: Admin intervenes.
- Dispute after 48 hours, or a second dispute on the same booking: rejected.
- Cash refunds happen outside the app; the decision is only recorded.

---

## 6. Assumptions

Please correct any that are wrong. These go beyond what you have confirmed.

| # | Assumption |
|---|---|
| AS-01 | "Nearby" means matching an Admin-managed district within a governorate, not live GPS distance |
| AS-02 | Each service has an estimated duration, used to detect schedule overlaps |
| AS-03 | Amounts are in the **new** Syrian pound (1 new = 100 old) |
| AS-04 | Email verification is required before booking or applying |
| AS-05 | Commission applies to the final approved total of Completed jobs |
| AS-06 | Phone numbers are collected but not verified in v1 |
| AS-07 | One service per booking |
| AS-08 | Maps use OpenStreetMap data to avoid paid map billing; tile usage limits still apply |
| AS-09 | Demo deployment uses fictional data only |

---

## 7. Risks

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| R1 | Firebase may be blocked or unreliable from Syrian networks; reports conflict | No push | Test on a Syrian connection; in-app list and refresh work without it |
| R2 | **Data privacy:** Law No. 12 of 2024 covers consent, user rights and cross-border transfers. Hosting abroad may be restricted. Current enforcement is unverified | Legal exposure at real launch | Consent screen, data minimisation, deletion requests; local legal advice before real users |
| R3 | **Data retention:** Cybercrime Law No. 20 of 2022 reportedly requires service providers to retain user data and provide it to authorities | Conflicts with privacy goals | Legal advice; collect as little as possible |
| R4 | **Technician licensing:** not confirmed whether these trades need a craft association or other licence, or who is liable for damage or injury | Legal and safety exposure | Ask the craftsmen's union or a lawyer; optional licence field; terms of use |
| R5 | Free hosting may sleep, lose uploaded files, limit scheduled jobs or be unreachable from Syria | Late alerts, lost photos | Choose hosting in the architecture phase after testing |
| R6 | iOS device distribution and push need a paid Apple Developer account; Google Play registration has a fee | Conflicts with zero budget | Android APK via GitHub Releases; iOS on simulator only |
| R7 | Tokens in a web browser are more exposed than on mobile | Admin account theft | Short sessions, strict CORS and content security policy; decide the method in architecture |
| R8 | Without phone verification, fake accounts and bookings are possible | Wasted technician trips | Email verification, rate limits, suspension |
| R9 | Cash payments make commission hard to collect and verify | Revenue leakage | Settlement tracking and suspension rule |
| R10 | Inflation and exchange-rate movement | Stale prices | Admin edits prices; bookings keep their agreed price |
| R11 | Power and internet outages | Missed offers and updates | Offline cache, retries, Admin override |
| R12 | Solo developer with no fixed deadline | Scope creep | Build all **M** items first |

**Sources for R1 to R4**
- https://karamshaar.com/our-work/sanctions-program/syria-sanctions-monitor-issue-1/
- https://dti.eui.eu/database/page/242/
- https://anuragverma.co/worldwatch/syria/cybersecurity

---

## 8. Resolved Questions

| # | Decision |
|---|---|
| Q1 | Push and hosting are treated as unverified from inside Syria |
| Q2 | iOS runs on the simulator only in v1 |
| Q3 | Assumptions AS-01 to AS-09 are accepted |
| Q4 | All governorates are supported. Demo data: Damascus, Rif Dimashq, Aleppo, Homs and Latakia with sample districts; services: plumbing, electrical, AC, appliances, IT support |
| Q5 | No deadline; milestone-based |
| Q6 | Admin suspends for unpaid commission manually |
| Q7 | Language follows the device, falling back to Arabic |

---

## 9. Suggested First Release Order

1. Auth, roles and profiles
2. Categories and services
3. Technician application and approval
4. Booking creation, dispatch and lifecycle
5. Admin booking management and disputes
6. Ratings, notifications and reports
