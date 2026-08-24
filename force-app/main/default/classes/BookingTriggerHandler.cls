public with sharing class BookingTriggerHandler {

    public static void handleBefore(
        List<Booking__c> newBookings,
        Map<Id, Booking__c> oldMap
    ) {
        List<Booking__c> beingConfirmed = getBeingConfirmed(newBookings, oldMap);
        if (!beingConfirmed.isEmpty()) {
            validateSeatAvailability(beingConfirmed);
        }
    }

    public static void handleAfter(
        List<Booking__c> newBookings,
        Map<Id, Booking__c> oldMap
    ) {
        List<Booking__c> beingConfirmed = getBeingConfirmed(newBookings, oldMap);
        if (!beingConfirmed.isEmpty()) {
            decrementSeats(beingConfirmed);
        }
    }

    private static List<Booking__c> getBeingConfirmed(
        List<Booking__c> newBookings,
        Map<Id, Booking__c> oldMap
    ) {
        List<Booking__c> result = new List<Booking__c>();
        for (Booking__c b : newBookings) {
            if (b.Status__c != 'Confirmed') continue;
            String oldStatus = (oldMap != null && oldMap.containsKey(b.Id))
                ? oldMap.get(b.Id).Status__c
                : null;
            if (oldStatus != 'Confirmed') {
                result.add(b);
            }
        }
        return result;
    }

    private static void validateSeatAvailability(List<Booking__c> bookings) {
        Set<Id> screeningIds = new Set<Id>();
        for (Booking__c b : bookings) {
            screeningIds.add(b.Screening__c);
        }

        Map<Id, Screening__c> screenings = new Map<Id, Screening__c>([
            SELECT Id, Available_Seats__c
            FROM Screening__c
            WHERE Id IN :screeningIds
        ]);

        for (Booking__c b : bookings) {
            Screening__c scr = screenings.get(b.Screening__c);
            if (scr == null) continue;
            if (b.Seats_Booked__c > scr.Available_Seats__c) {
                b.addError(
                    'Not enough seats available. Requested: ' + (Integer) b.Seats_Booked__c +
                    ', Available: ' + (Integer) scr.Available_Seats__c
                );
            }
        }
    }

    private static void decrementSeats(List<Booking__c> bookings) {
        Map<Id, Decimal> seatsToDeduct = new Map<Id, Decimal>();
        for (Booking__c b : bookings) {
            Decimal current = seatsToDeduct.containsKey(b.Screening__c)
                ? seatsToDeduct.get(b.Screening__c) : 0;
            seatsToDeduct.put(b.Screening__c, current + b.Seats_Booked__c);
        }

        List<Screening__c> toUpdate = [
            SELECT Id, Available_Seats__c, Status__c
            FROM Screening__c
            WHERE Id IN :seatsToDeduct.keySet()
        ];

        for (Screening__c scr : toUpdate) {
            scr.Available_Seats__c -= seatsToDeduct.get(scr.Id);
            if (scr.Available_Seats__c <= 0) {
                scr.Available_Seats__c = 0;
                scr.Status__c = 'Full';
            }
        }

        update toUpdate;
    }
}
