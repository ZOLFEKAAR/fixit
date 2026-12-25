# FixIt Architecture, Step 2: Data Model

**Status:** approved  
**Based on:** Requirements v1.0 and approved Step 1

## 1. Conventions

- **PK** primary key, **FK** foreign key, **UQ** unique, **?** may be empty.
- `User`, `Booking`, `BookingPhoto` and `TechnicianDocument` use UUID keys, which are hard to guess. Other tables use numeric keys. Permission checks still apply to all of them.
- Every table has `created_at`; editable tables also have `updated_at`. Times are UTC.
- Money is `decimal(12,2)` in new Syrian pounds.
- Records referenced by bookings are deactivated, never deleted (FKs are protected).

## 2. Entity diagram

```mermaid
erDiagram
    User ||--o| TechnicianProfile : has
    User ||--o{ EmailCode : receives
    User ||--o{ Address : saves
    User ||--o{ Booking : requests
    User ||--o{ Notification : receives
    User ||--o{ DeviceToken : registers
    User ||--o{ AuditLog : performs
    Governorate ||--o{ District : contains
    District ||--o{ Address : locates
    District ||--o{ Booking : locates
    ServiceCategory ||--o{ Service : groups
    Service ||--o{ Booking : "is booked as"
    TechnicianProfile ||--o{ TechnicianDocument : uploads
    TechnicianProfile }o--o{ Service : offers
    TechnicianProfile }o--o{ District : covers
    TechnicianProfile |o--o{ Booking : "is assigned"
    Booking ||--o{ BookingStatusHistory : records
    Booking ||--o{ BookingPhoto : has
    Booking ||--o{ ExtraCharge : has
    Booking ||--o{ CancellationRequest : has
    Booking ||--o{ BookingExclusion : excludes
    Booking ||--o| Dispute : has
    Booking ||--o| Rating : has
```

`PlatformSetting` stands alone.

## 3. Accounts and locations

### User
| Field | Notes |
|---|---|
| id | PK, UUID |
| email | UQ, ignoring letter case |
| password | Django salted hash |
| full_name | |
| phone? | UQ when present; normalised to `+963…` form |
| role | `customer`, `technician`, `admin`; not changeable through the API |
| status | `active`, `suspended`, `deleted` |
| language? | `ar`, `en`; empty until known |
| avatar? | private file |
| email_verified_at?, deletion_requested_at?, anonymized_at? | |

### EmailCode
`user` FK, `purpose` (`verify`, `reset`), `code_hash`, `expires_at`, `used_at?`, `attempts`. Only the hash is stored.

Refresh token blacklist tables come from `simplejwt`.

### Governorate and District
| Table | Fields | Constraints |
|---|---|---|
| Governorate | code, name_ar, name_en, is_active | code UQ; each name UQ |
| District | governorate FK, name_ar, name_en, is_active | (governorate, name_ar) UQ; (governorate, name_en) UQ |

Damascus neighborhoods are stored as districts.

### Address
`customer` FK, `label`, `district` FK, `street`, `landmark?`, `latitude`, `longitude`.  
Check: latitude between -90 and 90, longitude between -180 and 180.

## 4. Catalog and technicians

| Table | Fields |
|---|---|
| ServiceCategory | name_ar, name_en, sort_order, is_active |
| Service | category FK, name_ar, name_en, description_ar, description_en, base_price, duration_minutes, is_active |

Checks: `base_price >= 0`, `duration_minutes > 0`. Names are UQ within their parent.

### TechnicianProfile
| Field | Notes |
|---|---|
| user | FK, UQ (one profile per technician) |
| approval_status | `incomplete`, `submitted`, `approved`, `rejected` |
| rejection_reason?, reviewed_by?, reviewed_at? | |
| is_available | default false |
| license_number? | optional, see risk R4 |
| rating_avg?, rating_count | stored summary, recalculated on rating changes |

**Suspension** is stored only on `User.status`, so two fields can never disagree. The Admin screen shows it as "Suspended".

| Table | Fields | Constraints |
|---|---|---|
| TechnicianDocument | technician FK, type (`national_id`, `skill_proof`), file | |
| TechnicianService | technician FK, service FK | pair UQ |
| TechnicianDistrict | technician FK, district FK | pair UQ |

"Select whole governorate" adds one row per district. Districts added later are not selected automatically.

## 5. Bookings

### Booking
| Group | Fields |
|---|---|
| Identity | id (UUID), reference (short, UQ), idempotency_key, request_hash |
| Parties | customer FK, technician FK? |
| Request | service FK, description, type (`immediate`, `scheduled`), requested_start |
| Address copy | district FK, street, landmark?, latitude, longitude, contact_phone |
| State | status, planned_start?, planned_end?, expires_at, alert_due_at, alerted_at? |
| Price copy | base_price, duration_minutes, final_total?, commission_rate |
| Money | cash_collected?, cash_recorded_at?, commission_amount?, settled_at?, settled_by? |
| Ending | completed_at?, cancelled_at?, cancelled_by?, cancel_reason?, cancel_note? |

**Status:** `pending`, `accepted`, `on_the_way`, `in_progress`, `completed`, `cancelled`.

