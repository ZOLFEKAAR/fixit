# FixIt: UI/UX Design

**Status:** approved  
**Based on:** `00-requirements.md` to `05-security-deployment.md`  
**API changes from this design:** section 9

---

## 1. Design principles

1. **The job ticket is the signature element.** A booking looks the same for all three roles: reference, service, status, progress rail, then details. It is the one distinctive component; everything around it stays quiet.
2. **One main action per screen**, fixed at the bottom on phones.
3. **Honest about the network.** The app always says whether data is live, cached, saving or unconfirmed.
4. **Plain words.** A button says what happens ("Accept job", not "Submit").
5. **Arabic first.** Layouts are drawn in RTL, then checked in LTR.

---

## 2. Visual system

### 2.1 Core colors

| Token | Hex | Use |
|---|---|---|
| `primary` | `#1E4E8C` | App bar actions, buttons, links, selected navigation |
| `primaryPressed` | `#173E70` | Pressed and hover |
| `primaryTint` | `#E3EDF9` | Selected rows, chips |
| `accent` | `#F2A33A` | The single booking or money call to action, badges, stars |
| `onAccent` | `#1A2230` | Text on amber. **Never white** (contrast is only 2.1:1) |
| `background` | `#F6F8FB` | Screen background |
| `surface` | `#FFFFFF` | Cards, sheets, fields |
| `divider` | `#D9DEE7` | Decorative lines only |
| `fieldBorder` | `#7C8696` | Input outlines |
| `textPrimary` | `#1A2230` | Main text |
| `textSecondary` | `#525C6B` | Supporting text |
| `success` | `#1B7A43` | Success messages |
| `error` | `#B3261E` | Errors, destructive actions |

Amber is never used as text color on a light background.

### 2.2 Status colors

Every status chip has an icon and a word, so color is never the only signal.

| Status | English / Arabic | Text | Background | Icon |
|---|---|---|---|---|
| pending | Pending / قيد الانتظار | `#7A4F00` | `#FFF1D6` | hourglass |
| accepted | Accepted / تم القبول | `#1E4E8C` | `#E3EDF9` | check |
| on_the_way | On the way / في الطريق | `#4B3BA8` | `#ECE9FA` | vehicle |
| in_progress | In progress / قيد التنفيذ | `#0B5F69` | `#DDF1F3` | wrench |
| completed | Completed / مكتمل | `#17663A` | `#E1F3E8` | double check |
| cancelled | Cancelled / ملغى | `#4A5261` | `#EBEEF2` | cross |
| disputed (marker) | Disputed / قيد النزاع | `#B3261E` | `#FCE8E6` | flag |

A cancelled booking with reason `expired` reads "Expired / انتهت المهلة".

### 2.3 Type scale (Cairo)

| Style | Size / weight | Use |
|---|---|---|
| Display | 28 / 700 | KPI numbers, final total |
| Title large | 22 / 700 | Screen titles |
| Title medium | 18 / 600 | Card and section titles |
| Body large | 16 / 400 | Inputs, main text |
| Body | 14 / 400 | Lists, tables |
| Label | 14 / 600 | Buttons, chips, field labels |
| Caption | 12 / 400 | Timestamps, hints |

Line height is 1.6 in Arabic and 1.4 in English. No all capitals and no added letter spacing. Layouts must survive the device text size at 130%.

### 2.4 Shape and spacing

- Spacing steps: 4, 8, 12, 16, 24, 32. Screen padding 16 on phones, 24 on wide screens.
- Radius: 8 for fields and buttons, 12 for cards, 20 on top of bottom sheets.
- Cards use a 1 px `divider` border and no shadow. Shadows only on sheets and dialogs.
- Touch targets at least 48 × 48 dp. Outlined icons, filled when selected.

---

## 3. Shared behaviour

### 3.1 RTL and LTR

| Item | Arabic (RTL) | English (LTR) |
|---|---|---|
| Back arrow, chevrons, progress rail | Point and flow right to left | Left to right |
| Bottom navigation order | First item at right | First item at left |
| Admin sidebar | Right | Left |
| Table first column | Right | Left |
| Phone, email, password, reference | Always LTR, isolated within the sentence | Same |
| Maps, logo, clock icons | Not mirrored | Same |

- Digits are always 0-9. Money: `1,500 ل.س` / `SYP 1,500`; decimals show only when not zero.
- Dates are in Damascus time: `السبت 26 كانون الأول، 14:30` / `Sat 26 Dec, 14:30`.
- Arabic uses the Levantine month names.
- Strings below are shown in English; both translations live in the ARB files.

### 3.2 Components

