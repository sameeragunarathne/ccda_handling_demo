import ballerinax/health.clients.fhir;

// Initialize FHIR connector for Cerner
public final fhir:FHIRConnector cernerFhirClient = check new ({
    baseURL: cernerFhirBaseUrl,
    mimeType: fhir:FHIR_JSON,
    authConfig: {
        tokenUrl: cernerTokenUrl,
        clientId: cernerClientId,
        clientSecret: cernerClientSecret,
        scopes: ["system/Patient.read", "system/AllergyIntolerance.read"]
    }
});