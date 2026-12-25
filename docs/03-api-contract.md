# FixIt Architecture, Step 3: API Contract

**Status:** approved  
**Based on:** approved Requirements, Step 1 and Step 2

## 1. Conventions

- Base path `/api/v1/`; every path below is relative to it.
- JSON in and out; file uploads use `multipart/form-data`.
- `Authorization: Bearer <access token>` unless access is **Public**.
- Times are ISO 8601 UTC. Money is a string such as `"1500.00"` (new SYP).
- Lists take `page` and `page_size` (default 20, maximum 100) and return `{ "count", "next", "previous", "results" }`.
- Names come in both languages: `name_ar`, `name_en`.
- `Accept-Language` sets the language of emails at registration and reset.

**Access:** C = Customer, T = Technician, **T+** = approved Technician, A = Admin, Auth = any signed-in user. "Own" is always checked on the server.

### Error format

```json
{
  "error": {
    "code": "validation_error",
    "message": "Developer-facing English text",
    "fields": { "requested_start": ["in_the_past"] },
    "request_id": "a1b2c3"
  }
}
```

The app translates `code` and field codes. It never shows `message` to users.

## 2. Authentication and profile

| Method and path | Access | Body → result |
|---|---|---|
| POST `auth/register/` | Public | full_name, email, phone, password, role (`customer` or `technician`), language → 201 |
| POST `auth/verify-email/` | Public | email, code → 204 |
| POST `auth/verify-email/resend/` | Public | email → 204 |
| POST `auth/login/` | Public | email, password → access, refresh, user |
| POST `auth/refresh/` | Public | refresh → new access and refresh |
| POST `auth/logout/` | Auth | refresh, device_token? → 204 |
| POST `auth/password-reset/` | Public | email → 204, whether or not it exists |
| POST `auth/password-reset/confirm/` | Public | email, code, new_password → 204, ends all sessions |
| POST `auth/password-change/` | Auth | current_password, new_password → new tokens, ends other sessions |
| GET, PATCH `me/` | Auth | full_name, phone, language |
| PUT, DELETE `me/avatar/` | Auth | file |
| POST `me/deletion-request/` | C, T | password → 202 |
| GET, POST `me/addresses/` | C | label, district_id, street, landmark?, latitude, longitude |
| PATCH, DELETE `me/addresses/{id}/` | C own | |

**Admin web only** (refresh token in an HttpOnly, Secure, SameSite cookie):

| Method and path | Behaviour |
|---|---|
| POST `auth/web/login/` | Admins only; returns access token, sets refresh and CSRF cookies |
| POST `auth/web/refresh/` | Needs the `X-CSRFToken` header; rotates the cookie |
| POST `auth/web/logout/` | Needs the CSRF header; clears cookies |

An Admin using the tablet app uses the normal endpoints, with the 8-hour refresh lifetime.

**User object**

```json
{
  "id": "uuid", "full_name": "…", "email": "…", "phone": "+963…",
  "role": "technician", "language": "ar", "email_verified": true,
  "avatar_url": null, "approval_status": "approved"
}
```

`approval_status` appears for technicians only.

## 3. Catalog and locations

| Method and path | Access | Notes |
|---|---|---|
| GET `governorates/` | Public | Active, each with its active districts |
| GET `categories/` | Public | Active only |
| GET `services/` | Public | `category`, `search` |
| GET `services/{id}/` | Public | Includes base_price, duration_minutes |

## 4. Technician profile

| Method and path | Access | Notes |
|---|---|---|
| GET `technician/profile/` | T | Status, rejection reason, services, districts, documents, rating |
| PUT `technician/services/` | T | `service_ids` (replaces the set) |
| PUT `technician/districts/` | T | `district_ids` (replaces the set) |
| POST `technician/documents/` | T | type, file; only while `incomplete` or `rejected` |
| DELETE `technician/documents/{id}/` | T own | Same restriction |
| POST `technician/submit/` | T | → `submitted`; needs both documents, a service and a district |
| PATCH `technician/availability/` | T+ | is_available |
| GET `technician/earnings/` | T | `from`, `to`: jobs, total, commission owed |

## 5. Bookings: Customer

