@IsTest
private class LateFeeBatchTest {

    // Tumhara existing testLateFeeBatch() method
    // Yahan same rahega

    @IsTest
    static void testNoLineItemAndNotLate() {

        Rental_Booking__c booking1 =
            TestDataFactory.createBooking();

        booking1.End_Date__c = Date.today();
        booking1.Status__c = 'Overdue';
        update booking1;

        Rental_Booking__c booking2 =
            TestDataFactory.createBooking();

        booking2.Start_Date__c = Date.today().addDays(-5);
        booking2.End_Date__c = Date.today().addDays(-2);
        booking2.Status__c = 'Overdue';
        update booking2;

        Test.startTest();
        Database.executeBatch(new LateFeeBatch(), 200);
        Test.stopTest();

        Rental_Booking__c result = [
            SELECT Late_Fee__c
            FROM Rental_Booking__c
            WHERE Id = :booking2.Id
        ];

        System.assertEquals(0, result.Late_Fee__c);
    }

}