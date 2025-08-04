import ballerina/io;
import ballerinax/health.fhir.r4 as r4;
import ballerinax/health.fhir.r4.uscore501;
import ballerinax/health.fhir.r4utils.ccdatofhir;

// Configurable file path for the CCDA XML file
configurable string ccdaFilePath = defaultCcdaPath;

public function main() returns error? {
    // Read the CCDA XML file
    string|io:Error ccdaContent = io:fileReadString(ccdaFilePath);
    if ccdaContent is io:Error {
        io:println("Error reading CCDA file: " + ccdaContent.message());
        return ccdaContent;
    }

    // Parse the string content to XML
    xml|error xmlContent = xml:fromString(ccdaContent);
    if xmlContent is error {
        io:println("Error parsing XML content: " + xmlContent.message());
        return xmlContent;
    }

    // Convert CCDA to FHIR Bundle
    r4:Bundle|r4:FHIRError fhirBundle = ccdatofhir:ccdaToFhir(xmlContent);
    if fhirBundle is r4:FHIRError {
        io:println("Error converting CCDA to FHIR: " + fhirBundle.message());
        return fhirBundle;
    }

    // Extract patient information from the bundle
    PatientInfo? patientInfo = extractPatientInfo(fhirBundle);
    if patientInfo is () {
        io:println("No patient information found in the FHIR bundle");
        return;
    }

    // Display patient information
    displayPatientInfo(patientInfo);
}

// Function to extract patient information from FHIR Bundle
function extractPatientInfo(r4:Bundle bundle) returns PatientInfo? {
    r4:BundleEntry[]? entries = bundle.entry;
    if entries is () {
        return ();
    }

    foreach r4:BundleEntry entry in entries {
        anydata resourceData = entry?.'resource;
        if resourceData is () {
            continue;
        }

        if resourceData is uscore501:USCorePatientProfile {
            PatientInfo patientInfo = {
                id: resourceData.id,
                name: resourceData.name
            };

            return patientInfo;
        }
    }

    return ();
}

// Function to display patient information
function displayPatientInfo(PatientInfo patientInfo) {
    io:println("=== Patient Information ===");

    string? patientId = patientInfo.id;
    if patientId is string {
        io:println("Patient ID: " + patientId);
    }

    r4:HumanName[]? names = patientInfo.name;
    if names is r4:HumanName[] {
        foreach r4:HumanName humanName in names {
            io:println("--- Name Information ---");

            string? text = humanName.text;
            if text is string {
                io:println("Full Name: " + text);
            }

            string? family = humanName.family;
            if family is string {
                io:println("Family Name: " + family);
            }

            string[]? given = humanName.given;
            if given is string[] {
                string givenNames = string:'join(" ", ...given);
                io:println("Given Names: " + givenNames);
            }

            string[]? prefix = humanName.prefix;
            if prefix is string[] {
                string prefixes = string:'join(" ", ...prefix);
                io:println("Prefix: " + prefixes);
            }

            string[]? suffix = humanName.suffix;
            if suffix is string[] {
                string suffixes = string:'join(" ", ...suffix);
                io:println("Suffix: " + suffixes);
            }
        }
    }
}