The address and price are **copies**. Editing a saved address or list price never rewrites history.

**Database constraints**

| Rule | How |
|---|---|
| Retries create one booking | UQ (customer, idempotency_key) |
| One active job per technician | UQ on technician where status is `on_the_way` or `in_progress` |
| No overlapping jobs | PostgreSQL exclusion constraint on technician and planned time range, for `accepted`, `on_the_way`, `in_progress` |
| Assigned states need a technician and plan | Check: technician, planned_start, planned_end present |
| Pending has no technician | Check |
| Completed is complete | Check: final_total, commission_amount, completed_at present |
| Valid amounts | Check: all amounts >= 0; commission_rate 0 to 100; planned_end after planned_start |

The same `idempotency_key` with a different `request_hash` is rejected.

**Calculations**
- `final_total` = base price + approved extra charges.
- `commission_amount` = final total × commission rate / 100.
- `planned_start` = requested time (scheduled) or acceptance time (immediate); end adds the duration.

### Related tables
| Table | Fields | Constraints |
|---|---|---|
| BookingStatusHistory | booking FK, from_status?, to_status, actor? (empty = system), reason? | append-only |
| BookingPhoto | booking FK, kind (`request`, `before`, `after`), file, uploaded_by, client_id | (booking, client_id) UQ; max 5 `request`; max 5 `before` + `after` combined |
| ExtraCharge | booking FK, amount, reason, status (`pending`, `approved`, `declined`, `lapsed`), decided_at? | amount > 0; one `pending` per booking |
| CancellationRequest | booking FK, reason, status (`pending`, `approved`, `rejected`, `closed`), decided_by?, decided_at? | one `pending` per booking |
| BookingExclusion | booking FK, technician FK | pair UQ; stops re-offering to a technician who released it |
| Dispute | booking FK, description, status (`open`, `resolved`), outcome?, resolution_note?, corrected_amount?, resolved_by?, resolved_at? | booking UQ |
| Rating | booking FK, stars, comment?, is_hidden, hidden_reason?, hidden_by? | booking UQ; stars 1 to 5 |

**Dispute outcome:** `customer_favor`, `technician_favor`, `settled`. A resolved dispute must have an outcome and note.

A corrected amount is stored on the dispute; `final_total` keeps the original. Unsettled commission is recalculated from the corrected amount. If already settled, the difference is handled outside the app and noted.

Photo limits, the 48-hour window and allowed status changes are enforced in the service layer while the booking row is locked. Pending extra charges become `lapsed` when the job ends.

There is no "offer" table: eligible jobs are found by query, so offers cannot go stale.

## 6. Support tables

| Table | Fields |
|---|---|
| Notification | recipient FK, type, params (JSON), booking FK?, read_at? |
| DeviceToken | user FK, token (UQ), platform |
| AuditLog | actor FK, action, target_type, target_id, details (JSON); append-only, no personal details |
| PlatformSetting | commission_rate; a single row |

## 7. Indexes

Unique constraints and foreign keys are already indexed. These match the main queries:

| Table | Index | Serves |
|---|---|---|
| Booking | (district, service) where `pending` | Job offers |
| Booking | (customer, created_at desc) | Customer history |
| Booking | (technician, status, planned_start) | Technician jobs |
| Booking | (status, created_at desc) | Admin list |
| Booking | (alert_due_at) where `pending` and not alerted | Alert command |
| Booking | (expires_at) where `pending` | Expiry command |
| Booking | (technician) where `completed` and unsettled | Commission owed |
| TechnicianDistrict | (district, technician) | Eligibility and notifying |
| TechnicianService | (service, technician) | Eligibility and notifying |
| Notification | (recipient, created_at desc) | Inbox |
| Notification | (recipient) where unread | Badge count |
| Dispute | (created_at) where `open` | Admin queue |

## 8. Account deletion

Blocked while a booking is open, a dispute is open or commission is unpaid. Otherwise:

- Name, email, phone, password and avatar are replaced or cleared; status becomes `deleted`.
- Saved addresses, device tokens, email codes, notifications and ID documents are removed, including files.
- On that customer's bookings, street, landmark, map pin, contact phone, description and photos are cleared. District, service, dates and amounts remain.
- Free text in ratings and disputes is cleared; scores and outcomes remain.

Because of this, those booking fields allow empty values only for anonymized records. Data retention law (risk R3) may require a different policy before a real launch.

## 9. Rules added in this step (please confirm)

| # | Gap | Proposal |
|---|---|---|
| N1 | "Expire at start time" would expire an immediate booking instantly | Immediate bookings expire 2 hours after creation |
| N2 | A scheduled job starting soon could expire before its 2-hour alert | Alert at the earlier of creation + 2 h, or start - 30 min (never before creation). Immediate stays at 15 min |
| N3 | A released job may already be past its expiry | On release, restart expiry and alert timers; scheduled jobs keep the later of their start or now + 2 h |
| N4 | A technician has no status before uploading documents | Added `incomplete` |
| N5 | Deletion could leave personal data inside bookings | Clear it as described in section 8 |
