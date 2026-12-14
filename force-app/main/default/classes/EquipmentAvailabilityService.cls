public class EquipmentAvailabilityService {

    private static Set<String> status = new Set<String>{'Pending Approval','Confirmed','Active'};

    public static Set<Id> bookedInWarehouse(Id warehouseId, Date startDate, Date endDate) {
        Set<Id> bookedIds = new Set<Id>();

        List<Booking_Line_Item__c> items = [ SELECT Equipment__c FROM Booking_Line_Item__c WHERE Equipment__r.Warehouse__c = :warehouseId
            AND Rental_Booking__r.Status__c IN :status AND Rental_Booking__r.Start_Date__c <= :endDate AND Rental_Booking__r.End_Date__c >= :startDate
            AND Equipment__c != null ];
        
        for (Booking_Line_Item__c item : items) {
            bookedIds.add(item.Equipment__c);
        }
        return bookedIds;
    }

    public static Set<Id> bookedAmong( Set<Id> equipmentIds,Date startDate,Date endDate,Id excludeBookingId) {
        Set<Id> bookedIds = new Set<Id>();

        List<Booking_Line_Item__c> items = [ SELECT Equipment__c FROM Booking_Line_Item__c WHERE Equipment__c IN :equipmentIds
            AND Rental_Booking__c != :excludeBookingId AND Rental_Booking__r.Status__c IN :status AND Rental_Booking__r.Start_Date__c <= :endDate
            AND Rental_Booking__r.End_Date__c >= :startDate ];

        for (Booking_Line_Item__c item : items) {
            bookedIds.add(item.Equipment__c);
        }
        return bookedIds;
    }
}
