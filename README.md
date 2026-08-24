# Cinema Booking

Salesforce implementation of a cinema booking management system.

## Data Model
- **Movie__c** — film with Genre, Rating, Duration
- **Screening__c** — scheduled screening linked to Movie
- **Booking__c** — customer booking linked to Screening

## Automation
- Record-triggered Flow on Booking__c — sets Confirmed_On__c when Status changes to Confirmed

## Apex
- BookingTrigger + BookingTriggerHandler — validates seat availability, decrements seats on confirmation, sets Screening to Full at zero seats
- BookingTriggerHandlerTest — 4 test cases, 100% pass rate

## LWC
- cinemaBookingDashboard — booking list ordered by status, row detail panel, Confirm Booking button

## Deploy
sf org login web --alias my-org
sf project deploy start --source-dir force-app --target-org my-org
sf apex run test --target-org my-org --test-level RunLocalTests --wait 10
