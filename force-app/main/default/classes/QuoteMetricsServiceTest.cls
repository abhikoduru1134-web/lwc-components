@IsTest
private class QuoteMetricsServiceTest {
    @IsTest
    static void metricsMathIsConsistent() {
        QuoteMetricsService.Metrics m = QuoteMetricsService.getMetrics(null);
        System.assertEquals(m.siteCount * 8, m.totalVisits);
        System.assert(m.estimatedCost > 0);
        System.assert(m.note.contains('Synthetic'), 'Metrics must be labeled synthetic');
    }
}
