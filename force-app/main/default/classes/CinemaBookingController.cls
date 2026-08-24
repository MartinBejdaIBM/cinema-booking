public with sharing class CinemaBookingController {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getBookings() {
        List<Booking__c> bookings = [
            SELECT Id, Name, Customer_Name__c, Customer_Email__c,
                   Seats_Booked__c, Status__c, Confirmed_On__c,
                   Screening__c, Screening__r.Name
            FROM Booking__c
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
        bookings.sort(new BookingStatusComparator());
        return bookings;
    }

    @AuraEnabled
    public static void confirmBooking(Id bookingId) {
        Booking__c b = [
            SELECT Id, Status__c FROM Booking__c WHERE Id = :bookingId
        ];
        b.Status__c = 'Confirmed';
        update b;
    }

    private class BookingStatusComparator implements Comparator<Booking__c> {
        public Integer compare(Booking__c a, Booking__c b) {
            return statusOrder(a.Status__c) - statusOrder(b.Status__c);
        }
        private Integer statusOrder(String status) {
            if (status == 'Confirmed') return 1;
            if (status == 'Pending')   return 2;
            return 3;
        }
    }
}
