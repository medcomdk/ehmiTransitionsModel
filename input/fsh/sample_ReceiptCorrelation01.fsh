// ============================================================================
// 4. KVITTERING / ACK (MSH Korrelationspost)
// ============================================================================

Instance: ReceiptCorrelation01
InstanceOf: Communication
Title: "Sample flow -MSH Kvitteringskorrelation: EDIFACT ACK -> OIOXML ACK"
Description: "Kobler modtagers kvittering tilbage til OutboundMessageCorrelation01 via inResponseTo"
* status = #completed
* category[0].coding[0].system = "http://medcomehmi.dk"
* category[0].coding[0].code = #Acknowledgement

// Direkte FHIR-korrelation til den oprindelige udgående meddelelse
* inResponseTo[0] = Reference(OutboundMessageCorrelation01)

// Identifier 0: Modtagers oprindelige EDIFACT ACK ID (som refererede til MsgID 2222...)
* identifier[0].type.coding[0].system = "http://medcomehmi.dk"
* identifier[0].type.coding[0].code = #inbound-ack-id
* identifier[0].system = "urn:ietf:rfc:3986"
* identifier[0].value = "urn:uuid:33333333-3333-3333-3333-333333333333"

// Identifier 1: Nyt globalt ID genereret ved konvertering til OIOXML ACK (refererer til OrigMsgID 1111...)
* identifier[1].type.coding[0].system = "http://medcomehmi.dk"
* identifier[1].type.coding[0].code = #outbound-eua-ack-id
* identifier[1].system = "urn:ietf:rfc:3986"
* identifier[1].value = "urn:uuid:44444444-4444-4444-4444-444444444444"

* sender = Reference(ReceiverOrg)
* recipient = Reference(SenderOrg)
* received = "2026-11-26T12:00:12+01:00"

* medium[0].coding[0].system = "http://medcomehmi.dk"
* medium[0].coding[0].code = #EDIFACT
* medium[0].text = "Inbound ACK Format"
* medium[1].coding[0].system = "http://medcomehmi.dk"
* medium[1].coding[0].code = #OIOXML
* medium[1].text = "Outbound EUA ACK Format"

* extension[0].url = "http://medcomehmi.dk"
* extension[0].valueCode = #POSITIVE
* extension[1].url = "http://medcomehmi.dk"
* extension[1].valueBoolean = true
