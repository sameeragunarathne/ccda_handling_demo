import ballerinax/health.clients.fhir;
import ballerinax/health.fhir.r4.international401 as international401;
import ballerinax/health.fhir.r4 as r4;
import ballerina/io;
import ballerinax/health.fhir.r4.uscore501;

// Function to search for patient on Cerner FHIR server using name
public function searchPatientByName(r4:HumanName[] names) returns string|error {
    if names.length() == 0 {
        return error("No names provided for patient search");
    }

    // Use the first name for search
    r4:HumanName firstName = names[0];
    
    // Prepare search parameters
    map<string[]> searchParams = {};
    if firstName.family is () {
        return error("Family name is required for patient search");
    }
    string? family = firstName.family;
    if family is string {
        searchParams["family"] = [family];
    }
    
    string[]? given = firstName.given;
    if given is string[] && given.length() > 0 {
        searchParams["given"] = [given[0]];
    }

    // Search for patients
    fhir:FHIRResponse|fhir:FHIRError searchResult = cernerFhirClient->search("Patient", searchParameters = searchParams);
    
    if searchResult is fhir:FHIRError {
        return error("Error searching for patient: " + searchResult.message());
    }

    // Parse search results
    json|xml resourceData = searchResult.'resource;
    if resourceData is json {
        json|error bundleData = resourceData;
        if bundleData is error {
            return error("Error parsing search results");
        }

        // Extract patient ID from bundle
        json|error entryData = bundleData.entry;
        if entryData is json[] && entryData.length() > 0 {
            json firstEntry = entryData[0];
            json|error resourceEntry = firstEntry.'resource;
            if resourceEntry is json {
                json|error patientId = resourceEntry.id;
                if patientId is string {
                    io:println("Found patient with ID: " + patientId);
                    return patientId;
                }
            }
        }
    }

    return error("No matching patient found");
}

// Function to get patient details by ID
public function getPatientById(string patientId) returns international401:Patient|error {
    fhir:FHIRResponse|fhir:FHIRError patientResult = cernerFhirClient->getById("Patient", patientId);
    
    if patientResult is fhir:FHIRError {
        return error("Error retrieving patient: " + patientResult.message());
    }

    json|xml resourceData = patientResult.'resource;
    if resourceData is json {
        international401:Patient|error patient = resourceData.cloneWithType(international401:Patient);
        if patient is international401:Patient {
            return patient;
        }
        return error("Error converting patient data");
    }

    return error("Invalid patient resource format");
}

// Function to get AllergyIntolerances for a patient
public function getAllergyIntolerances(string patientId) returns uscore501:USCoreAllergyIntolerance[]|error {
    // Search for AllergyIntolerances by patient reference
    map<string[]> searchParams = {
        "patient": [patientId]
    };



    fhir:FHIRResponse|fhir:FHIRError allergyResult = cernerFhirClient->search("AllergyIntolerance", searchParameters = searchParams);

    if allergyResult is fhir:FHIRError {
        return error("Error retrieving allergies: " + allergyResult.message());
    }

    json|xml resourceData = allergyResult.'resource;
    if resourceData is json {
        json|error bundleData = resourceData;
        if bundleData is error {
            return error("Error parsing allergy results");
        }

        uscore501:USCoreAllergyIntolerance[] allergies = [];

        json|error entryData = bundleData.entry;
        if entryData is json[] {
            foreach json entry in entryData {
                json|error resourceEntry = entry.'resource;
                if resourceEntry is json {
                    uscore501:USCoreAllergyIntolerance|error allergy = resourceEntry.cloneWithType(uscore501:USCoreAllergyIntolerance);
                    if allergy is uscore501:USCoreAllergyIntolerance {
                        allergies.push(allergy);
                    }
                }
            }
        }

        return allergies;
    }

    return error("Invalid allergy resource format");
}

// Function to display allergy information
public function displayAllergyIntolerances(international401:AllergyIntolerance[] allergies) {
    io:println("\n=== Allergy Intolerances ===");
    
    if allergies.length() == 0 {
        io:println("No allergies found for this patient.");
        return;
    }

    foreach international401:AllergyIntolerance allergy in allergies {
        io:println("--- Allergy Information ---");
        
        string? allergyId = allergy.id;
        if allergyId is string {
            io:println("Allergy ID: " + allergyId);
        }

        r4:CodeableConcept? code = allergy.code;
        if code is r4:CodeableConcept {
            string? text = code.text;
            if text is string {
                io:println("Allergen: " + text);
            }
        }

        r4:CodeableConcept? clinicalStatus = allergy.clinicalStatus;
        if clinicalStatus is r4:CodeableConcept {
            string? statusText = clinicalStatus.text;
            if statusText is string {
                io:println("Clinical Status: " + statusText);
            }
        }

        r4:CodeableConcept? verificationStatus = allergy.verificationStatus;
        if verificationStatus is r4:CodeableConcept {
            string? verificationText = verificationStatus.text;
            if verificationText is string {
                io:println("Verification Status: " + verificationText);
            }
        }

        io:println("");
    }
}