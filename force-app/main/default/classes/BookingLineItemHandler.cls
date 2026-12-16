public class BookingLineItemHandler {

    public static void validateDoubleBooking(List<Booking_Line_Item__c> records) {

        Set<Id> equipmentIds = new Set<Id>();
        Set<Id> bookingIds = new Set<Id>();

        Set<String> statuses = new Set<String>{'Pending Approval', 'Confirmed', 'Active'};

        for (Booking_Line_Item__c item : records) {
            if (item.Equipment__c != null){
                equipmentIds.add(item.Equipment__c);
            }    
            if (item.Rental_Booking__c != null){
              bookingIds.add(item.Rental_Booking__c);  
            } 
        }
        if (equipmentIds.isEmpty() || bookingIds.isEmpty()){
            return;
        }

        Map<Id, Rental_Booking__c> bookings = new Map<Id, Rental_Booking__c>([SELECT Id, Start_Date__c, End_Date__c, Status__c
            FROM Rental_Booking__c WHERE Id IN :bookingIds]);

        List<Booking_Line_Item__c> oldItems = [SELECT Id, Equipment__c, Rental_Booking__c,Rental_Booking__r.Start_Date__c,Rental_Booking__r.End_Date__c
            FROM Booking_Line_Item__c WHERE Equipment__c IN :equipmentIds AND Rental_Booking__r.Status__c IN :statuses];

        for (Booking_Line_Item__c item : records) {

            Rental_Booking__c b = bookings.get(item.Rental_Booking__c);

            if (item.Equipment__c == null || b == null ||b.Start_Date__c == null || b.End_Date__c == null ||!statuses.contains(b.Status__c)) 
            {
                continue;
            }
            for (Booking_Line_Item__c old : oldItems) {

                if (old.Id == item.Id ||old.Equipment__c != item.Equipment__c ||old.Rental_Booking__c == item.Rental_Booking__c) 
                {
                    continue;
                }
                Date s = old.Rental_Booking__r.Start_Date__c;
                Date e = old.Rental_Booking__r.End_Date__c;

                if (s != null && e != null && b.Start_Date__c <= e && b.End_Date__c >= s) {
                    item.addError('Equipment already booked');
                }
            }
        }

        for (Integer i = 0; i < records.size(); i++) {

            Booking_Line_Item__c a = records[i];
            Rental_Booking__c b1 = bookings.get(a.Rental_Booking__c);

            if (a.Equipment__c == null || b1 == null ||b1.Start_Date__c == null || b1.End_Date__c == null ||!statuses.contains(b1.Status__c)) 
            {
                continue;
            }
            for (Integer j = i + 1; j < records.size(); j++) {

                Booking_Line_Item__c b = records[j];
                Rental_Booking__c b2 = bookings.get(b.Rental_Booking__c);

                if (a.Equipment__c != b.Equipment__c ||a.Rental_Booking__c == b.Rental_Booking__c ||b2 == null || 
                b2.Start_Date__c == null ||b2.End_Date__c == null ||!statuses.contains(b2.Status__c)) 
                {
                    continue;
                }
                if (b1.Start_Date__c <= b2.End_Date__c && b1.End_Date__c >= b2.Start_Date__c) {
                    a.addError('Equipment already booked');
                    b.addError('Equipment already booked');
                }
            }
        }
    }
}
