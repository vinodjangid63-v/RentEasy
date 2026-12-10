@IsTest
private class EquipmentAvailabilityControllerTest {

    @IsTest
    static void testController() {

        WareHouse__c w = new WareHouse__c(Name = 'Test Warehouse');
        insert w;

        Equipment__c e = TestDataFactory.createEquipment();
        e.Warehouse__c = w.Id;
        e.Category__c = 'Generator';
        update e;

        Test.startTest();

        // Category filter
        System.assertEquals(1,
            EquipmentAvailabilityController.getAvailable(
                w.Id, 'Generator', Date.today(), Date.today().addDays(5)
            ).size()
        );

        // Blank category
        System.assertEquals(1,
            EquipmentAvailabilityController.getAvailable(
                w.Id, null, Date.today(), Date.today().addDays(5)
            ).size()
        );

        // Booked equipment
        Rental_Booking__c b = TestDataFactory.createBooking();
        TestDataFactory.createBookingLineItem(e.Id, b.Id);

        System.assertEquals(0,
            EquipmentAvailabilityController.getAvailable(
                w.Id, 'Generator', Date.today(), Date.today().addDays(5)
            ).size()
        );

        // Validation: missing warehouse
        try {
            EquipmentAvailabilityController.getAvailable(
                null, 'Generator', Date.today(), Date.today()
            );
            System.assert(false);
        } catch (AuraHandledException ex) {}

        // Validation: missing dates
        try {
            EquipmentAvailabilityController.getAvailable(
                w.Id, 'Generator', null, null
            );
            System.assert(false);
        } catch (AuraHandledException ex) {}

        // Validation: invalid date range
        try {
            EquipmentAvailabilityController.getAvailable(
                w.Id, 'Generator',
                Date.today().addDays(5), Date.today()
            );
            System.assert(false);
        } catch (AuraHandledException ex) {}

        Test.stopTest();
    }
}