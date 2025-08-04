import ballerinax/health.fhir.r4 as r4;

// Type definition for patient information
public type PatientInfo record {|
    string id?;
    r4:HumanName[] name?;
|};