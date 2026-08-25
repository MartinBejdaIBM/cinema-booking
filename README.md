# Cinema Booking — Salesforce Implementation

## Overview
Salesforce implementation of a cinema booking management system built with Apex, LWC, and Flow.

## Data Model

| Object | Fields | Relationship |
|---|---|---|
| `Movie__c` | Name, Genre__c, Rating__c, Duration_Min__c | — |
| `Screening__c` | Date_Time__c, Venue__c, Total_Seats__c, Available_Seats__c, Status__c | Master-Detail → Movie__c |
| `Booking__c` | Customer_Name__c, Customer_Email__c, Seats_Booked__c, Status__c, Confirmed_On__c | Master-Detail → Screening__c |

## Automation — Flow

`Booking_Set_Confirmed_On` is a Record-Triggered Flow (Before Save, Update only).

- Fires only when `Status__c` changes **to** `Confirmed` (`doesRequireRecordChangedToMeetCriteria = true`)
- Sets `Confirmed_On__c` to current date/time

## Apex — Seat Availability

`BookingTrigger` → `BookingTriggerHandler`:

- **Before insert/update** — if `Status__c = Confirmed` and `Seats_Booked__c > Available_Seats__c` → `addError()`, record is blocked
- **After insert/update** — decrements `Available_Seats__c` on the Screening
- **At zero** — sets `Screening__c.Status__c = Full`
- **Cancellation** — restores seats when status changes from Confirmed to Cancelled

## Apex Tests

`BookingTriggerHandlerTest` — 5 test cases, 100% pass rate:

| Test | What it verifies |
|---|---|
| `confirmed_on_is_set_by_flow` | Flow sets Confirmed_On__c |
| `confirming_booking_decrements_seats` | Available_Seats decremented |
| `confirming_booking_sets_screening_to_full` | Screening → Full at 0 seats |
| `overbooking_is_prevented` | Error on insufficient seats |
| `testCancelledBookingRestoresSeats` | Cancellation restores seats |

## LWC — cinemaBookingDashboard

- Booking list ordered by status: **Confirmed → Pending → Cancelled**
- **Confirm** button per row — disabled for already confirmed bookings
- **View** button opens a modal detail panel
- Modal footer shows **Confirm Booking** button for Pending bookings
- Toast notifications on success/error

## Deploy

```bash
# Authenticate
sf org login web --alias moja-org

# Deploy all metadata
sf project deploy start --source-dir force-app --target-org moja-org

# Run tests
sf apex run test --class-names BookingTriggerHandlerTest --target-org moja-org --result-format human --wait 10
```

## Walkthrough

### Opening the app
1. Click the App Launcher (9 dots) → search **Cinema Booking Dashboard MB** → click to open

### Navigating objects
2. Use the Search bar at the top to find **Movies**, **Screenings**, or **Bookings**
3. Alternatively navigate directly via URL:
   - `/lightning/o/Movie__c/list`
   - `/lightning/o/Screening__c/list`
   - `/lightning/o/Booking__c/list`

### Using the dashboard
4. The **Cinema Booking Dashboard** LWC on the Home page shows all bookings sorted by status: Confirmed → Pending → Cancelled
5. Click **View** on any row to open the booking detail modal
6. Click **Confirm Booking** in the modal (or **Confirm** directly in the row) to confirm a Pending booking

### What happens on confirmation
7. The Flow automatically stamps `Confirmed_On__c` with the current date/time
8. The Apex trigger decrements `Available_Seats__c` on the linked Screening
9. When available seats reach zero, the Screening status changes to **Full**
