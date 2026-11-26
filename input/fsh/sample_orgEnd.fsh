// ============================================================================
// 1. ORGANISATIONER (Afsender EUA-tenant & Modtager)
// ============================================================================

Instance: SenderOrg
InstanceOf: Organization
Title: "Sample flow -Sender Sundhedsenhed (Lokal EUA Tenant)"
Description: "Afsenderorganisation med SOR-id og GLN i EER"
* active = true
* name = "Sender Sundhedsenhed"
* identifier[0].system = "urn:oid:1.2.208.176.1.1" // SOR-id
* identifier[0].value = "1122334455"
* identifier[1].system = "https://gs1.org"
* identifier[1].value = "5790000111111"
* extension[0].url = "http://medcomehmi.dk"
* extension[0].valueBoolean = true

Instance: ReceiverOrg
InstanceOf: Organization
Title: "Sample flow -Modtager Sundhedsenhed"
Description: "Modtagerorganisation i EER"
* active = true
* name = "Modtager Sundhedsenhed"
* identifier[0].system = "urn:oid:1.2.208.176.1.1" // SOR-id
* identifier[0].value = "9988776655"
* identifier[1].system = "https://gs1.org"
* identifier[1].value = "5790000222222"

// ============================================================================
// 2. ENDPOINTS (Sender Backend OIOXML & Modtager Public EDIFACT)
// ============================================================================

Instance: SenderBackendOioxmlEndpoint
InstanceOf: Endpoint
Title: "Sample flow -S_BE_OIOXML - Sender Backend Endpoint"
Description: "Internt backend endpoint mod Sender EUA for OIOXML"
* status = #active
* managingOrganization = Reference(SenderOrg)
* connectionType.system = "http://medcomehmi.dk"
* connectionType.code = #backend
* payloadType[0].coding[0].system = "http://medcomehmi.dk"
* payloadType[0].coding[0].code = #OIOXML
* identifier[0].system = "http://medcomehmi.dk"
* identifier[0].value = "5790000111111"
* address = "https://sender.dk"

Instance: ReceiverPublicEdifactEndpoint
InstanceOf: Endpoint
Title: "Sample flow -R_PUB_EDIFACT - Modtager Public Endpoint"
Description: "Offentligt eDelivery endpoint for Modtager (EDIFACT)"
* status = #active
* managingOrganization = Reference(ReceiverOrg)
* connectionType.system = "http://medcomehmi.dk"
* connectionType.code = #eDelivery
* payloadType[0].coding[0].system = "http://medcomehmi.dk"
* payloadType[0].coding[0].code = #EDIFACT
* identifier[0].system = "urn:oid:1.2.208.176.1.1"
* identifier[0].value = "5790000222222"
* address = "https://receiver.dk"
