trigger BookingLineItemTrigger on Booking_Line_Item__c (before insert, before update) {
    BookingLineItemHandler.validateDoubleBooking(Trigger.new);
}