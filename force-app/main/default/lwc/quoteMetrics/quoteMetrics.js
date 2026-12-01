import { LightningElement, api, wire } from 'lwc';
import getMetrics from '@salesforce/apex/QuoteMetricsService.getMetrics';

export default class QuoteMetrics extends LightningElement {
    @api recordId;
    metrics;
    error;

    @wire(getMetrics, { quoteId: '$recordId' })
    wired({ data, error }) {
        if (data) { this.metrics = data; this.error = undefined; }
        else if (error) { this.error = error; this.metrics = undefined; }
    }

    get formattedCost() {
        if (!this.metrics) return '';
        return new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' })
            .format(this.metrics.estimatedCost);
    }
}
