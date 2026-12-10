public class BookingLineItemHandler {

    public static void validateDoubleBooking(List<Booking_Line_Item__c> newRecords) {

        Set<Id> equipmentIds = new Set<Id>();
        Set<Id> bookingIds = new Set<Id>();

        Set<String> activeStatuses = new Set<String>{
            'Pending Approval', 'Confirmed', 'Active'
        };

        for (Booking_Line_Item__c item : newRecords) {
            if (item.Equipment__c != null)
                equipmentIds.add(item.Equipment__c);

            if (item.Rental_Booking__c != null)
                bookingIds.add(item.Rental_Booking__c);
        }

        if (equipmentIds.isEmpty() || bookingIds.isEmpty()) return;

        Map<Id, Rental_Booking__c> newBookings =
            new Map<Id, Rental_Booking__c>([
                SELECT Id, Start_Date__c, End_Date__c, Status__c
                FROM Rental_Booking__c
                WHERE Id IN :bookingIds
            ]);

        List<Booking_Line_Item__c> existingItems = [
            SELECT Id, Equipment__c, Rental_Booking__c,
                   Rental_Booking__r.Start_Date__c,
                   Rental_Booking__r.End_Date__c,
                   Rental_Booking__r.Status__c
            FROM Booking_Line_Item__c
            WHERE Equipment__c IN :equipmentIds
            AND Rental_Booking__r.Status__c IN :activeStatuses
        ];

        // Check existing database bookings
        for (Booking_Line_Item__c newItem : newRecords) {

            if (newItem.Equipment__c == null ||
                newItem.Rental_Booking__c == null) continue;

            Rental_Booking__c newBooking =
                newBookings.get(newItem.Rental_Booking__c);

            if (newBooking == null ||
                newBooking.Start_Date__c == null ||
                newBooking.End_Date__c == null ||
                !activeStatuses.contains(newBooking.Status__c)) continue;

            for (Booking_Line_Item__c oldItem : existingItems) {

                if (oldItem.Id == newItem.Id) continue;
                if (oldItem.Equipment__c != newItem.Equipment__c) continue;
                if (oldItem.Rental_Booking__c == newItem.Rental_Booking__c) continue;

                Date oldStart = oldItem.Rental_Booking__r.Start_Date__c;
                Date oldEnd = oldItem.Rental_Booking__r.End_Date__c;

                if (oldStart == null || oldEnd == null) continue;

                if (newBooking.Start_Date__c <= oldEnd &&
                    newBooking.End_Date__c >= oldStart) {

                    newItem.addError(
                        'This equipment is already booked for overlapping dates.'
                    );
                }
            }
        }

        // Check records within the same transaction
        for (Integer i = 0; i < newRecords.size(); i++) {

            Booking_Line_Item__c item1 = newRecords[i];

            if (item1.Equipment__c == null ||
                item1.Rental_Booking__c == null) continue;

            Rental_Booking__c booking1 =
                newBookings.get(item1.Rental_Booking__c);

            if (booking1 == null ||
                booking1.Start_Date__c == null ||
                booking1.End_Date__c == null ||
                !activeStatuses.contains(booking1.Status__c)) continue;

            for (Integer j = i + 1; j < newRecords.size(); j++) {

                Booking_Line_Item__c item2 = newRecords[j];

                if (item2.Equipment__c != item1.Equipment__c) continue;
                if (item2.Rental_Booking__c == item1.Rental_Booking__c) continue;

                Rental_Booking__c booking2 =
                    newBookings.get(item2.Rental_Booking__c);

                if (booking2 == null ||
                    booking2.Start_Date__c == null ||
                    booking2.End_Date__c == null ||
                    !activeStatuses.contains(booking2.Status__c)) continue;

                if (booking1.Start_Date__c <= booking2.End_Date__c &&
                    booking1.End_Date__c >= booking2.Start_Date__c) {

                    item1.addError(
                        'This equipment is already booked for overlapping dates.'
                    );

                    item2.addError(
                        'This equipment is already booked for overlapping dates.'
                    );
                }
            }
        }
    }
}