| Component | Description |
|---|---|
| `PrimaryButton` | Full width on phones, 52 high, spinner and disabled while sending |
| `AccentButton` | Amber; only "Book now", "Accept job", "Mark completed" |
| `DangerButton` | Red outline; cancel, suspend, reject |
| `JobTicket` | Reference, status chip, service, time, district, price; 4 px status color on the leading edge |
| `ProgressRail` | Pending → Accepted → On the way → In progress → Completed, with timestamps from history |
| `ConfirmDialog` | Title names the action; buttons repeat it ("Cancel booking" / "Keep booking") |
| `ReasonSheet` | Required reason field, then confirm |

### 3.3 States

| State | Presentation |
|---|---|
| First load | Skeleton in the shape of the content |
| Refresh | Thin bar at top; content stays |
| Empty | Icon, one sentence, one next action |
| Error without data | Message and **Retry** |
| Error with data | Keep data; snackbar with **Retry** |
| Offline, cached | Amber-tint banner: "Offline. Last updated 14:30." Actions disabled with "Connect to continue" |
| Offline, not cached | "You're offline" and **Retry** |
| Saving | Button spinner; screen stays readable |
| Result unknown (job action) | "Couldn't confirm. Check again" reloads the booking; repeating the action is safe |
| `job_unavailable` | Dialog, then return to a refreshed list |
| `invalid_transition` | "This booking has changed." Reload |
| `account_suspended` | Full screen explanation and **Sign out** |

Field errors appear under the field; the screen scrolls to the first one.

### 3.4 `allowed_actions`

Action buttons appear **only** when the server lists them. Unknown values are ignored.

| Value | Role | Control |
|---|---|---|
| `add_photo` | C, T | "Add photo" |
| `cancel` | C | "Cancel booking" |
| `request_cancellation` | C | "Request cancellation" |
| `approve_extra_charge`, `decline_extra_charge` | C | Buttons on the charge card |
| `dispute` | C | "Report a problem" |
| `rate` | C | "Rate technician" |
| `accept` | T | "Accept job" |
| `release` | T | "I can't do this job" |
| `depart` | T | "I'm on my way" |
| `start` | T | "Start work" |
| `propose_extra_charge` | T | "Add extra charge" |
| `complete` | T | "Mark completed" |
| `assign` | A | "Assign" or "Reassign" |
| `admin_cancel` | A | "Cancel booking" |
| `override_status` | A | "Override status" |

`cancel` and `request_cancellation` call the same endpoint; two names let the label be truthful.

### 3.5 Responsive behaviour

| Width | Customer and Technician | Admin |
|---|---|---|
| Under 600 | Single column, bottom navigation | Drawer; tables become cards |
| 600 to 1023 | Content centered, maximum 640 | Icon rail; secondary columns hidden |
| 1024 and above | Same, centered | 260 sidebar, full tables, side panel for details |

Android is the primary target: system back works everywhere, and leaving a filled form asks for confirmation.

---

## 4. Navigation map

```mermaid
flowchart TD
    S[Splash] -->|signed out| L[Sign in]
    L --> R[Sign up] --> V[Verify email]
    L --> F[Reset password]
    S -->|customer| CH[Services]
    CH --> NB[New booking] --> BD[Booking details]
    CL[My bookings] --> BD
    S -->|technician not approved| OB[Application status]
    S -->|technician approved| OF[Offers] --> OD[Offer details] --> AJ[Job details]
    MJ[My jobs] --> AJ
    S -->|admin| DB[Dashboard] --> AB[Bookings] --> ABD[Booking panel]
    DB --> TE[Technicians]
    DB --> QU[Queues]
```

Bottom navigation: **Customer:** Services, My bookings, Notifications, Profile. **Technician:** Offers, My jobs, Notifications, Profile. Earnings opens from Profile and My jobs.

---

## 5. Shared and authentication screens

### A1. Splash
- **Purpose:** restore the session. No action.
- **Layout:** logo centered on `primary`; spinner after 1 s.
- **States:** offline with a stored session opens cached screens.
- **Next:** home by role, or A2.

### A2. Sign in
- **Purpose / action:** enter the app; **Sign in**.
- **Layout:** language switch at the top trailing corner; logo; email; password with show toggle; "Forgot password?"; button; "Create account".
- **States:** generic "Email or password is incorrect"; rate limit shows a wait message; offline disables the button.
- **Next:** role home, A4, or A5.

### A3. Sign up
- **Purpose / action:** create an account; **Create account**.
- **Layout:** two large selectable cards, "I need a service" and "I'm a technician"; full name, email, phone with fixed `+963`, password with rule hints; consent checkbox with privacy link; button.
- **States:** `email_taken` and `phone_taken` under their fields; role cannot be changed later (stated under the cards).
- **Next:** A4.

