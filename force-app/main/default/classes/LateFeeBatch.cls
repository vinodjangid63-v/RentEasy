public class LateFeeBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, End_Date__c FROM Rental_Booking__c WHERE Status__c = 'Overdue']);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {

        Set<Id> bookingIds = new Set<Id>();
        List<Rental_Booking__c> updates = new List<Rental_Booking__c>();

        for (SObject s : scope) {
            bookingIds.add(s.Id);
        }

        Map<Id, Decimal> rates = new Map<Id, Decimal>();

        for (AggregateResult ar : [SELECT Rental_Booking__c bookingId, SUM(Daily_Rate__c) total
            FROM Booking_Line_Item__c WHERE Rental_Booking__c IN :bookingIds GROUP BY Rental_Booking__c]) {
            rates.put((Id)ar.get('bookingId'), (Decimal)ar.get('total'));
        }

        for (SObject s : scope) {
            Rental_Booking__c b = (Rental_Booking__c)s;

            if (b.End_Date__c != null) {
                Integer days = b.End_Date__c.daysBetween(Date.today());

                if (days > 0) {
                    Decimal rate = rates.containsKey(b.Id) ? rates.get(b.Id) : 0;
                    b.Late_Fee__c = days * rate * 10 / 100;
                    updates.add(b);
                }
            }
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }

    public void finish(Database.BatchableContext bc) {
    }
}
