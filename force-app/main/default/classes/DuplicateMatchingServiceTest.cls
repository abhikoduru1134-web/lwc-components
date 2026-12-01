@IsTest
private class DuplicateMatchingServiceTest {

    @IsTest
    static void findsExactExternalIdMatch() {
        Lead a = new Lead(FirstName = 'A', LastName = 'One', Company = 'Acme Logistics LLC',
            City = 'Austin', External_Id__c = 'EXT-9001', Status = 'Open - Not Contacted');
        Lead b = new Lead(FirstName = 'B', LastName = 'Two', Company = 'Acme Logistics',
            City = 'Austin', External_Id__c = 'EXT-9001', Status = 'Open - Not Contacted');
        insert new List<Lead>{ a, b };

        List<DuplicateMatchingService.MatchResult> results =
            DuplicateMatchingService.findDuplicates(a.Id);
        System.assert(!results.isEmpty(), 'Exact External ID match must be surfaced');
        System.assert(results[0].reason.contains('External ID'));
    }

    @IsTest
    static void tokenSimilarityIgnoresSuffixes() {
        Decimal sim = DuplicateMatchingService.tokenSimilarity('Acme Logistics LLC', 'Acme Logistics Inc');
        System.assertEquals(1.00, sim.setScale(2), 'Suffix stop-words should not reduce similarity');
    }
}
