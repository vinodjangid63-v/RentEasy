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

        Map<Id, WarehouseSummary> warehouseMap = new Map<Id, WarehouseSummary>();

        List<WareHouse__c> warehouses = [ SELECT Id, Name FROM WareHouse__c ORDER BY Name ];

        for (WareHouse__c w : warehouses) {
            WarehouseSummary s = new WarehouseSummary();
            s.warehouseId = w.Id;
            s.warehouseName = w.Name;
            warehouseMap.put(w.Id, s);
        }


        List<AggregateResult> records = [ SELECT Warehouse__c, Status__c, COUNT(Id) total FROM Equipment__c WHERE Warehouse__c != null 
                                         GROUP BY Warehouse__c, Status__c ];

        for (AggregateResult ar : records) {

            Id wId = (Id) ar.get('Warehouse__c');
            String status = (String) ar.get('Status__c');
            Integer total = (Integer) ar.get('total');

            if (warehouseMap.containsKey(wId)) {
                WarehouseSummary s = warehouseMap.get(wId);
                if (status == 'Available') {
                    s.availableCount = total;
                }
                else if (status == 'Reserved') {
                    s.reservedCount = total;
                }
                else if (status == 'Rented') {
                    s.rentedCount = total;
                }
                else if (status == 'Under Maintenance') {
                    s.maintenanceCount = total;
                }
                else if (status == 'Retired') {
                    s.retiredCount = total;
                }
            }
        }

        return warehouseMap.values();
    }

    @AuraEnabled(cacheable=true)
    public static List<Equipment__c> getEquipmentByWarehouse(Id warehouseId) {

        if (warehouseId == null) {
            throw new AuraHandledException('Please select a Warehouse');
        }

        List<Equipment__c> equipmentList = [ SELECT Id, Name, Category__c, Status__c FROM Equipment__c
            WHERE Warehouse__c = :warehouseId ORDER BY Name ];

        return equipmentList;
    }
}