| Method and path | Access | Notes |
|---|---|---|
| POST `bookings/` | C | Needs `Idempotency-Key` header |
| POST `bookings/{id}/photos/` | C own, T assigned | file, kind, client_id |
| GET `bookings/` | C, T | Own or assigned; `status`, `from`, `to` |
| GET `bookings/{id}/` | C, T, A | Own, assigned or Admin |
| POST `bookings/{id}/cancel/` | C own | reason → 200 cancelled, or 202 request if on the way or in progress |
| POST `extra-charges/{id}/approve/` | C own | |
| POST `extra-charges/{id}/decline/` | C own | |
| POST `bookings/{id}/dispute/` | C own | description; within 48 h |
| POST `bookings/{id}/rating/` | C own | stars, comment? |

**Create a booking**

```json
{
  "service_id": 3,
  "description": "Kitchen sink is leaking",
  "type": "scheduled",
  "requested_start": "2027-01-10T08:00:00Z",
  "address": {
    "district_id": 12, "street": "…", "landmark": "…",
    "latitude": 33.513, "longitude": 36.292
  },
  "contact_phone": "+963…"
}
```

`requested_start` is omitted for `immediate`. A first request returns 201; a repeat with the same key returns 200 and the same booking.

**Booking detail**

```json
{
  "id": "uuid", "reference": "FX-7K2M9", "status": "accepted",
  "type": "scheduled", "requested_start": "…", "planned_start": "…",
  "service": { "id": 3, "name_ar": "…", "name_en": "…" },
  "description": "…",
  "address": { "district": {}, "street": "…", "landmark": "…",
               "latitude": 33.513, "longitude": 36.292 },
  "base_price": "1500.00", "final_total": null,
  "customer": { "full_name": "…", "phone": "+963…" },
  "technician": { "full_name": "…", "phone": "+963…",
                  "rating_avg": "4.8", "rating_count": 21 },
  "photos": [], "extra_charges": [], "history": [],
  "dispute": null, "rating": null, "cancellation_request": null,
  "allowed_actions": ["cancel"]
}
```

`allowed_actions` is computed by the server for the current user, so the app does not duplicate lifecycle rules. Commission fields are sent only to the assigned technician and Admin.

**`allowed_actions` values** (unknown values are ignored by the app)

| Role | Values |
|---|---|
| Customer | `add_photo`, `cancel`, `request_cancellation`, `approve_extra_charge`, `decline_extra_charge`, `dispute`, `rate` |
| Technician | `add_photo`, `accept`, `release`, `depart`, `start`, `propose_extra_charge`, `complete` |
| Admin | `assign`, `admin_cancel`, `override_status` |

`cancel` and `request_cancellation` both use the cancel endpoint.

`cancellation_request` is `null` or the latest request: `{ "id", "reason", "status", "created_at", "decided_at" }`.

**Privacy after a job ends:** once a booking is `completed` or `cancelled`, the technician's view omits the customer's phone, `contact_phone`, street, landmark and map pin. District remains. Customers and Admin are unaffected.

## 6. Jobs: Technician

| Method and path | Access | Notes |
|---|---|---|
| GET `jobs/offers/` | T+ | Eligible pending jobs; empty if unavailable |
| GET `jobs/offers/{id}/` | T+ eligible | Limited view |
| POST `bookings/{id}/accept/` | T+ eligible | → booking detail |
| POST `bookings/{id}/release/` | T assigned | reason; from accepted or on the way |
| POST `bookings/{id}/depart/` | T assigned | → on the way |
| POST `bookings/{id}/start/` | T assigned | → in progress |
| POST `bookings/{id}/extra-charges/` | T assigned | amount, reason |
| POST `bookings/{id}/complete/` | T assigned | cash_collected (may be `"0.00"`) |

The **offer view** holds service, description, request photos, district, type, time and base price. It has no name, phone, street, landmark or map pin. Its `allowed_actions` is `["accept"]`.

Repeating accept, depart, start or complete after it has succeeded returns 200 with the current booking.

## 7. Notifications and files

| Method and path | Access | Notes |
|---|---|---|
| GET `notifications/` | Auth | Newest first; `unread=true` |
| GET `notifications/unread-count/` | Auth | Light call for polling |
| POST `notifications/{id}/read/`, `notifications/read-all/` | Auth own | 204 |
| POST `devices/` | Auth | token, platform |
| GET `files/{kind}/{id}/` | Auth, checked | `avatar`, `document`, `booking-photo` |

