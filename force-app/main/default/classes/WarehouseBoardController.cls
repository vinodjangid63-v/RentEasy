public with sharing class WarehouseBoardController {

    public class WarehouseSummary {
        @AuraEnabled public Id warehouseId;
        @AuraEnabled public String warehouseName;
        @AuraEnabled public Integer availableCount = 0;
        @AuraEnabled public Integer reservedCount = 0;
        @AuraEnabled public Integer rentedCount = 0;
        @AuraEnabled public Integer maintenanceCount = 0;
        @AuraEnabled public Integer retiredCount = 0;
    }

    @AuraEnabled(cacheable=true)
    public static List<WarehouseSummary> getWarehouseSummary() {

        Map<Id, WarehouseSummary> result = new Map<Id, WarehouseSummary>();

        for (WareHouse__c w : [
            SELECT Id, Name
            FROM WareHouse__c
            ORDER BY Name
        ]) {
            WarehouseSummary s = new WarehouseSummary();
            s.warehouseId = w.Id;
            s.warehouseName = w.Name;
            result.put(w.Id, s);
        }

        for (AggregateResult ar : [
            SELECT Warehouse__c warehouseId, Status__c status,
                   COUNT(Id) total
            FROM Equipment__c
            WHERE Warehouse__c != null
            GROUP BY Warehouse__c, Status__c
        ]) {
            Id wId = (Id) ar.get('warehouseId');
            String status = (String) ar.get('status');
            Integer total = (Integer) ar.get('total');

            if (!result.containsKey(wId)) continue;

            WarehouseSummary s = result.get(wId);

            if (status == 'Available') s.availableCount = total;
            else if (status == 'Reserved') s.reservedCount = total;
            else if (status == 'Rented') s.rentedCount = total;
            else if (status == 'Under Maintenance') s.maintenanceCount = total;
            else if (status == 'Retired') s.retiredCount = total;
        }

        return result.values();
    }

    @AuraEnabled(cacheable=true)
    public static List<Equipment__c> getEquipmentByWarehouse(Id warehouseId) {

        if (warehouseId == null) {
            throw new AuraHandledException('Please select a Warehouse.');
        }

        return [
            SELECT Id, Name, Category__c, Status__c
            FROM Equipment__c
            WHERE Warehouse__c = :warehouseId
            ORDER BY Name
        ];
    }
}