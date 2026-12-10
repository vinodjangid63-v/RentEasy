public with sharing class EquipmentAvailabilityController {

    @AuraEnabled
    public static List<Equipment__c> getAvailable(
        Id warehouseId,
        String category,
        Date startDate,
        Date endDate
    ) {
        if (warehouseId == null) {
            throw new AuraHandledException('Please select a Warehouse.');
        }

        if (startDate == null || endDate == null || startDate > endDate) {
            throw new AuraHandledException('Please enter valid dates.');
        }

        Set<String> activeStatuses = new Set<String>{
            'Pending Approval', 'Confirmed', 'Active'
        };

        Set<Id> unavailableIds = new Set<Id>();

        for (Booking_Line_Item__c item : [
            SELECT Equipment__c
            FROM Booking_Line_Item__c
            WHERE Equipment__r.Warehouse__c = :warehouseId
            AND Rental_Booking__r.Status__c IN :activeStatuses
            AND Rental_Booking__r.Start_Date__c <= :endDate
            AND Rental_Booking__r.End_Date__c >= :startDate
            AND Equipment__c != null
        ]) {
            unavailableIds.add(item.Equipment__c);
        }

        if (String.isBlank(category)) {
            return [
                SELECT Id, Name, Warehouse__c, Category__c
                FROM Equipment__c
                WHERE Warehouse__c = :warehouseId
                AND Id NOT IN :unavailableIds
            ];
        }

        return [
            SELECT Id, Name, Warehouse__c, Category__c
            FROM Equipment__c
            WHERE Warehouse__c = :warehouseId
            AND Category__c = :category
            AND Id NOT IN :unavailableIds
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<WareHouse__c> getWarehouses() {
        return [
            SELECT Id, Name
            FROM WareHouse__c
            ORDER BY Name
        ];
    }

    @AuraEnabled
    public static void addEquipment(List<Id> equipmentIds, Id bookingId) {

        if (bookingId == null || equipmentIds == null || equipmentIds.isEmpty()) {
            throw new AuraHandledException('Please select equipment.');
        }

        Rental_Booking__c booking = [
            SELECT Id, Start_Date__c, End_Date__c
            FROM Rental_Booking__c
            WHERE Id = :bookingId
            LIMIT 1
        ];

        if (booking.Start_Date__c == null || booking.End_Date__c == null ||
            booking.Start_Date__c > booking.End_Date__c) {
            throw new AuraHandledException('Invalid booking dates.');
        }

        Set<Id> requestedIds = new Set<Id>(equipmentIds);

        Set<String> activeStatuses = new Set<String>{
            'Pending Approval', 'Confirmed', 'Active'
        };

        Set<Id> conflictingIds = new Set<Id>();

        for (Booking_Line_Item__c item : [
            SELECT Equipment__c
            FROM Booking_Line_Item__c
            WHERE Equipment__c IN :requestedIds
            AND Rental_Booking__c != :bookingId
            AND Rental_Booking__r.Status__c IN :activeStatuses
            AND Rental_Booking__r.Start_Date__c <= :booking.End_Date__c
            AND Rental_Booking__r.End_Date__c >= :booking.Start_Date__c
        ]) {
            conflictingIds.add(item.Equipment__c);
        }

        if (!conflictingIds.isEmpty()) {
            throw new AuraHandledException(
                'Some selected equipment is already booked for these dates.'
            );
        }

        List<Booking_Line_Item__c> items = new List<Booking_Line_Item__c>();

        for (Id equipmentId : requestedIds) {
            items.add(new Booking_Line_Item__c(
                Rental_Booking__c = bookingId,
                Equipment__c = equipmentId
            ));
        }

        insert items;
    }
}