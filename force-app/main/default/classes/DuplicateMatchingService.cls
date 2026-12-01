/**
 * Duplicate candidate scoring for Leads/Accounts.
 * Signals (genericized): normalized company name, address token overlap,
 * exact External ID match (strongest signal). Returns ranked candidates
 * above a threshold; the LWC warns but never blocks creation.
 *
 * Map External_Id__c to your org's external identifier field.
 * WITH USER_MODE enforces CRUD/FLS; cacheable for wire use.
 */
public with sharing class DuplicateMatchingService {

    public class MatchResult {
        @AuraEnabled public Id recordId;
        @AuraEnabled public String name;
        @AuraEnabled public String objectType;
        @AuraEnabled public Decimal score;
        @AuraEnabled public String reason;
    }

    private static final Decimal THRESHOLD = 0.60;
    private static final Set<String> STOP_WORDS = new Set<String>{
        'inc', 'llc', 'ltd', 'corp', 'corporation', 'company', 'co', 'the', 'and'
    };

    @AuraEnabled(cacheable=true)
    public static List<MatchResult> findDuplicates(Id leadId) {
        List<Lead> leads = [
            SELECT Id, Company, Street, City, State, PostalCode, External_Id__c
            FROM Lead WHERE Id = :leadId WITH USER_MODE LIMIT 1
        ];
        if (leads.isEmpty()) return new List<MatchResult>();
        Lead lead = leads[0];

        List<MatchResult> results = new List<MatchResult>();
        results.addAll(scoreLeads(lead));
        results.addAll(scoreAccounts(lead));
        results.sort(new ScoreComparator());
        return results;
    }

    private static List<MatchResult> scoreLeads(Lead lead) {
        List<MatchResult> out = new List<MatchResult>();
        String extId = lead.External_Id__c;
        for (Lead c : [
            SELECT Id, Company, Street, City, State, PostalCode, External_Id__c
            FROM Lead WHERE Id != :lead.Id WITH USER_MODE LIMIT 200
        ]) {
            MatchResult r = score(lead.Company, lead.Street, lead.City, extId,
                c.Id, c.Company, c.Street, c.City, c.External_Id__c, 'Lead');
            if (r != null) out.add(r);
        }
        return out;
    }

    private static List<MatchResult> scoreAccounts(Lead lead) {
        List<MatchResult> out = new List<MatchResult>();
        for (Account c : [
            SELECT Id, Name, BillingStreet, BillingCity, External_Id__c
            FROM Account WITH USER_MODE LIMIT 200
        ]) {
            MatchResult r = score(lead.Company, lead.Street, lead.City, lead.External_Id__c,
                c.Id, c.Name, c.BillingStreet, c.BillingCity, c.External_Id__c, 'Account');
            if (r != null) out.add(r);
        }
        return out;
    }

    private static MatchResult score(
        String srcName, String srcStreet, String srcCity, String srcExtId,
        Id candId, String candName, String candStreet, String candCity, String candExtId,
        String objectType
    ) {
        Decimal s = 0;
        List<String> reasons = new List<String>();
        if (String.isNotBlank(srcExtId) && srcExtId == candExtId) {
            s += 0.70; reasons.add('Exact External ID match');
        }
        Decimal nameSim = tokenSimilarity(srcName, candName);
        if (nameSim > 0) { s += nameSim * 0.50; reasons.add('Similar company name'); }
        if (String.isNotBlank(srcCity) && srcCity.equalsIgnoreCase(candCity == null ? '' : candCity)) {
            s += 0.10; reasons.add('Same city');
        }
        if (String.isNotBlank(srcStreet) && String.isNotBlank(candStreet)
            && normalize(srcStreet).contains(normalize(candStreet).left(10))) {
            s += 0.10; reasons.add('Similar street address');
        }
        if (s < THRESHOLD) return null;
        MatchResult r = new MatchResult();
        r.recordId = candId; r.name = candName; r.objectType = objectType;
        r.score = s.setScale(2); r.reason = String.join(reasons, '; ');
        return r;
    }

    /** Jaccard similarity over normalized name tokens (stop-words removed). */
    @TestVisible
    static Decimal tokenSimilarity(String a, String b) {
        Set<String> ta = tokens(a); Set<String> tb = tokens(b);
        if (ta.isEmpty() || tb.isEmpty()) return 0;
        Integer inter = 0;
        for (String t : ta) if (tb.contains(t)) inter++;
        Integer unionSize = ta.size() + tb.size() - inter;
        return unionSize == 0 ? 0 : (Decimal) inter / unionSize;
    }

    private static Set<String> tokens(String value) {
        Set<String> out = new Set<String>();
        for (String t : normalize(value).split(' ')) {
            if (String.isNotBlank(t) && !STOP_WORDS.contains(t)) out.add(t);
        }
        return out;
    }

    private static String normalize(String value) {
        if (value == null) return '';
        return value.toLowerCase().replaceAll('[^a-z0-9 ]', ' ').replaceAll('\\s+', ' ').trim();
    }

    private class ScoreComparator implements Comparator<MatchResult> {
        public Integer compare(MatchResult a, MatchResult b) {
            if (a.score == b.score) return 0;
            return a.score > b.score ? -1 : 1; // descending
        }
    }
}
