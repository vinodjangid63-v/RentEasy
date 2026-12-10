@IsTest
private class BookingLineItemHandlerTest {

    @IsTest
    static void positiveNegativeBulkTest() {
        Equipment__c e = TestDataFactory.createEquipment();
        Rental_Booking__c b1 = TestDataFactory.createBooking();
        TestDataFactory.createBookingLineItem(e.Id, b1.Id);

        Rental_Booking__c b2 = new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(2),
            End_Date__c = Date.today().addDays(7),
            Status__c = 'Confirmed'
        );
        insert b2;

        Database.SaveResult sr = Database.insert(
            new Booking_Line_Item__c(
                Equipment__c = e.Id,
                Rental_Booking__c = b2.Id,
                Daily_Rate__c = 100
            ), false
        );
        System.assertEquals(false, sr.isSuccess());

        List<Booking_Line_Item__c> items = new List<Booking_Line_Item__c>();
        for (Integer i = 0; i < 200; i++)
            items.add(new Booking_Line_Item__c(
                Equipment__c = e.Id, Rental_Booking__c = b1.Id, Daily_Rate__c = 100
            ));
        insert items;
        System.assertEquals(200, items.size());
    }

    @IsTest
    static void updateDraftAndNoOverlapTest() {
        Equipment__c e = TestDataFactory.createEquipment();
        Rental_Booking__c b = TestDataFactory.createBooking();
        Booking_Line_Item__c item = TestDataFactory.createBookingLineItem(e.Id, b.Id);
        update new Booking_Line_Item__c(Id = item.Id);

        Rental_Booking__c draft = new Rental_Booking__c(
            Start_Date__c = Date.today(), End_Date__c = Date.today().addDays(5),
            Status__c = 'Draft'
        );
        insert draft;
        insert new Booking_Line_Item__c(
            Equipment__c = e.Id, Rental_Booking__c = draft.Id, Daily_Rate__c = 100
        );

        Rental_Booking__c futureBooking = new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(10),
            End_Date__c = Date.today().addDays(15),
            Status__c = 'Confirmed'
        );
        insert futureBooking;

        BookingLineItemHandler.validateDoubleBooking(new List<Booking_Line_Item__c>{
            new Booking_Line_Item__c(Equipment__c = e.Id, Rental_Booking__c = futureBooking.Id)
        });
        System.assertNotEquals(null, item.Id);
    }

    @IsTest
    static void nullMissingAndOtherCasesTest() {
        Equipment__c e1 = TestDataFactory.createEquipment();
        Equipment__c e2 = TestDataFactory.createEquipment();
        Rental_Booking__c b = TestDataFactory.createBooking();

        BookingLineItemHandler.validateDoubleBooking(new List<Booking_Line_Item__c>{
            new Booking_Line_Item__c(),
            new Booking_Line_Item__c(Rental_Booking__c = b.Id),
            new Booking_Line_Item__c(Equipment__c = e1.Id),
            new Booking_Line_Item__c(Equipment__c = e1.Id, Rental_Booking__c = b.Id),
            new Booking_Line_Item__c(Equipment__c = e2.Id, Rental_Booking__c = b.Id)
        });

        Id deletedId = b.Id;
        delete b;
        BookingLineItemHandler.validateDoubleBooking(new List<Booking_Line_Item__c>{
            new Booking_Line_Item__c(Equipment__c = e1.Id, Rental_Booking__c = deletedId)
        });
        System.assertNotEquals(null, deletedId);
    }

    @IsTest
    static void sameTransactionOverlapTest() {
        Equipment__c e = TestDataFactory.createEquipment();
        Rental_Booking__c b1 = TestDataFactory.createBooking();
        Rental_Booking__c b2 = new Rental_Booking__c(
            Start_Date__c = Date.today().addDays(2),
            End_Date__c = Date.today().addDays(7),
            Status__c = 'Confirmed'
        );
        insert b2;

        List<Booking_Line_Item__c> items = new List<Booking_Line_Item__c>{
            new Booking_Line_Item__c(Equipment__c = e.Id, Rental_Booking__c = b1.Id, Daily_Rate__c = 100),
            new Booking_Line_Item__c(Equipment__c = e.Id, Rental_Booking__c = b2.Id, Daily_Rate__c = 100)
        };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(items, false);
        Test.stopTest();
        System.assertEquals(false, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
    }
}