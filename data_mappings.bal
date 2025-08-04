import ballerinax/health.ccda.r3;
import ballerinax/health.fhir.r4.international401;

#This function shows how to map a FHIR resource to a CCDA type.
# It is a custom mapping function that converts a FHIR Consent resource to a CCDA Consent
# 
# + fhirConsent The FHIR Consent resource to be mapped
# + Returns a CCDA Consent resource
function customMappingConsent(international401:Consent fhirConsent) returns r3:Consent => {
    id: from var identifierItem in fhirConsent.identifier ?: []
        select {
            root: fhirConsent.id,
            extension: identifierItem.value
        },
    statusCode: {
        code: fhirConsent.status
    }
};