import { LightningElement, track } from 'lwc';

import getWarehouseSummary from '@salesforce/apex/WarehouseBoardController.getWarehouseSummary';

import getEquipmentByWarehouse from '@salesforce/apex/WarehouseBoardController.getEquipmentByWarehouse';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class WarehouseBoard extends LightningElement {

    @track warehouses = [];
    @track equipmentList = [];

    selectedWarehouse = false;

    columns = [
        { label: 'Equipment Name', fieldName: 'Name' },
        { label: 'Category', fieldName: 'Category__c' },
        { label: 'Status', fieldName: 'Status__c' }
    ];

    connectedCallback() {
        this.loadWarehouses();
    }

    loadWarehouses() {
        getWarehouseSummary()
            .then(result => {
                this.warehouses = result;
            })
            .catch(error => {
                this.showToast(
                    'Error',
                    error.body?.message || 'Unable to load warehouses.',
                    'error'
                );
            });
    }

    handleWarehouseClick(event) {

        const warehouseId = event.currentTarget.dataset.id;

        this.selectedWarehouse = true;
        this.equipmentList = [];

        getEquipmentByWarehouse({
            warehouseId: warehouseId
        })
        .then(result => {
            this.equipmentList = result;
        })
        .catch(error => {
            this.showToast(
                'Error',
                error.body?.message || 'Unable to load equipment.',
                'error'
            );
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}