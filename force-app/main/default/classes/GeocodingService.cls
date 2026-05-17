public with sharing class GeocodingService {

    @AuraEnabled(cacheable=true)
    public static String reverseGeocode(Decimal latitude, Decimal longitude) {
        if (latitude == null || longitude == null) return null;

        String url = 'https://nominatim.openstreetmap.org/reverse'
            + '?format=json'
            + '&lat=' + latitude
            + '&lon=' + longitude
            + '&zoom=10'
            + '&addressdetails=1';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setTimeout(10000);
        // Nominatim requires a User-Agent identifying the app
        req.setHeader('User-Agent', 'SalesforceProjectHealthBanner/1.0');
        req.setHeader('Accept', 'application/json');

        try {
            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() != 200) return null;

            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> address = (Map<String, Object>) body.get('address');
            if (address == null) return null;

            // Build a readable location: City, State/Region, Country
            List<String> parts = new List<String>();
            for (String key : new List<String>{ 'city', 'town', 'village', 'county' }) {
                if (address.containsKey(key) && address.get(key) != null) {
                    parts.add((String) address.get(key));
                    break;
                }
            }
            for (String key : new List<String>{ 'state', 'region' }) {
                if (address.containsKey(key) && address.get(key) != null) {
                    parts.add((String) address.get(key));
                    break;
                }
            }
            if (address.containsKey('country') && address.get('country') != null) {
                parts.add((String) address.get('country'));
            }

            return parts.isEmpty() ? null : String.join(parts, ', ');

        } catch (Exception e) {
            return null;
        }
    }
}