### A4. Verify email
- **Purpose / action:** confirm ownership; **Verify**.
- **Layout:** masked email, 6-digit LTR code field, "Resend code" with countdown.
- **States:** wrong or expired code; "Skip for now" for both roles, with booking or applying blocked until verified.
- **Next:** A2 after sign-up, or back to the screen that required it.

### A5. Reset password
- **Purpose / action:** regain access; **Send code**, then **Set new password**.
- **Layout:** step 1 email; step 2 code and new password twice.
- **States:** always "If this email exists, we sent a code".
- **Next:** A2.

### A6. Notifications (Customer, Technician)
- **Purpose / action:** see what changed; open an item.
- **Layout:** title with "Mark all read"; rows with type icon, text, time; unread rows tinted.
- **States:** empty "No notifications yet"; cached list offline.
- **Next:** the related booking, offer or application screen.

---

## 6. Customer screens

### C1. Services (home)
- **Purpose / action:** choose a service.
- **Layout:** app bar with area selector ("Damascus, Mazzeh ▾"); search; an active-booking ticket if one exists; 2-column category grid; service rows with name, "from" price and duration.
- **Components:** area sheet with searchable Governorate then District lists, remembered on the device.
- **States:** skeleton grid; cached catalog offline; "No technicians in this area yet. You can still book and we'll try to arrange one."
- **Next:** C2 service sheet, or C4.

### C2. Service sheet
- **Purpose / action:** check before booking; **Book now** (accent).
- **Layout:** bottom sheet with name, description, base price, duration, "Extra costs need your approval", "Pay in cash".
- **Next:** C3; unverified users go to A4.

### C3. New booking
- **Purpose / action:** send a request; **Confirm booking**.
- **Layout:** one scrolling form with a fixed bottom bar (price and button).
  1. Service summary with "Change".
  2. Description (10 to 1,000 characters).
  3. Photos: horizontal tiles, up to 5, camera or gallery, remove on each.
  4. Address: saved-address chips or new; governorate, district, street, landmark; map preview opening a full-screen pin picker with "Use my location"; contact phone.
  5. Time: "Now" or "Schedule" with date and time pickers.
  6. Summary: price, cash, cancellation rule.
- **States:**
  - Inline validation; past time rejected.
  - Location permission denied: move the pin by hand. Tiles not loading: "Map is unavailable, retry", since a pin is required.
  - **Sending:** form and back button locked, "Sending your request…".
  - **Unconfirmed:** banner "We couldn't confirm your booking. Don't create it again." Fields stay locked; only **Check and retry**, which resends the same data with the same key. The draft survives closing the app.
  - A clear server rejection unlocks the form.
  - After success, photos upload one by one with progress and per-photo **Retry**. The booking is already confirmed.
- **Next:** C5 with a success message. Back with changes asks "Discard request?".

### C4. My bookings
- **Purpose / action:** find a booking; open it.
- **Layout:** tabs "Active" and "History"; status and date filter chips in History; `JobTicket` list; pull to refresh.
- **States:** empty "No bookings yet" with "Browse services"; "Approval needed" badge for a pending charge.
- **Next:** C5.

### C5. Booking details
- **Purpose / action:** track and act; the main action depends on status.
- **Layout:** app bar with reference; status chip and `ProgressRail`; extra-charge card at top when pending; technician card (name, rating, **Call**) after acceptance; details, photos, address and map; price breakdown (base, approved extras, total); history; actions at bottom.
- **Components:** cancel `ReasonSheet`; approval dialog showing amount, reason and new total; full-screen photo viewer.
- **States:** pending shows "Looking for a technician"; expired offers "Book again"; cancellation request shows "Waiting for Admin. The job continues until then."; released job returns to Pending with an explanation; refreshes every 15 s; offline shows cache and disables actions.
- **Next:** C6, C7, phone dialer.

### C6. Rate technician
- **Purpose / action:** give feedback; **Send rating**.
- **Layout:** sheet with technician name, five large stars, optional comment, "Ratings can't be edited".
- **States:** disabled until a star is chosen; `already_rated` reloads.
- **Next:** C5 showing the rating.

### C7. Report a problem
- **Purpose / action:** open a dispute; **Send report**.
- **Layout:** summary ticket, description, time left in the 48-hour window.
- **States:** `dispute_window_closed`, `already_disputed`; afterwards C5 shows "Under review", then the decision.

