@IsTest
private class BookingTriggerHandlerTest {

    @TestSetup
    static void makeData() {
        Movie__c movie = new Movie__c(Name = 'Test Movie');
        insert movie;

        Screening__c scr = new Screening__c(
            Movie__c = movie.Id,
            Date_Time__c = DateTime.now().addDays(7),
            Venue__c = 'Hall 1',
            Total_Seats__c = 10,
            Available_Seats__c = 10,
            Status__c = 'Active'
        );
        insert scr;
    }

    static Screening__c getScreening() {
        return [SELECT Id, Available_Seats__c, Status__c FROM Screening__c LIMIT 1];
    }

    @IsTest
    static void confirming_booking_decrements_seats() {
        Screening__c scr = getScreening();
        Booking__c b = new Booking__c(
            Screening__c = scr.Id,
            Customer_Name__c = 'Jan Novak',
            Customer_Email__c = 'jan@test.com',
            Seats_Booked__c = 3,
            Status__c = 'Pending'
        );
        insert b;

        Test.startTest();
        b.Status__c = 'Confirmed';
        update b;
        Test.stopTest();

        Screening__c updated = getScreening();
        System.assertEquals(7, updated.Available_Seats__c, 'Available seats should be reduced by 3');
        System.assertEquals('Active', updated.Status__c);
    }

    @IsTest
    static void confirming_booking_sets_screening_to_full() {
        Screening__c scr = getScreening();
        Booking__c b = new Booking__c(
            Screening__c = scr.Id,
            Customer_Name__c = 'Jan Novak',
            Customer_Email__c = 'jan@test.com',
            Seats_Booked__c = 10,
            Status__c = 'Pending'
        );
        insert b;

        Test.startTest();
        b.Status__c = 'Confirmed';
        update b;
        Test.stopTest();

        Screening__c updated = getScreening();
        System.assertEquals(0, updated.Available_Seats__c);
        System.assertEquals('Full', updated.Status__c);
    }

    @IsTest
    static void overbooking_is_prevented() {
        Screening__c scr = getScreening();
        Booking__c b = new Booking__c(
            Screening__c = scr.Id,
            Customer_Name__c = 'Jan Novak',
            Customer_Email__c = 'jan@test.com',
            Seats_Booked__c = 99,
            Status__c = 'Pending'
        );
        insert b;

        Test.startTest();
        b.Status__c = 'Confirmed';
        try {
            update b;
            System.assert(false, 'Exception expected');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Not enough seats'),
                'Error message should mention seats'
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void confirmed_on_is_set_by_flow() {
        Screening__c scr = getScreening();
        Booking__c b = new Booking__c(
            Screening__c = scr.Id,
            Customer_Name__c = 'Jan Novak',
            Customer_Email__c = 'jan@test.com',
            Seats_Booked__c = 1,
            Status__c = 'Pending'
        );
        insert b;

        Test.startTest();
        b.Status__c = 'Confirmed';
        update b;
        Test.stopTest();

        Booking__c updated = [SELECT Confirmed_On__c FROM Booking__c WHERE Id = :b.Id];
        System.assertNotEquals(null, updated.Confirmed_On__c, 'Confirmed_On__c should be set');
    }
}
