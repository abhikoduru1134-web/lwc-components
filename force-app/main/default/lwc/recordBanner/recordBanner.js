import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

// Generic fields — map to your org. Works on Lead or Opportunity pages.
const FIELDS = [
    'Lead.Status', 'Lead.Rating', 'Lead.LastModifiedDate',
    'Opportunity.StageName', 'Opportunity.Amount', 'Opportunity.LastModifiedDate'
];

export default class RecordBanner extends LightningElement {
    @api recordId;
    @api objectApiName;
    @api staleDays = 90;
    @api highValueThreshold = 50000;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    record;

    get bannerText() {
        if (!this.record.data) return null;
        const data = this.record.data;
        const lastMod = getFieldValue(data, `${this.objectApiName}.LastModifiedDate`);
        if (lastMod) {
            const days = Math.floor((Date.now() - new Date(lastMod).getTime()) / 86400000);
            if (days >= Number(this.staleDays)) return `No updates in ${days} days — consider re-engaging or closing.`;
        }
        const amount = getFieldValue(data, 'Opportunity.Amount');
        if (amount && amount >= Number(this.highValueThreshold)) {
            return 'High-value opportunity — confirm next steps and close plan.';
        }
        return null;
    }

    get bannerClass() {
        return 'slds-notify slds-notify_alert slds-theme_warning slds-m-bottom_small';
    }
}