### C8. Profile and settings
- **Purpose / action:** manage the account.
- **Layout:** avatar, name, email; rows: Edit profile, Saved addresses, Language, Change password, Privacy, Request account deletion, Sign out.
- **Components:** language sheet (العربية / English) applying at once; deletion dialog asking for the password; sign-out confirmation saying saved offline data will be removed.
- **Next:** C9, C10, C11.

### C9. Edit profile
- **Action:** **Save changes** (name, phone, avatar). Email is read-only.

### C10. Saved addresses
- **Action:** **Add address**.
- **Layout:** cards with label, district, street; edit and delete. The form reuses the C3 address block.
- **States:** empty with add button; delete confirmation.

### C11. Change password
- **Action:** **Change password** (current, new, repeat). Success says other devices were signed out. Shared by all roles.

---

## 7. Technician screens

Sign in and sign up are A2 to A5.

### T1. Application status
- **Purpose / action:** get approved; the next missing step.

| State | Content | Main button |
|---|---|---|
| `incomplete` | Checklist: email verified, services, areas, ID, skill proof | **Submit application** (disabled until complete) |
| `submitted` | "Under review. We'll notify you." Read-only summary | **Check again** |
| `rejected` | Admin's reason, highlighted | **Fix and resubmit** |
| `approved` | "You're approved" | **See job offers** |

- **Layout:** status header, checklist rows, sign out and language in the app bar.
- **Next:** T2, T3.

### T2. Services and areas
- **Action:** **Save**.
- **Layout:** services grouped by category with checkboxes; governorates as expandable lists with "Select whole governorate"; selected count in the bottom bar.

### T3. Documents
- **Action:** **Upload** ID and skill proof.
- **Layout:** one card per type with preview, replace and remove; "Only you and Admin can see these."
- **States:** progress and retry per file; size and type errors; locked while `submitted` or `approved`.

### T4. Offers
- **Purpose / action:** find work; open an offer.
- **Layout:** app bar with availability switch ("Available" / "Not available"); offer tickets with service, district, time, base price and age. No customer details.
- **States:** unavailable: "You're not receiving offers" and **Go available**; empty: "No jobs in your areas right now"; offline: no cached offers, only **Retry**. Polls every 20 s; new items never shift a card being tapped (a "New jobs" chip loads them).
- **Next:** T5.

### T5. Offer details
- **Purpose / action:** decide; **Accept job** (accent).
- **Layout:** service, price, time, district, description, photos; lock note "Name, phone and exact address appear after you accept."
- **Components:** confirm dialog.
- **States:** `job_unavailable` returns to T4; `schedule_conflict` and `active_job_exists` explain and link to the other job.
- **Next:** T7.

### T6. My jobs
- **Purpose / action:** open a job.
- **Layout:** tabs "Current", "Scheduled", "History"; tickets; current job pinned.
- **Next:** T7, T8.

### T7. Job details
- **Purpose / action:** do the job; the next step.
- **Layout:** `ProgressRail`; customer card (name, **Call**); address, landmark, map with **Open in Maps**; description and photos; before and after photos; extra charges; price and commission; bottom button following `depart`, `start`, `complete`; "I can't do this job" in the overflow menu.
- **Components:**
  - Extra charge sheet: amount, reason, **Send for approval**.
  - Waiting card: "Waiting for customer approval".
  - Completion sheet: total, "Cash collected" (prefilled, editable, 0 allowed), warning if a charge is still pending, **Mark completed**.
  - Release `ReasonSheet`.
- **States:** booking cancelled or reassigned shows a dialog and leaves; unconfirmed update shows **Check again**; offline keeps details, address and phone readable and disables actions.
- **Next:** T6.

### T8. Earnings and commission
- **Purpose / action:** know income and amount owed; change the period.
- **Layout:** period chips (This month, Last month, Custom); three figures: jobs, total collected, **commission owed** (amber tint); completed job list with total, commission, "Settled" or "Unpaid".
- **States:** empty; note "Commission is paid to FixIt outside the app." Needs a connection.

### T9. Profile and settings
- As C8, without saved addresses, plus rating average and count, Services and areas (T2), Documents (T3, read-only once approved) and Earnings (T8).

---

## 8. Admin screens

**Shell:** sidebar with Dashboard, Bookings, Queues (count badge), Technicians, Users, Services, Areas, Ratings, Reports, Commissions, Audit log, Settings. Top bar with page title, refresh, "Updated 14:30", language. Admin data is never cached.

**Tables:** sticky header, 48 high rows, server pagination, filters above, row opens a 480 side panel. Under 600 wide, rows become cards and filters move to a sheet. Every destructive action needs a reason.

### M1. Admin sign in
- **Action:** **Sign in**. Centered 400 card, language switch. No sign-up link. Non-admins see "This web app is for administrators."

