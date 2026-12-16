
import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh';
import { refreshApex } from '@salesforce/apex';

import EQUIPMENT_OBJECT from '@salesforce/schema/Equipment__c';
import CATEGORY_FIELD from '@salesforce/schema/Equipment__c.Category__c';
import START_DATE from '@salesforce/schema/Rental_Booking__c.Start_Date__c';
import END_DATE from '@salesforce/schema/Rental_Booking__c.End_Date__c';

import getWarehouses from '@salesforce/apex/EquipmentAvailabilityController.getWarehouses';
import getAvailable from '@salesforce/apex/EquipmentAvailabilityController.getAvailable';
import addEquipment from '@salesforce/apex/EquipmentAvailabilityController.addEquipment';

const ALL_CATEGORIES = { label: 'All Categories', value: '' };

function reduceError(error) {
    if (!error) return 'Unknown error';

    if (Array.isArray(error.body)) {
        return error.body.map(e => e.message).join(', ');
    }

    if (error.body && error.body.pageErrors && error.body.pageErrors.length > 0) {
        return error.body.pageErrors[0].message;
    }

    if (error.body && error.body.message) return error.body.message;
    if (error.message) return error.message;

    return 'Unknown error';
}

export default class EquipmentAvailability extends LightningElement {

    @api recordId;

    warehouseId;
    category = '';
    startDate;
    endDate;

    searchWarehouseId;
    searchCategory;
    searchStartDate;
    searchEndDate;

    warehouseOptions = [];
    categoryOptions = [ALL_CATEGORIES];

    equipmentList = [];
    selectedEquipmentIds = [];
    addedEquipmentIds = new Set();

    hasSearched = false;
    isLoading = false;
    isAdding = false;
    datesEditedByUser = false;

    wiredAvailableResult;

    columns = [
        { label: 'Asset Tag', fieldName: 'Asset_Tag__c', type: 'number' },
        { label: 'Equipment Name', fieldName: 'Name' },
        { label: 'Category', fieldName: 'Category__c' },
        { label: 'Daily Rate', fieldName: 'Daily_Rate__c', type: 'currency' },
        { label: 'Deposit', fieldName: 'Deposit_Amount__c', type: 'currency' },
        { label: 'Status', fieldName: 'Status__c' }
    ];

    @wire(getRecord, { recordId: '$recordId', fields: [START_DATE, END_DATE] })
    wiredBooking({ data, error }) {
        if (data) {
            if (!this.datesEditedByUser) {
                this.startDate = getFieldValue(data, START_DATE);
                this.endDate = getFieldValue(data, END_DATE);
            }
        } else if (error) {
            this.showToast('Error', reduceError(error), 'error');
        }
    }

    @wire(getWarehouses)
    wiredWarehouses({ data, error }) {
        if (data) {
            this.warehouseOptions = data.map(w => {
                return {
                    label: w.City__c ? w.Name + ' (' + w.City__c + ')' : w.Name,
                    value: w.Id
                };
            });
        } else if (error) {
            this.showToast('Error', reduceError(error), 'error');
        }
    }

    @wire(getObjectInfo, { objectApiName: EQUIPMENT_OBJECT })
    equipmentInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$equipmentInfo.data.defaultRecordTypeId',
        fieldApiName: CATEGORY_FIELD
    })
    wiredCategories({ data, error }) {
        if (data) {
            this.categoryOptions = [ALL_CATEGORIES];

            data.values.forEach(v => {
                this.categoryOptions.push({
                    label: v.label,
                    value: v.value
                });
            });
        } else if (error) {
            this.showToast('Error', reduceError(error), 'error');
        }
    }

    @wire(getAvailable, {
        warehouseId: '$searchWarehouseId',
        category: '$searchCategory',
        startDate: '$searchStartDate',
        endDate: '$searchEndDate'
    })
    wiredAvailable(result) {
        this.wiredAvailableResult = result;

        if (result.data) {
            this.equipmentList = result.data;
            this.selectedEquipmentIds = [];
            this.isLoading = false;
        } else if (result.error) {
            this.equipmentList = [];
            this.isLoading = false;
            this.showToast('Error', reduceError(result.error), 'error');
        }
    }

    get displayedEquipment() {
        return this.equipmentList.filter(e => !this.addedEquipmentIds.has(e.Id));
    }

    get hasResults() {
        return this.displayedEquipment.length > 0;
    }

    get showEmptyMessage() {
        return this.hasSearched && !this.isLoading && this.displayedEquipment.length === 0;
    }

    get isBusy() {
        return this.isLoading || this.isAdding;
    }

    get disableAdd() {
        return this.selectedEquipmentIds.length === 0 || this.isAdding;
    }

    get addButtonLabel() {
        let count = this.selectedEquipmentIds.length;

        if (count > 0) {
            return 'Add ' + count + ' Selected';
        }

        return 'Add Selected Equipment';
    }

    handleWarehouseChange(event) {
        this.warehouseId = event.detail.value;
    }

    handleCategoryChange(event) {
        this.category = event.detail.value;
    }

    handleStartDateChange(event) {
        this.startDate = event.target.value;
        this.datesEditedByUser = true;
    }

    handleEndDateChange(event) {
        this.endDate = event.target.value;
        this.datesEditedByUser = true;
    }

    handleRowSelection(event) {
        this.selectedEquipmentIds = event.detail.selectedRows.map(row => row.Id);
    }

    handleSearch() {
        if (!this.warehouseId) {
            this.showToast('Error', 'Please select a Warehouse.', 'error');
            return;
        }

        if (!this.startDate || !this.endDate) {
            this.showToast('Error', 'Please select Start Date and End Date.', 'error');
            return;
        }

        if (this.startDate > this.endDate) {
            this.showToast('Error', 'Start Date cannot be after End Date.', 'error');
            return;
        }

        this.hasSearched = true;
        this.isLoading = true;

        let unchanged =
            this.searchWarehouseId === this.warehouseId &&
            this.searchCategory === this.category &&
            this.searchStartDate === this.startDate &&
            this.searchEndDate === this.endDate;

        if (unchanged && this.wiredAvailableResult) {
            refreshApex(this.wiredAvailableResult)
                .finally(() => {
                    this.isLoading = false;
                });
        } else {
            this.searchWarehouseId = this.warehouseId;
            this.searchCategory = this.category;
            this.searchStartDate = this.startDate;
            this.searchEndDate = this.endDate;
        }
    }

    async handleAddEquipment() {
        if (!this.recordId) {
            this.showToast('Error', 'Booking record not found.', 'error');
            return;
        }

        if (this.selectedEquipmentIds.length === 0) {
            this.showToast('Error', 'Please select equipment.', 'error');
            return;
        }

        this.isAdding = true;
        let ids = this.selectedEquipmentIds;

        try {
            let added = await addEquipment({
                equipmentIds: ids,
                bookingId: this.recordId
            });

            ids.forEach(id => {
                this.addedEquipmentIds.add(id);
            });

            this.selectedEquipmentIds = [];

            this.showToast(
                'Success',
                added + ' equipment item(s) added to the booking.',
                'success'
            );

            this.dispatchEvent(new RefreshEvent());

        } catch (error) {
            this.showToast('Error', reduceError(error), 'error');
        } finally {
            this.isAdding = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
