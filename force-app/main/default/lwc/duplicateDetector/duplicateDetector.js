import { LightningElement, api, wire } from 'lwc';
import findDuplicates from '@salesforce/apex/DuplicateMatchingService.findDuplicates';

export default class DuplicateDetector extends LightningElement {
    @api recordId;
    matches = [];
    error;
    isLoading = true;

    @wire(findDuplicates, { leadId: '$recordId' })
    wired({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.matches = data.map((m) => ({ ...m, url: '/' + m.recordId }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.matches = [];
        }
    }

    get hasMatches() { return !this.isLoading && !this.error && this.matches.length > 0; }
    get showEmpty() { return !this.isLoading && !this.error && this.matches.length === 0; }
}