**Types:** `new_offer`, `booking_accepted`, `booking_assigned`, `status_changed`, `booking_released`, `booking_cancelled`, `booking_expired`, `extra_charge_requested`, `extra_charge_decided`, `cancellation_requested`, `cancellation_decided`, `unassigned_alert`, `application_submitted`, `application_decided`, `dispute_opened`, `dispute_resolved`, `deletion_requested`.

**Health:** GET `health/` (Public) reports whether the API and database respond.

## 8. Admin (all require role A)

| Method and path | Purpose |
|---|---|
| GET `admin/technicians/`, `admin/technicians/{id}/` | `status`, `search`, `has_unpaid`; each includes `commission_owed` |
| POST `admin/technicians/{id}/approve/`, `…/reject/` | Reject needs a reason |
| GET `admin/users/`, `admin/users/{id}/` | `role`, `status`, `search` |
| POST `admin/users/{id}/suspend/`, `…/reactivate/` | Suspend needs a reason |
| POST `admin/users/{id}/delete/` | Anonymize a requested account |
| GET, POST, PATCH `admin/categories/`, `admin/services/` | Deactivate with `is_active`; no DELETE |
| GET, POST, PATCH `admin/governorates/`, `admin/districts/` | Same |
| GET `admin/bookings/`, `admin/bookings/{id}/` | `search` (reference or phone), `status`, `governorate`, `district`, `queue=unassigned`, `from`, `to` |
| GET `admin/bookings/{id}/eligible-technicians/` | For assignment |
| POST `admin/bookings/{id}/assign/` | technician_id, reason |
| POST `admin/bookings/{id}/cancel/` | reason |
| POST `admin/bookings/{id}/override-status/` | to_status, reason, cash_collected if completing |
| GET `admin/cancellation-requests/` | Queue |
| POST `admin/cancellation-requests/{id}/approve/`, `…/reject/` | note |
| GET `admin/disputes/` | Queue |
| POST `admin/disputes/{id}/resolve/` | outcome, note, corrected_amount? |
| GET `admin/ratings/` | For moderation |
| POST `admin/ratings/{id}/hide/` | reason |
| GET, PATCH `admin/settings/` | commission_rate |
| GET `admin/reports/summary/` | `from`, `to` |
| GET `admin/commissions/` | `technician`, `settled` |
| POST `admin/commissions/settle/` | booking_ids |
| GET `admin/audit-log/` | Read only |

Admin assignment still enforces approval, service, coverage and schedule conflicts. It may bypass the availability switch. Every Admin change is written to the audit log.

## 9. Error codes

| HTTP | Codes |
|---|---|
| 400 | `validation_error`, `invalid_code`, `idempotency_key_required` |
| 401 | `invalid_credentials`, `token_expired`, `token_invalid` |
| 403 | `permission_denied`, `account_suspended`, `email_not_verified`, `technician_not_approved`, `csrf_failed` |
| 404 | `not_found` (also for other people's records) |
| 409 | `email_taken`, `phone_taken`, `job_unavailable`, `schedule_conflict`, `active_job_exists`, `invalid_transition`, `pending_charge_exists`, `already_disputed`, `already_rated`, `idempotency_key_reused`, `deletion_blocked` |
| 413 / 415 | `file_too_large`, `unsupported_file_type` |
| 422 | `area_unavailable`, `dispute_window_closed`, `photo_limit_reached`, `not_eligible` |
| 429 | `rate_limited` |
| 500 | `server_error` |

`area_unavailable` means the district is inactive or unknown. If no technician currently covers it, the booking is still created and Admin is alerted, as in UC-2. To warn the customer beforehand, `GET services/{id}/?district=` returns `has_technicians`.

## 10. Limits

| Item | Proposed limit |
|---|---|
| Sign-in | 5 per minute per IP and email |
| Register, password reset, resend code | 5 per hour |
| Verification and reset codes | 15 minutes, 5 attempts |
| Images | JPEG or PNG, 2 MB after compression |
| Documents | JPEG, PNG or PDF, 5 MB |

File type is checked from the content, not the file name. Rate-limit counters use Django's database cache, so Redis is not needed.

## 11. Changes and choices to confirm

| # | Item |
|---|---|
| P1 | Photos upload one by one after the booking is created, so one failure can be retried alone. A technician may see an offer a few seconds before its photos arrive |
| P2 | **Data model addition:** `BookingPhoto.client_id`, unique per booking, so a retried upload is not duplicated |
| P3 | Account deletion is requested by the user and carried out by Admin |
| P4 | Added password change, which the requirements did not list |
