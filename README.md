## Entity Relationship Diagram (ERD)

The Entity Relationship Diagram represents the relationships between the Salesforce objects used in the RentEasy Equipment Rentals application.

![RentEasy ERD](ERD.png)

### Main Object Relationships

- Account → Rental Booking:** One customer can have multiple rental bookings.
- Warehouse → Equipment:** One warehouse can store multiple equipment records.
- Rental Booking → Booking Line Item:** One rental booking can contain multiple equipment items.
- Equipment → Booking Line Item:** One equipment record can be referenced in multiple booking line items.
- Equipment → Maintenance Record:** One equipment record can have multiple maintenance records.

## Design Decisions

The following design decisions were made to improve scalability, maintainability, and automation.

Custom Objects : Used to store equipment, warehouses, bookings, and maintenance data
Apex Triggers : Used for complex business logic and booking validation
Trigger Handler : Used to separate trigger logic and improve maintainability
Lightning Web Components : Used to create interactive equipment availability and warehouse interfaces
Record-Triggered Flows : Used for record-based business automation
Approval Process : Used for high-value rental booking approvals
Batch Apex : Used to process overdue bookings and late fees
Scheduled Apex : Used to automate recurring background processing
Custom Metadata : Used to maintain configurable rental settings
Test Classes : Used to validate Apex business logic

## Validation Rules

The following business validations are part of the intended rental management design.

Rental Date Validation : Ensures the rental end date is not earlier than the start date
Quantity Validation : Prevents zero or negative rental quantities
Rental Rate Validation : Ensures rental rates are valid
Booking Status Validation : Prevents invalid booking status changes
Return Date Validation : Ensures return dates are logically valid
Equipment Availability Validation : Prevents overlapping bookings for unavailable equipment

Note: Some validations may be implemented using Apex or Flow instead of Salesforce Validation Rules. The actual implementation should be verified in the Salesforce org

## Salesforce Flows and Automation

Booking Automation : Updates booking-related information automatically
Rental Amount Calculation : Calculates rental amounts based on rental duration and equipment
Booking Approval Automation : Supports approval processing for high-value bookings
Equipment Status Automation : Updates equipment status during rental processing
Return Processing : Handles equipment return updates
Maintenance Automation : Supports maintenance record creation for damaged equipment
Late Fee Processing : Calculates overdue rental charges through scheduled processing

## Known Gaps and Limitations

The following areas are potential limitations or future enhancements:

1. Payment Gateway Integration: Online payment processing is not included in the current design.
2. Customer Portal: A self-service portal for customers can be added.
3. Email and SMS Notifications: Additional notifications can be implemented for booking updates and overdue rentals.
4. Advanced Reporting: More dashboards and analytics can be developed.
5. Mobile Experience: The user interface can be further optimized for mobile devices.
6. External Integrations: Integration with third-party inventory and accounting systems can be added.

## Future Improvements

- Implement online payment integration.
- Develop a Salesforce Experience Cloud customer portal.
- Add automated email and SMS notifications.
- Improve reporting and dashboards.
- Enhance mobile responsiveness.
- Introduce advanced equipment utilization analytics.
