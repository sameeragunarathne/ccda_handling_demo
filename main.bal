import ballerina/io;
import ballerina/data.xmldata;
import ballerinax/health.fhir.r4 as r4;
import ballerinax/health.fhir.r4.uscore501;
import ballerinax/health.fhir.r4utils.ccdatofhir;
import ballerinax/health.fhir.r4utils.fhirtoccda;
import ballerinax/health.fhir.r4.international401 as international401;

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

    // Display patient information from CCDA
    displayPatientInfo(patientInfo);

    // Search for patient on Cerner FHIR server using name
    r4:HumanName[]? names = patientInfo.name;
    if names is () {
        io:println("No patient names available for search");
        return;
    }

    string|error cernerPatientId = searchPatientByName(names);
    if cernerPatientId is error {
        io:println("Error searching for patient on Cerner: " + cernerPatientId.message());
        return cernerPatientId;
    }

    // Get patient details from Cerner
    international401:Patient|error cernerPatient = getPatientById(cernerPatientId);
    if cernerPatient is error {
        io:println("Error retrieving patient from Cerner: " + cernerPatient.message());
        return cernerPatient;
    }

    io:println("\n=== Patient Found on Cerner FHIR Server ===");
    string? cernerPatientIdValue = cernerPatient.id;
    if cernerPatientIdValue is string {
        io:println("Cerner Patient ID: " + cernerPatientIdValue);
    }

    // Get AllergyIntolerances for the patient
    uscore501:USCoreAllergyIntolerance[]|error allergies = getAllergyIntolerances(cernerPatientId);
    if allergies is error {
        io:println("Error retrieving allergies: " + allergies.message());
        return allergies;
    }

    // Display allergy information
    displayAllergyIntolerances(allergies);

    //create bundle entries for the allergyIntolerances
    r4:BundleEntry[]? bundleEntries = fhirBundle.entry;
    if bundleEntries is r4:BundleEntry[] {
        foreach uscore501:USCoreAllergyIntolerance allergy in allergies {
            r4:BundleEntry entry = {
                'resource: allergy
            };
            bundleEntries.push(entry);
        }
    }

    fhirtoccda:ContinuityofCareDocumentCCD|r4:FHIRError fhirToCcda = fhirtoccda:fhirToCcda(fhirBundle);
    if fhirToCcda is fhirtoccda:ContinuityofCareDocumentCCD {
        // Convert FHIR Bundle back to CCDA XML
        xml ccdaXml = check xmldata:toXml(fhirToCcda, {textFieldName: "xmlText"});
        io:println("Converted CCDA XML: " + ccdaXml.toString());
        // Optionally, write the CCDA XML to a file
        check io:fileWriteString("./resources/converted_ccda.xml", ccdaXml.toString());
        io:println("CCDA XML written to ./resources/converted_ccda.xml");
    } else {
        io:println("Error converting FHIR to CCDA: " + fhirToCcda.message());
        return fhirToCcda;
    }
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
    io:println("=== Patient Information from CCDA ===");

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