public with sharing class EquipmentBookingController {

    @AuraEnabled(cacheable=true)
    public static List<Warehouse__c> getWarehouses() {
        return [SELECT Id, Name, City__c FROM Warehouse__c ORDER BY Name];
    }

    @AuraEnabled
    public static Integer addLineItems(Id bookingId, List<Id> equipmentIds) {
        if (bookingId == null || equipmentIds == null || equipmentIds.isEmpty()) {
            throw new AuraHandledException('Select at least one equipment.');
        }
        List<Booking_Line_Item__c> lines = new List<Booking_Line_Item__c>();
        for (Id eqId : new Set<Id>(equipmentIds)) {
            lines.add(new Booking_Line_Item__c(
                Rental_Booking__c = bookingId,
                Equipment__c = eqId
            ));
        }
        try {
            insert lines;
        } catch (DmlException e) {
            throw new AuraHandledException(e.getDmlMessage(0));
        }
        return lines.size();
    }
}