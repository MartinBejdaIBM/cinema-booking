import { LightningElement, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getBookings from '@salesforce/apex/CinemaBookingController.getBookings';
import confirmBooking from '@salesforce/apex/CinemaBookingController.confirmBooking';

const COLUMNS = [
    { label: 'Booking #', fieldName: 'Name', type: 'text' },
    { label: 'Customer', fieldName: 'Customer_Name__c', type: 'text' },
    { label: 'Screening', fieldName: 'ScreeningName', type: 'text' },
    { label: 'Seats', fieldName: 'Seats_Booked__c', type: 'number' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    { label: 'Confirmed On', fieldName: 'Confirmed_On__c', type: 'date',
      typeAttributes: { year: 'numeric', month: 'short', day: '2-digit',
                        hour: '2-digit', minute: '2-digit' } },
    { type: 'button', typeAttributes: {
        label: 'Confirm', name: 'confirm', variant: 'brand',
        disabled: { fieldName: 'isConfirmed' } } },
    { type: 'button', typeAttributes: {
        label: 'View', name: 'view', variant: 'base' } }
];

export default class CinemaBookingDashboard extends LightningElement {
    columns = COLUMNS;
    @track selectedBooking;
    @track showDetail = false;
    wiredResult;

    @wire(getBookings)
    wiredBookings(result) {
        this.wiredResult = result;
    }

    get bookings() {
        if (!this.wiredResult || !this.wiredResult.data) return [];
        return this.wiredResult.data.map(b => ({
            ...b,
            ScreeningName: b.Screening__r ? b.Screening__r.Name : '',
            isConfirmed: b.Status__c === 'Confirmed'
        }));
    }

    get hasError() {
        return this.wiredResult && this.wiredResult.error;
    }

    get errorMessage() {
        if (!this.wiredResult || !this.wiredResult.error) return '';
        const e = this.wiredResult.error;
        return e.body ? e.body.message : JSON.stringify(e);
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        if (actionName === 'view') {
            this.selectedBooking = row;
            this.showDetail = true;
        } else if (actionName === 'confirm') {
            this.handleConfirm(row.Id);
        }
    }

    handleConfirm(bookingId) {
        confirmBooking({ bookingId })
            .then(() => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Booking confirmed.',
                    variant: 'success'
                }));
                return refreshApex(this.wiredResult);
            })
            .catch(error => {
                const msg = error && error.body ? error.body.message : 'An error occurred.';
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error confirming booking',
                    message: msg,
                    variant: 'error'
                }));
            });
    }

    closeDetail() {
        this.showDetail = false;
        this.selectedBooking = null;
    }
}
