trigger BookingTrigger on Booking__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore) {
        BookingTriggerHandler.handleBefore(Trigger.new, Trigger.oldMap);
    } else {
        BookingTriggerHandler.handleAfter(Trigger.new, Trigger.oldMap);
    }
}
