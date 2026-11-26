// ============================================================================
// 5. PROVENANCE (EDS Hændelse & ID-derivation ved konvertering)
// ============================================================================

Instance: ProvenanceMessageConversion01
InstanceOf: Provenance
Title: "Sample flow -EDS & Konverteringshændelse hos Sender MSH"
Description: "Dokumenterer konvertering fra OrigMsgID (1111...) til MsgID (2222...)"
* target[0] = Reference(OutboundMessageCorrelation01)
* occurredDateTime = "2026-11-26T12:00:04+01:00"
* recorded = "2026-11-26T12:00:04.250+01:00"
* activity.coding[0].system = "http://medcomehmi.dk"
* activity.coding[0].code = #converted

// Stationen der udførte handlingen (MSH)
* agent[0].type.coding[0].system = "http://medcomehmi.dk"
* agent[0].type.coding[0].code = #MSH
* agent[0].who = Reference(SenderOrg)

// Kilde-ID før konvertering (OrigMsgID)
* entity[0].role = #source
* entity[0].what.identifier.system = "urn:ietf:rfc:3986"
* entity[0].what.identifier.value = "urn:uuid:11111111-1111-1111-1111-111111111111"

// Afledt ID efter konvertering (MsgID)
* entity[1].role = #derivation
* entity[1].what.identifier.system = "urn:ietf:rfc:3986"
* entity[1].what.identifier.value = "urn:uuid:22222222-2222-2222-2222-222222222222"
