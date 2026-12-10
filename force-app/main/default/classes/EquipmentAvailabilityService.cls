public class EquipmentAvailabilityService {

    private static final Set<String> BLOCKING_STATUSES = new Set<String>{
        'Pending Approval', 'Confirmed', 'Active'
    };

    public static Set<Id> bookedInWarehouse(Id warehouseId, Date startDate, Date endDate) {
        Set<Id> result = new Set<Id>();
        for (Booking_Line_Item__c item : [
            SELECT Equipment__c
            FROM Booking_Line_Item__c
            WHERE Equipment__r.Warehouse__c = :warehouseId
            AND Rental_Booking__r.Status__c IN :BLOCKING_STATUSES
            AND Rental_Booking__r.Start_Date__c <= :endDate
            AND Rental_Booking__r.End_Date__c >= :startDate
            AND Equipment__c != null
        ]) {
            result.add(item.Equipment__c);
        }
        return result;
    }

    public static Set<Id> bookedAmong(
        Set<Id> equipmentIds, Date startDate, Date endDate, Id excludeBookingId
    ) {
        Set<Id> result = new Set<Id>();
        for (Booking_Line_Item__c item : [
            SELECT Equipment__c
            FROM Booking_Line_Item__c
            WHERE Equipment__c IN :equipmentIds
            AND Rental_Booking__c != :excludeBookingId
            AND Rental_Booking__r.Status__c IN :BLOCKING_STATUSES
            AND Rental_Booking__r.Start_Date__c <= :endDate
            AND Rental_Booking__r.End_Date__c >= :startDate
        ]) {
            result.add(item.Equipment__c);
        }
        return result;
    }
}