### M2. Dashboard
- **Purpose / action:** see what needs attention; open a queue.
- **Layout:** alert strip when bookings are unassigned (red, count, oldest age, **Assign now**); four queue cards (unassigned, pending applications, open disputes, cancellation requests); KPI cards for the period (bookings, completion rate, cancellation rate, revenue, commission); bookings-by-status bars; table of the 5 oldest unassigned.
- **States:** "Nothing needs attention"; each block loads and retries on its own.
- **Next:** M3, M4, M5.

### M3. Bookings
- **Purpose / action:** find and manage bookings.
- **Layout:** filters: search by reference or phone, status, governorate, district, date range, "Unassigned only". Columns: reference, service, customer, technician, district, time, status, total.
- **Side panel:** `JobTicket`, contacts, photos, history, extra charges; buttons **Assign/Reassign**, **Cancel booking**, **Override status**.
- **Components:**
  - Assign dialog: eligible technicians with name, rating, availability and jobs that day; reason; **Assign**.
  - Override dialog: allowed target status, reason, cash if completing, warning that it is audited.
- **States:** "No bookings match" with **Clear filters**; no eligible technician explains why nobody is listed; `schedule_conflict` shown in the dialog.

### M4. Queues
- **Purpose / action:** resolve items. Three tabs:

| Tab | Shows | Actions |
|---|---|---|
| Unassigned | Waiting time, expiry countdown | Assign, Cancel |
| Cancellation requests | Status, reason | Approve, Reject (with note) |
| Disputes | Description, history, photos, both phones | Resolve: outcome, note, corrected amount |

- **States:** "Queue is clear". If commission is already settled, the resolve dialog warns that the difference is handled outside the app.

### M5. Technicians
- **Purpose / action:** verify and manage.
- **Layout:** tabs Pending review, Approved, Rejected, Incomplete; search; "Unpaid commission" filter. Columns: name, phone, governorates, services, rating, **commission owed** (amber flag when above zero), status.
- **Side panel:** profile, document viewer, services, areas, job and commission history.
- **Actions:** **Approve**, **Reject** (reason), **Suspend** (reason, warns about open jobs), **Reactivate**.
- **States:** document failed to load with retry; suspended chip overrides approval status.

### M6. Users
- **Action:** search and manage accounts.
- **Layout:** role and status filters; columns name, email, phone, role, status, "Deletion requested".
- **Actions:** **Suspend**, **Reactivate**, **Delete account** (type the email to confirm; `deletion_blocked` lists why).

### M7. Services and pricing
- **Action:** **Add service**.
- **Layout:** categories list on the leading side, services table beside it. Dialog with Arabic and English names and descriptions, price, duration, active switch.
- **States:** both languages required; price change note "Existing bookings keep their price"; deactivate instead of delete. Prices are the same in every area.

### M8. Governorates and districts
- **Action:** **Add district**.
- **Layout:** governorates list, districts table for the selected one; both names, active switch.
- **States:** duplicate name error; deactivate warns that new bookings there will be blocked.

### M9. Ratings
- **Action:** **Hide** an abusive rating (reason). Table: stars, comment, customer, technician, booking, visibility.

### M10. Reports
- **Action:** pick a date range. Figures and status bars, as on the dashboard, for any period.

### M11. Commissions
- **Action:** **Mark as settled**.
- **Layout:** technician and settled filters; row checkboxes; selection bar with count and sum.
- **States:** confirmation repeats count and sum; there is no undo.

### M12. Audit log
- Read-only table: time, admin, action, target, details.

### M13. Settings
- **Action:** **Save** commission rate (0 to 100), with "Applies to new bookings only". Also language, change password, sign out.

---

## 9. API changes (approved)

These are now part of `03-api-contract.md`.

| # | Gap | Change |
|---|---|---|
| U1 | `allowed_actions` values were never listed | Adopt section 3.4; offers return `["accept"]` |
| U2 | The app cannot tell that a cancellation request is waiting | Add `cancellation_request` to booking detail |
| U3 | Admin cannot see or filter unpaid commission per technician, or search technicians | Add `commission_owed`, `has_unpaid` and `search` to the technicians list |
| U4 | Admin bookings cannot be searched by reference or phone, or filtered by governorate | Add `search` and `governorate` |
| U5 | A technician would keep seeing the customer's phone after the job ends | Omit customer phone, street, landmark and pin for technicians once completed or cancelled. Disputes go through Admin |

**Beyond your screen list**, the requirements also need Users, Queues, Ratings, Reports, Commissions and Audit log screens, so they are included (M4, M6, M9 to M12).
