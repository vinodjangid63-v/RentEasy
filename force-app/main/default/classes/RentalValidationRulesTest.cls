@IsTest
private class RentalValidationRulesTest {

    private static Boolean saveFails(SObject record) {
        return !Database.insert(record, false).isSuccess();
    }

    @IsTest
    static void endDateCannotBeBeforeStartDate() {
        System.assert(saveFails(new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(5), End_Date__c = Date.today().addDays(2), Status__c = 'Draft')));
        System.assert(!saveFails(new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(2), End_Date__c = Date.today().addDays(5), Status__c = 'Draft')));
    }

    @IsTest
    static void startDateCannotBeInThePastOnCreateButCanBeEditedLater() {
        System.assert(saveFails(new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(-1), End_Date__c = Date.today().addDays(3), Status__c = 'Draft')));

        Rental_Booking__c b = TestDataFactory.createBooking('Draft', Date.today(), Date.today().addDays(3));
        b.Start_Date__c = Date.today().addDays(-1);
        update b; // no error: the rule only applies when the booking is created
        System.assertEquals(Date.today().addDays(-1), [SELECT Start_Date__c FROM Rental_Booking__c WHERE Id = :b.Id].Start_Date__c);
    }

    @IsTest
    static void discountAbove15PercentNeedsGoldTier() {
        Account silver = TestDataFactory.createAccount('Silver');
        Account gold = TestDataFactory.createAccount('Gold');

        System.assert(saveFails(new Rental_Booking__c(
            Account__c = silver.Id, Discount_Percent__c = 20, Status__c = 'Draft',
            Start_Date__c = Date.today(), End_Date__c = Date.today().addDays(2))), 'Silver 20% must fail');
        System.assert(!saveFails(new Rental_Booking__c(
            Account__c = silver.Id, Discount_Percent__c = 15, Status__c = 'Draft',
            Start_Date__c = Date.today(), End_Date__c = Date.today().addDays(2))), 'Silver 15% is allowed');
        System.assert(!saveFails(new Rental_Booking__c(
            Account__c = gold.Id, Discount_Percent__c = 25, Status__c = 'Draft',
            Start_Date__c = Date.today(), End_Date__c = Date.today().addDays(2))), 'Gold 25% is allowed');
    }

    @IsTest
    static void netAmountAppliesDiscount() {
        Account gold = TestDataFactory.createAccount('Gold');
        Equipment__c e = TestDataFactory.createEquipment(); // 100 per day
        Rental_Booking__c b = new Rental_Booking__c(
            Account__c = gold.Id, Discount_Percent__c = 10, Status__c = 'Draft',
            Start_Date__c = Date.today(), End_Date__c = Date.today().addDays(1)); // 2 days
        insert b;
        TestDataFactory.createBookingLineItem(e.Id, b.Id);

        Rental_Booking__c result = [SELECT Gross_Amount__c, Net_Amount__c FROM Rental_Booking__c WHERE Id = :b.Id];
        System.assertEquals(200, result.Gross_Amount__c);
        System.assertEquals(180, result.Net_Amount__c);
    }

    @IsTest
    static void actualReturnDateRequiredWhenReturned() {
        Rental_Booking__c b = TestDataFactory.createBooking();
        b.Status__c = 'Returned';
        System.assert(!Database.update(b, false).isSuccess());

        b.Actual_Return_Date__c = Date.today();
        System.assert(Database.update(b, false).isSuccess());
    }

    @IsTest
    static void retiredOrMaintenanceEquipmentCannotBeAddedAsLineItem() {
        Rental_Booking__c b = TestDataFactory.createBooking('Draft', Date.today(), Date.today().addDays(3));

        Equipment__c retired = TestDataFactory.createEquipment();
        retired.Status__c = 'Retired';
        Equipment__c service = TestDataFactory.createEquipment();
        service.Status__c = 'Under Maintenance';
        Equipment__c ok = TestDataFactory.createEquipment();
        update new List<Equipment__c>{retired, service};

        System.assert(saveFails(new Booking_Line_Item__c(Equipment__c = retired.Id, Rental_Booking__c = b.Id)));
        System.assert(saveFails(new Booking_Line_Item__c(Equipment__c = service.Id, Rental_Booking__c = b.Id)));
        System.assert(!saveFails(new Booking_Line_Item__c(Equipment__c = ok.Id, Rental_Booking__c = b.Id)));
    }
}