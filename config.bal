// Configuration file for CCDA processing

// Default CCDA file path - can be overridden via Config.toml
configurable string defaultCcdaPath = "./resources/patient_tim_ccda.xml";

// Cerner FHIR server configuration
configurable string cernerFhirBaseUrl = "https://fhir-ehr-code.cerner.com/r4/ec2458f2-1e24-41c8-b71b-0e701af7583d";
configurable string cernerClientId = "977f278f-eb3f-411e-b2ff-16c554501d69";
configurable string cernerClientSecret = "AW0nwz9LqNrb_pTzxUHsbqey1f0bzRv_";
configurable string cernerTokenUrl = "https://authorization.cerner.com/tenants/ec2458f2-1e24-41c8-b71b-0e701af7583d/protocols/oauth2/profiles/smart-v1/token";