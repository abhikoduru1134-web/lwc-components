/**
 * Synthetic quote metrics for the quoteMetrics LWC.
 * Inputs are illustrative (sites, visits per site, duration months,
 * enrolled count). Replace with real Quote/QuoteLine queries in your org.
 * No production rates or customer data are used.
 */
public with sharing class QuoteMetricsService {

    public class Metrics {
        @AuraEnabled public Integer siteCount;
        @AuraEnabled public Integer totalVisits;
        @AuraEnabled public Integer enrolledCount;
        @AuraEnabled public Decimal estimatedCost;
        @AuraEnabled public String note;
    }

    // Synthetic unit costs — demonstration only, NOT production rates.
    private static final Decimal SYNTHETIC_COST_PER_VISIT = 250;
    private static final Decimal SYNTHETIC_COST_PER_SITE_MONTH = 1000;

    @AuraEnabled(cacheable=true)
    public static Metrics getMetrics(Id quoteId) {
        // Illustrative inputs; in a real org, aggregate from QuoteLineItems.
        Integer sites = 12;
        Integer visitsPerSite = 8;
        Integer durationMonths = 18;
        Integer enrolled = 240;

        Metrics m = new Metrics();
        m.siteCount = sites;
        m.totalVisits = sites * visitsPerSite;
        m.enrolledCount = enrolled;
        m.estimatedCost = (m.totalVisits * SYNTHETIC_COST_PER_VISIT)
            + (sites * durationMonths * SYNTHETIC_COST_PER_SITE_MONTH);
        m.note = 'Synthetic demonstration metrics — validate inputs before approval.';
        return m;
    }
}
