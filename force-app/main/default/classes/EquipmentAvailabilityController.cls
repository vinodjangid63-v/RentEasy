public with sharing class EquipmentAvailabilityController {

    @AuraEnabled(cacheable=true)
    public static List<Equipment__c> getAvailable(Id warehouseId, String category, Date startDate, Date endDate) {

        if (warehouseId == null) {
            throw new AuraHandledException('Select Warehouse.');
        }

        if (startDate == null || endDate == null || startDate > endDate) {
            throw new AuraHandledException('Invalid Dates.');
        }

        Set<Id> bookedIds = EquipmentAvailabilityService.bookedInWarehouse(warehouseId, startDate, endDate);

        if (String.isBlank(category)) {

            return [ SELECT Id, Name, Asset_Tag__c, Warehouse__c,Category__c, Daily_Rate__c, Deposit_Amount__c, Status__c
                FROM Equipment__c WHERE Warehouse__c = :warehouseId AND Id NOT IN :bookedIds];
        }

        return [SELECT Id, Name, Asset_Tag__c, Warehouse__c,Category__c, Daily_Rate__c, Deposit_Amount__c, Status__c FROM Equipment__c
            WHERE Warehouse__c = :warehouseId AND Category__c = :category AND Id NOT IN :bookedIds ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Warehouse__c> getWarehouses() {
        return [ SELECT Id, Name FROM Warehouse__c ORDER BY Name];
    }

    @AuraEnabled
    public static void addEquipment(List<Id> equipmentIds, Id bookingId) {

        if (bookingId == null || equipmentIds == null || equipmentIds.isEmpty()) {
            throw new AuraHandledException('Select Equipment.');
        }

        Rental_Booking__c booking = [ SELECT Id, Start_Date__c, End_Date__c FROM Rental_Booking__c WHERE Id = :bookingId ];

        if (booking.Start_Date__c == null || booking.End_Date__c == null || booking.Start_Date__c > booking.End_Date__c) {
            throw new AuraHandledException('Invalid Booking Dates.');
        }

        Set<Id> selectedIds = new Set<Id>(equipmentIds);

        Set<Id> bookedIds = EquipmentAvailabilityService.bookedAmong(selectedIds,booking.Start_Date__c,booking.End_Date__c,bookingId);

        if (!bookedIds.isEmpty()) {
            throw new AuraHandledException('Equipment already booked for these dates');
        }

        List<Booking_Line_Item__c> items = new List<Booking_Line_Item__c>();

        for (Id eqId : selectedIds) {
            items.add(new Booking_Line_Item__c(Rental_Booking__c = bookingId,Equipment__c = eqId));
        }

        insert items;
    }
}
