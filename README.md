# RentEasy Equipment Rentals

## 1. ERD Screenshot

![RentEasy ERD](docs/ERD.png)

### Main Object Relationships

- Account → Rental Booking: One customer can have multiple rental bookings.
- Warehouse → Equipment: One warehouse can store multiple equipment records.
- Rental Booking → Booking Line Item: One rental booking can contain multiple equipment items.
- Equipment → Booking Line Item: One equipment record can be referenced in multiple booking line items.
- Equipment → Maintenance Record: One equipment record can have multiple maintenance records.

## 2. Design Decisions

- Custom Objects manage Warehouses, Equipment, Rental Bookings, Booking Line Items, and Maintenance Records.
- Apex Triggers and Handler Classes manage reusable business logic and booking overlap prevention.
- Lightning Web Components provide equipment availability and warehouse-wise equipment information.
- Record-Triggered Flows automate booking status synchronization, line item defaults, and equipment returns.
- Approval Process handles high-value booking approval.
- Batch Apex and Scheduled Apex process overdue bookings and late fees.
- Custom Metadata stores configurable rental settings.

## 3. Validation Rules and Flows

### Business Validations

- Prevent overlapping bookings for the same equipment.
- Check equipment availability before adding it to a booking.
- Check booking dates and equipment status through the implemented automation.

### Salesforce Flows

| Flow Name | Purpose |
|---|---|
| Line_Item_Defaults | Copies Daily Rate and Deposit from Equipment to Booking Line Item. |
| Booking_Status_Sync | Synchronizes equipment status with booking status. |
| High_Value_Approval | Sends high-value bookings for approval. |
| Return_Equipment | Processes equipment returns and creates maintenance records for damaged equipment. |
| Overdue_Check | Identifies overdue bookings and sends email notifications. |

### Apex Automation

- BookingLineItemHandler: Prevents overlapping equipment bookings.
- LateFeeBatch: Processes overdue bookings and late fees.
- LateFeeScheduler: Schedules late fee batch processing.

## 4. Known Gaps

- Online payment gateway integration is not implemented.
- Customer self-service portal is not implemented.
- SMS notification integration is not implemented.
- Advanced equipment utilization analytics can be improved.
- Third-party accounting integration is not implemented.
- Fresh Salesforce Org deployment and complete acceptance testing still need verification.
