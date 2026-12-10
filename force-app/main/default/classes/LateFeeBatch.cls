public class LateFeeBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Status__c, End_Date__c, Late_Fee__c
            FROM Rental_Booking__c
            WHERE Status__c = 'Overdue'
        ]);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {

        List<Rental_Booking__c> bookings = new List<Rental_Booking__c>();
        Set<Id> bookingIds = new Set<Id>();

        for (SObject record : scope) {
            Rental_Booking__c booking = (Rental_Booking__c) record;
            bookings.add(booking);
            bookingIds.add(booking.Id);
        }

        Map<Id, Decimal> dailyRates = new Map<Id, Decimal>();

        for (AggregateResult ar : [
            SELECT Rental_Booking__c bookingId, SUM(Daily_Rate__c) totalRate
            FROM Booking_Line_Item__c
            WHERE Rental_Booking__c IN :bookingIds
            GROUP BY Rental_Booking__c
        ]) {
            dailyRates.put(
                (Id) ar.get('bookingId'),
                (Decimal) ar.get('totalRate')
            );
        }

        List<Rental_Booking__c> updates = new List<Rental_Booking__c>();
        Decimal lateFeePercent = 10;

        for (Rental_Booking__c booking : bookings) {

            if (booking.End_Date__c == null) {
                continue;
            }

            Integer daysLate = booking.End_Date__c.daysBetween(Date.today());

            if (daysLate <= 0) {
                continue;
            }

            Decimal totalRate = dailyRates.containsKey(booking.Id)
                ? dailyRates.get(booking.Id) : 0;

            booking.Late_Fee__c =daysLate * totalRate * lateFeePercent / 100;

            updates.add(booking);
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }

    public void finish(Database.BatchableContext bc) {
    }
}