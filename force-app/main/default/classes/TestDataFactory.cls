public class TestDataFactory {

    private static Integer counter = 0;
    private static String uniq() {
        counter++;
        return String.valueOf(counter) + String.valueOf(Math.abs(Crypto.getRandomInteger())).left(4);
    }

    public static Account createAccount(String tier) {
        Account a = new Account(
            Name = 'Test ' + tier + ' ' + String.valueOf(Math.abs(Crypto.getRandomInteger())),
            Customer_Tier__c = tier
        );
        insert a;
        return a;
    }
    
    // ---------- Warehouse ----------
    public static Warehouse__c createWarehouse(String name, String city) {
        Warehouse__c w = new Warehouse__c(Name = name, City__c = city); // adjust City__c if your field differs
        insert w;
        return w;
    }

    // ---------- Equipment ----------
    // not inserted (build only)
    public static Equipment__c buildEquipment(Id warehouseId, String status) {
        return new Equipment__c(
            Name = 'Equip ' + uniq(),
            Warehouse__c = warehouseId,
            Status__c = status,
            Daily_Rate__c = 100 // adjust if your rate field differs
        );
    }

    // inserted, Available, 100/day, in a fresh warehouse
    public static Equipment__c createEquipment() {
        Warehouse__c w = createWarehouse('WH ' + uniq(), 'Pune');
        Equipment__c e = buildEquipment(w.Id, 'Available');
        insert e;
        return e;
    }

    public static List<Equipment__c> createEquipments(Integer count, Id warehouseId, String status) {
        List<Equipment__c> items = new List<Equipment__c>();
        for (Integer i = 0; i < count; i++) {
            items.add(buildEquipment(warehouseId, status));
        }
        insert items;
        return items;
    }

    // ---------- Rental Booking ----------
    public static Rental_Booking__c createBooking(String status, Date startDate, Date endDate) {
        Rental_Booking__c b = new Rental_Booking__c(
            Status__c = status,
            Start_Date__c = startDate,
            End_Date__c = endDate
        );
        insert b;
        return b;
    }

    public static Rental_Booking__c createBooking() {
        return createBooking('Draft', Date.today(), Date.today().addDays(3));
    }

    // ---------- Booking Line Item ----------
    public static Booking_Line_Item__c createBookingLineItem(Id equipmentId, Id bookingId) {
        Booking_Line_Item__c li = new Booking_Line_Item__c(
            Equipment__c = equipmentId,
            Rental_Booking__c = bookingId
        );
        insert li;
        return li;
    }
}
