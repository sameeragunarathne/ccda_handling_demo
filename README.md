# CCDA Handling Demo with Ballerina

This project demonstrates how to work with Clinical Document Architecture (CDA) documents, specifically Consolidated CDA (C-CDA) documents, using Ballerina. The application showcases the complete workflow of converting C-CDA to FHIR, enriching patient data from external FHIR servers, and converting back to C-CDA format.

## Project Flow

![CCDA Handling Demo Flow](resources/ccda_handling_demo.png)

## Workflow Description

The application follows a comprehensive healthcare data processing workflow:

### 1. **CCDA Document Processing**
- **Input**: Reads a C-CDA XML document (`patient_tim_ccda.xml`) containing patient clinical information
- **Parsing**: Converts the XML string content into a structured XML format for processing
- **Validation**: Ensures the document structure is valid before proceeding

### 2. **CCDA to FHIR Conversion**
- **Transformation**: Converts the C-CDA document to a FHIR R4 Bundle using Ballerina's `ccdatofhir` utility
- **Resource Extraction**: Extracts patient information from the FHIR Bundle
- **Data Structure**: Creates structured patient data including ID, names, and other demographics

### 3. **External FHIR Server Integration**
- **Patient Search**: Searches for the patient on Cerner's FHIR server using patient name parameters
- **Authentication**: Uses OAuth2 client credentials flow with configured client ID and secret
- **Data Retrieval**: Retrieves comprehensive patient data from the external FHIR server

### 4. **Data Enrichment**
- **Allergy Information**: Fetches AllergyIntolerance resources associated with the patient
- **Bundle Enhancement**: Adds retrieved allergy data to the original FHIR Bundle
- **Clinical Data Augmentation**: Enriches the patient's clinical profile with external data

### 5. **FHIR to CCDA Conversion**
- **Back Conversion**: Converts the enriched FHIR Bundle back to C-CDA format using `fhirtoccda` utility
- **XML Generation**: Transforms the FHIR data structure into valid C-CDA XML format
- **Output**: Saves the enhanced C-CDA document as `converted_ccda.xml`

## Key Features

- **Bidirectional Conversion**: Seamless conversion between C-CDA and FHIR formats
- **External Integration**: Integration with Cerner's FHIR R4 API for real-world healthcare data
- **Data Enrichment**: Enhances patient records with additional clinical information
- **Error Handling**: Comprehensive error handling throughout the workflow
- **Configurable**: Supports configuration through `Config.toml` for different environments

## Technical Components

### Dependencies
- `ballerinax/health.fhir.r4` - FHIR R4 data models
- `ballerinax/health.fhir.r4.uscore501` - US Core FHIR profiles
- `ballerinax/health.fhir.r4utils.ccdatofhir` - C-CDA to FHIR conversion utilities
- `ballerinax/health.fhir.r4utils.fhirtoccda` - FHIR to C-CDA conversion utilities
- `ballerinax/health.clients.fhir` - FHIR client connectivity

### Configuration
The application uses configurable parameters for:
- C-CDA file path
- Cerner FHIR server base URL
- OAuth2 authentication credentials
- Token endpoint URL

### Data Models
- **PatientInfo**: Custom type for patient demographic information
- **FHIR Resources**: Standard FHIR R4 resources (Patient, AllergyIntolerance, Bundle)
- **C-CDA Structure**: Continuity of Care Document (CCD) format

## Use Cases

This demo is particularly valuable for:
- **Healthcare Integration**: Connecting different healthcare systems using standard formats
- **Data Migration**: Converting between C-CDA and FHIR formats for system migrations
- **Clinical Data Exchange**: Facilitating interoperability between healthcare providers
- **Compliance**: Meeting healthcare data exchange standards and requirements

## Getting Started

1. **Prerequisites**: Ensure Ballerina is installed on your system
2. **Configuration**: Update the configuration parameters in `config.bal` or `Config.toml`
3. **Dependencies**: Install required Ballerina packages using `bal build`
4. **Execution**: Run the application with `bal run`

## Output

The application provides detailed console output showing:
- Patient information extracted from the original C-CDA
- Patient search results from Cerner FHIR server
- Allergy intolerance information retrieved from external sources
- Success confirmation of the enhanced C-CDA document generation

This comprehensive workflow demonstrates the power of Ballerina for healthcare data integration and the seamless handling of industry-standard formats like C-CDA and FHIR.
