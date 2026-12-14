public with sharing class EquipmentBookingController {

    @AuraEnabled(cacheable=true)
    public static List<Warehouse__c> getWarehouses() {
        
        List<Warehouse__c> warehouseList = [SELECT Id, Name, City__c FROM Warehouse__c ORDER BY Name];
        return warehouseList;
    }

    @AuraEnabled
    public static Integer addLineItems(Id bookingId, List<Id> equipmentIds) {
        if (bookingId == null || equipmentIds == null || equipmentIds.isEmpty()) {
            throw new AuraHandledException('Select at least one equipment.');
        }

        List<Booking_Line_Item__c> lineList = new List<Booking_Line_Item__c>();
        Set<Id> uniqueIds = new Set<Id>(equipmentIds);

        for (Id eqId : uniqueIds) {
            Booking_Line_Item__c line = new Booking_Line_Item__c();

            line.Rental_Booking__c = bookingId;
            line.Equipment__c = eqId;

            lineList.add(line);
        }

        try {
            insert lineList;
        }
        catch (DmlException e) {
            throw new AuraHandledException(e.getDmlMessage(0));
        }
        return lineList.size();
    }
}
