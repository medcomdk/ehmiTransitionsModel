// ============================================================================
// 3. UDGÅENDE MEDDELELSE (MSH Korrelationspost)
// ============================================================================

Instance: OutboundMessageCorrelation01
InstanceOf: Communication
Title: "Sample flow -MSH Korrelation: OIOXML -> EDIFACT"
Description: "Holder styr på både OrigMsgID (internt) og konverteret MsgID (eksternt)"
* status = #completed // Har gennemløbet preparation -> in-progress -> completed
* category[0].coding[0].system = "http://medcomehmi.dk"
* category[0].coding[0].code = #BusinessMessage

// Identifier 0: Oprindeligt ID fra Sender EUA (forlader aldrig afsender)
* identifier[0].type.coding[0].system = "http://medcomehmi.dk"
* identifier[0].type.coding[0].code = #orig-msg-id
* identifier[0].system = "urn:ietf:rfc:3986"
* identifier[0].value = "urn:uuid:11111111-1111-1111-1111-111111111111"

// Identifier 1: Nyt globalt ID genereret ved konvertering til EDIFACT (det eneste modtager kender)
* identifier[1].type.coding[0].system = "http://medcomehmi.dk"
* identifier[1].type.coding[0].code = #outbound-msg-id
* identifier[1].system = "urn:ietf:rfc:3986"
* identifier[1].value = "urn:uuid:22222222-2222-2222-2222-222222222222"

* sender = Reference(SenderOrg)
* recipient = Reference(ReceiverOrg)
* sent = "2026-11-26T12:00:05+01:00"

// Angiver både kildeformat (EUA) og målformat (Public)
* medium[0].coding[0].system = "http://medcomehmi.dk"
* medium[0].coding[0].code = #OIOXML
* medium[0].text = "Sender EUA Format"
* medium[1].coding[0].system = "http://medcomehmi.dk"
* medium[1].coding[0].code = #EDIFACT
* medium[1].text = "Receiver Public Format"

// Extensions til endpoint-routing og konverteringsflag
* extension[0].url = "http://medcomehmi.dk"
* extension[0].valueReference = Reference(SenderBackendOioxmlEndpoint)
* extension[1].url = "http://medcomehmi.dk"
* extension[1].valueReference = Reference(ReceiverPublicEdifactEndpoint)
* extension[2].url = "http://medcomehmi.dk"
* extension[2].valueBoolean = true
