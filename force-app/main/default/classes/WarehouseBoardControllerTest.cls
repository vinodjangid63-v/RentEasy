@IsTest
private class WarehouseBoardControllerTest {

    @IsTest
    static void summaryCountsEquipmentByStatusPerWarehouse() {
        WareHouse__c pune = TestDataFactory.createWarehouse('Pune WH', 'Pune');
        WareHouse__c blr = TestDataFactory.createWarehouse('Bengaluru WH', 'Bengaluru');

        List<String> statuses = new List<String>{
            'Available', 'Available', 'Reserved', 'Rented', 'Under Maintenance', 'Retired'
        };
        List<Equipment__c> equipment = new List<Equipment__c>();
        for (String status : statuses) {
            Equipment__c e = TestDataFactory.buildEquipment(pune.Id, 'Available');
            e.Status__c = status;
            equipment.add(e);
        }
        // equipment without a warehouse must not be counted anywhere
        equipment.add(TestDataFactory.buildEquipment(null, 'Available'));
        insert equipment;

        List<WarehouseBoardController.WarehouseSummary> result = WarehouseBoardController.getWarehouseSummary();
        System.assertEquals(2, result.size());

        Map<Id, WarehouseBoardController.WarehouseSummary> byId =
            new Map<Id, WarehouseBoardController.WarehouseSummary>();
        for (WarehouseBoardController.WarehouseSummary s : result) {
            byId.put(s.warehouseId, s);
        }

        WarehouseBoardController.WarehouseSummary p = byId.get(pune.Id);
        System.assertEquals('Pune WH', p.warehouseName);
        System.assertEquals(2, p.availableCount);
        System.assertEquals(1, p.reservedCount);
        System.assertEquals(1, p.rentedCount);
        System.assertEquals(1, p.maintenanceCount);
        System.assertEquals(1, p.retiredCount);

        WarehouseBoardController.WarehouseSummary b = byId.get(blr.Id);
        System.assertEquals(0, b.availableCount);
        System.assertEquals(0, b.retiredCount);
    }

    @IsTest
    static void equipmentByWarehouseReturnsOnlyThatWarehouse() {
        WareHouse__c pune = TestDataFactory.createWarehouse('Pune WH', 'Pune');
        WareHouse__c blr = TestDataFactory.createWarehouse('Bengaluru WH', 'Bengaluru');
        TestDataFactory.createEquipments(3, pune.Id, 'Available');
        TestDataFactory.createEquipments(1, blr.Id, 'Available');

        System.assertEquals(3, WarehouseBoardController.getEquipmentByWarehouse(pune.Id).size());
        System.assertEquals(1, WarehouseBoardController.getEquipmentByWarehouse(blr.Id).size());
    }

    @IsTest
    static void equipmentByWarehouseRequiresWarehouse() {
        Boolean thrown = false;
        try {
            WarehouseBoardController.getEquipmentByWarehouse(null);
        } catch (AuraHandledException ex) {
            thrown = true;
        }
        System.assert(thrown, 'Expected AuraHandledException when no warehouse is given');
    }
}
