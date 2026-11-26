# MSH Husholdning, Formatkonvertering og Beskedudveksling (EHMI)

Denne side beskriver arkitekturen, ansvarsfordelingen og datamodellen for **MSH Husholdning** i EHMI-infrastrukturen. Formålet med husholdningsmekanismen er at håndtere formatkonvertering, globalt unikke meddelelsesidentifikatorer og korrelation mellem udgående forretningsmeddelelser og indgående kvitteringer (ACK) på tværs af formaterne **EDIFACT**, **OIOXML** og **FHIR**.

---

## 1. Arkitektoniske principper og ansvarsfordeling

I EHMI-udvekslingen gælder følgende grundlæggende regler mellem afsender- og modtagerorganisationen:

1. **Afsenderens konverteringsforpligtelse:** Det er altid afsenderorganisationen (specifikt **Sender MSH**), der har ansvaret for at konvertere meddelelsen til det format, som modtagerorganisationen understøtter på sit offentlige endpoint i EER.
2. **Adresseringsopslag via EAS og EER:** **Sender EUA** (End User Application) slår modtageren op i **EAS** (EHMI Addressing Service), som henter modtagerens `public`-endpoint-oplysninger fra **EER** (EHMI Endpoint Register) og returnerer dem til EUA. Disse oplysninger videregives sammen med meddelelsen til **Sender MSH**.
3. **EER vs. SMP:**
   * **EUA** repræsenterer organisationens interne `backend`-endpoints.
   * **MSH** (Message Service Handler) repræsenterer organisationens `public`-endpoints i **EER** og udfører selve formatkonverteringen samt husholdningsstyringen.
   * **AP** (Access Point) repræsenterer organisationens SMP-kapabiliteter og eksponerer de samme `public`-endpoints i **SMP** (Service Metadata Publisher) for eDelivery-transporten.
4. **Modtagerens vurdering:** Når **Modtager MSH** modtager en besked fra sit AP, slår den op i **EER** for at verificere formatet på sit eget tilknyttede `backend`-endpoint og afgør ud fra dette, om yderligere intern konvertering er påkrævet, før beskeden afleveres til **Modtager EUA**.
5. **Globalt unikke identifikatorer og ID-skift ved konvertering:**
   * Alle meddelelses- og kvitteringsidentifikatorer skal være globalt unikke.
   * Hvis et oprindeligt format konverteres til et nyt format, **skal** der tildeles en ny globalt unik identifier (`MsgID` hhv. `ConvAckID`).
   * **Modtageren kender aldrig afsenderens lokale `OrigMsgID`** – modtageren ser udelukkende det modtagne `MsgID` og udsteder sin kvittering (`AckID`) med reference til dette `MsgID`.
   * Kun **Sender MSH** kender koblingen mellem `OrigMsgID` og `MsgID` via sit lokale husholdningslager.

---

## 2. Sekvensdiagrammer: 3 × 3 Formatmatrix

Nedenstående 9 sekvensdiagrammer dækker alle kombinationer mellem afsenderens EUA-format og modtagerens understøttede public-format. I alle diagrammer vises udelukkende den applikative/forretningsmæssige kvittering fra **Modtager EUA** (teknisk AS4-transportkvittering og `ehmiSBDH` er udeladt).

### Gruppe A: Modtager understøtter kun EDIFACT (`urn:oid:1.2.208.176.1.1`)

#### 2.1 Afsender (EDIFACT) → Modtager (EDIFACT)
Direkte formatmatch. `Sender MSH` registrerer korrelationen i husholdningslageret uden at konvertere eller skifte identifier (`MsgID = OrigMsgID`). Kvitteringen returneres uændret til `S_BE_EDIFACT`.

**1. Afsender (EDIFACT) til Modtager (EDIFACT)**

<img src="endpoints-seqdia-m_edi-s_edi.svg" style="max-width: 100%; height: auto;">


#### 2.2 Afsender (OIOXML) → Modtager (EDIFACT)
`Sender MSH` konverterer OIOXML til EDIFACT, tildeler et nyt globalt `MsgID` og gemmer koblingen `MsgID ↔ OrigMsgID` i husholdningslageret. Ved returkvittering konverteres EDIFACT ACK tilbage til OIOXML ACK med nyt `ConvAckID` og genskabt `Ref: OrigMsgID`.

**2. Afsender (OIOXML) til Modtager (EDIFACT)**

<img src="endpoints-seqdia-m_edi-s_oioxml.svg" style="max-width: 100%; height: auto;">

#### 2.3 Afsender (FHIR) → Modtager (EDIFACT)
`Sender MSH` konverterer FHIR til EDIFACT med nyt globalt `MsgID`. Ved modtagelse af modtagerens EDIFACT ACK slår MSH op på `Ref: MsgID` og konverterer kvitteringen tilbage til FHIR ACK (`ConvAckID`, `Ref: OrigMsgID`).

**3. Afsender (FHIR) til Modtager (EDIFACT)**

<img src="endpoints-seqdia-m_edi-s_fhir.svg" style="max-width: 100%; height: auto;">

---

### Gruppe B: Modtager understøtter kun OIOXML (`.../CodeSystem/gln-oioxml`)

#### 2.4 Afsender (EDIFACT) → Modtager (OIOXML)
`Sender MSH` konverterer EDIFACT til OIOXML med nyt `MsgID`. Modtagers OIOXML ACK konverteres ved retur tilbage til EDIFACT ACK (`ConvAckID`, `Ref: OrigMsgID`) og leveres på `S_BE_EDIFACT`.

**4. Afsender (EDIFACT) til Modtager (OIOXML)**

<img src="endpoints-seqdia-m_oioxml-s_edi.svg" style="max-width: 100%; height: auto;">

#### 2.5 Afsender (OIOXML) → Modtager (OIOXML)
Direkte formatmatch. Ingen konvertering eller ID-skift på hverken meddelelse eller kvittering.

**5. Afsender (OIOXML) til Modtager (OIOXML)**

<img src="endpoints-seqdia-m_oioxml-s_oioxml.svg" style="max-width: 100%; height: auto;">

#### 2.6 Afsender (FHIR) → Modtager (OIOXML)
`Sender MSH` konverterer FHIR til OIOXML med nyt `MsgID`. Modtagers OIOXML ACK konverteres tilbage til FHIR ACK (`ConvAckID`, `Ref: OrigMsgID`) og leveres på `S_BE_FHIR`.

**6. Afsender (FHIR) til Modtager (OIOXML)**

<img src="endpoints-seqdia-m_oioxml-s_fhir.svg" style="max-width: 100%; height: auto;">

---

### Gruppe C: Modtager understøtter kun FHIR (`https://gs1.org`)

#### 2.7 Afsender (EDIFACT) → Modtager (FHIR)
`Sender MSH` konverterer EDIFACT til FHIR med nyt `MsgID`. Modtagers FHIR ACK konverteres tilbage til EDIFACT ACK (`ConvAckID`, `Ref: OrigMsgID`) og leveres på `S_BE_EDIFACT`.

**7. Afsender (EDIFACT) til Modtager (FHIR)**

<img src="endpoints-seqdia-m_fhir-s_edi.svg" style="max-width: 100%; height: auto;">

#### 2.8 Afsender (OIOXML) → Modtager (FHIR)
`Sender MSH` konverterer OIOXML til FHIR med nyt `MsgID`. Modtagers FHIR ACK konverteres tilbage til OIOXML ACK (`ConvAckID`, `Ref: OrigMsgID`) og leveres på `S_BE_OIOXML`.

**8. Afsender (OIOXML) til Modtager (FHIR)**

<img src="endpoints-seqdia-m_fhir-s_oioxml.svg" style="max-width: 100%; height: auto;">

#### 2.9 Afsender (FHIR) → Modtager (FHIR)
Direkte formatmatch. Ingen konvertering eller ID-skift på hverken meddelelse eller kvittering.

**9. Afsender (FHIR) til Modtager (FHIR)**

<img src="endpoints-seqdia-m_fhir-s_fhir.svg" style="max-width: 100%; height: auto;">

---

## 3. Datamodel for MSH Husholdning (FHIR R4)

Husholdningsmodellen kan repræsenteres direkte ved hjælp af standard **HL7 FHIR R4**-ressourcer, så MSH'en kan genbruge EER's ressourcestruktur uden oversættelseslag:

**MSH Husholdning FHIR Ressourcemodel**

<img src="msh-housekeeping-fhir-model.svg" style="max-width: 100%; height: auto;">

### Oversigt over FHIR-ressourcer i husholdningen

| Ressource | Funktion i MSH Husholdning | Centrale elementer |
| :--- | :--- | :--- |
| **`Organization`** | Repræsenterer både lokale EUA-tenants (`isLocalTenant = true`) og eksterne modtagerorganisationer. | `identifier[]` (SOR-id, CVR, GLN med respektive `system`-URI'er), `name`, `active`. |
| **`Endpoint`** | Repræsenterer organisationens `backend`- og `public`-endpoints. Adskiller endpointets tekniske URL fra dets identifikatorer. | `managingOrganization`, `connectionType` (`backend` / `eDelivery`), `payloadType` (`EDIFACT`, `OIOXML`, `FHIR`), `identifier[]`, `address`. |
| **`Communication`** *(Outbound)* | Hovedpost for den udgående forretningsmeddelelse. | `identifier[]` (indeholder både `origMsgId` og `outboundMsgId`), `sender`, `recipient`, `medium[]` (kilde- og målformat), samt extensions til `senderBackendEndpoint`, `receiverPublicEndpoint` og `isConverted`. |
| **`Communication`** *(Receipt / ACK)* | Hovedpost for den modtagne og eventuelt konverterede forretningskvittering. | `inResponseTo` (peger på udgående `Communication`), `identifier[]` (indeholder både `inboundAckId` og `outboundEuaAckId`), `medium[]`, `ackOutcome` (`POSITIVE` / `NEGATIVE`). |
| **`Provenance`** | Dokumenterer formatkonverteringer (ID-derivation) og fungerer som datagrundlag for **EHMI Delivery Status (EDS)**. | `target` (`Reference(Communication)`), `activity` (`received`, `converted`, `delivered`, `error`), `agent` (`EUA`, `MSH`, `AP`), `entity` (`role = source` for oprindeligt ID og `role = derivation` for nyt ID). |

---

## 4. Tilstandsmodel (State Machine)

Livscyklussen for en meddelelse og dens tilhørende kvittering i MSH Husholdning følger nedenstående tilstandsmaskine, som mapper direkte til `Communication.status`:

**MSH Husholdning Tilstandsdiagram**

<img src="msh-state-machine.svg" style="max-width: 100%; height: auto;">

1. **`ModtagetFraEUA` (`status = preparation`):** `Sender MSH` modtager meddelelsen fra `Sender EUA`, validerer at `OrigMsgID` er globalt unikt, og registrerer afsenderorganisation og backend-endpoint.
2. **`FormatVurdering`:** MSH sammenligner EUA-formatet med modtagerens public-format fra EER.
   * *Ved forskelligt format:* Tilstanden skifter til **`KonverteretTilModtagerFormat`**, hvor payloaden konverteres, et nyt globalt `MsgID` tildeles, korrelationen `MsgID ↔ OrigMsgID` gemmes, og en `Provenance`-ressource (`derivation`) oprettes.
   * *Ved ens format:* Meddelelsen bevarer `MsgID = OrigMsgID` og går direkte videre.
3. **`KlarTilAP` → `OverdragetTilAP` (`status = in-progress`):** Meddelelsen overdrages til `Sender AP`, som slår modtagerens kapabilitet op i SMP og afsender beskeden over eDelivery.
4. **`AfventerKvittering` (`status = in-progress`):** Meddelelsen er leveret til modtageren (`EDS: ehmi-delivered`), og MSH afventer den applikative kvittering.
5. **`KvitteringModtaget` → `KvitteringsFormatVurdering`:** Når `Modtager EUA` sender sin kvittering (`AckID`, `Ref: MsgID`), slår MSH `Ref: MsgID` op i husholdningslageret og finder det oprindelige `OrigMsgID` samt afsenderens `backend`-endpoint.
   * *Ved forskelligt format:* Kvitteringen konverteres til afsenderens EUA-format med et nyt globalt `ConvAckID` og reference til `OrigMsgID` (**`KvitteringKonverteret`**).
6. **`Afsluttet` (`status = completed`):** Kvitteringen er leveret til `Sender EUA` på det korrekte `backend`-endpoint (`S_BE_*`).
7. **`Fejlet` (`status = entered-in-error` / `not-done`):** Enhver validerings-, konverterings-, transport- eller korrelationsfejl fører til fejltilstand og logges i `Provenance` / EDS.

---

## 5. Eksempelflow i FHIR Shorthand (FSH)

Nedenstående eksempel gennemspiller et komplet konverteringsflow svarende til **Sekvensdiagram 2.2 (OIOXML → EDIFACT)**:

* **Afsender (`SenderOrg`):** Sender en OIOXML-meddelelse med `OrigMsgID = urn:uuid:11111111-1111-1111-1111-111111111111`.
• Konvertering hos Sender MSH: Konverteres til EDIFACT med det nye globalt unikke MsgID = urn:uuid:22222222-2222-2222-2222-222222222222.
• Kvittering fra Modtager (ReceiverOrg): Modtageren udsteder en EDIFACT ACK (AckID = urn:uuid:33333333-3333-3333-3333-333333333333) med reference til 2222....
• Returkonvertering hos Sender MSH: Konverteres tilbage til OIOXML ACK (ConvAckID = urn:uuid:44444444-4444-4444-4444-444444444444) med reference til afsenderens oprindelige 1111....

## 5.1 Organisationer og Endpoints

```fsh
Instance: SenderOrg
InstanceOf: Organization
Title: "Sender Sundhedsenhed (Lokal EUA Tenant)"
Description: "Afsenderorganisation med SOR-id og GLN i EER"
• active = true
• name = "Sender Sundhedsenhed"
• identifier[0].system = "urn:oid:1.2.208.176.1.1"
• identifier[0].value = "1122334455"
• identifier[1].system = "gs1.org"
• identifier[1].value = "5790000111111"
• extension[0].url = "medcomehmi.dk"
• extension[0].valueBoolean = true
Instance: ReceiverOrg
InstanceOf: Organization
Title: "Modtager Sundhedsenhed"
Description: "Modtagerorganisation i EER"
• active = true
• name = "Modtager Sundhedsenhed"
• identifier[0].system = "urn:oid:1.2.208.176.1.1"
• identifier[0].value = "9988776655"
• identifier[1].system = "gs1.org"
• identifier[1].value = "5790000222222"

Instance: SenderBackendOioxmlEndpoint
InstanceOf: Endpoint
Title: "S_BE_OIOXML - Sender Backend Endpoint"
Description: "Internt backend endpoint mod Sender EUA for OIOXML"
• status = #active
• managingOrganization = Reference(SenderOrg)
• connectionType.system = "medcomehmi.dk"
• connectionType.code = #backend
• payloadType.coding.system = "medcomehmi.dk"
• payloadType.coding.code = #OIOXML
• identifier[0].system = "medcomehmi.dk"
• identifier[0].value = "5790000111111"
• address = "sender.dk"

Instance: ReceiverPublicEdifactEndpoint
InstanceOf: Endpoint
Title: "R_PUB_EDIFACT - Modtager Public Endpoint"
Description: "Offentligt eDelivery endpoint for Modtager (EDIFACT)"
• status = #active
• managingOrganization = Reference(ReceiverOrg)
• connectionType.system = "medcomehmi.dk"
• connectionType.code = #eDelivery
• payloadType.coding.system = "medcomehmi.dk"
• payloadType.coding.code = #EDIFACT
• identifier[0].system = "urn:oid:1.2.208.176.1.1"
• identifier[0].value = "5790000222222"
• address = "receiver.dk"
```

## 5.2 Udgående Meddelelseskorrelation (Communication)

```fsh
Instance: OutboundMessageCorrelation01
InstanceOf: Communication
Title: "MSH Korrelation: OIOXML -> EDIFACT"
Description: "Holder styr på både OrigMsgID (internt) og konverteret MsgID (eksternt)"
• status = #completed
• category.coding.system = "medcomehmi.dk"
• category.coding.code = #BusinessMessage
// Identifier 0: Oprindeligt ID fra Sender EUA (forlader aldrig afsender)
• identifier[0].type.coding.system = "medcomehmi.dk"
• identifier[0].type.coding.code = #orig-msg-id
• identifier[0].system = "urn:ietf:rfc:3986"
• identifier[0].value = "urn:uuid:11111111-1111-1111-1111-111111111111"
// Identifier 1: Nyt globalt ID genereret ved konvertering til EDIFACT (det eneste modtager kender)
• identifier[1].type.coding.system = "medcomehmi.dk"
• identifier[1].type.coding.code = #outbound-msg-id
• identifier[1].system = "urn:ietf:rfc:3986"
• identifier[1].value = "urn:uuid:22222222-2222-2222-2222-222222222222"
• sender = Reference(SenderOrg)
• recipient = Reference(ReceiverOrg)
• sent = "2026-11-26T12:00:05+01:00"
• medium[0].coding.system = "medcomehmi.dk"
• medium[0].coding.code = #OIOXML
• medium[0].text = "Sender EUA Format"
• medium[1].coding.system = "medcomehmi.dk"
• medium[1].coding.code = #EDIFACT
• medium[1].text = "Receiver Public Format"
• extension[0].url = "medcomehmi.dk"
• extension[0].valueReference = Reference(SenderBackendOioxmlEndpoint)
• extension[1].url = "medcomehmi.dk"
• extension[1].valueReference = Reference(ReceiverPublicEdifactEndpoint)
• extension[2].url = "medcomehmi.dk"
• extension[2].valueBoolean = true
```

## 5.3 Indgående og Konverteret Kvittering (Communication)

```fsh
Instance: ReceiptCorrelation01
InstanceOf: Communication
Title: "MSH Kvitteringskorrelation: EDIFACT ACK -> OIOXML ACK"
Description: "Kobler modtagers kvittering tilbage til OutboundMessageCorrelation01 via inResponseTo"
• status = #completed
• category.coding.system = "medcomehmi.dk"
• category.coding.code = #Acknowledgement
• inResponseTo = Reference(OutboundMessageCorrelation01)
// Identifier 0: Modtagers oprindelige EDIFACT ACK ID (som refererede til MsgID 2222...)
• identifier[0].type.coding.system = "medcomehmi.dk"
• identifier[0].type.coding.code = #inbound-ack-id
• identifier[0].system = "urn:ietf:rfc:3986"
• identifier[0].value = "urn:uuid:33333333-3333-3333-3333-333333333333"
// Identifier 1: Nyt globalt ID genereret ved konvertering til OIOXML ACK (refererer til OrigMsgID 1111...)
• identifier[1].type.coding.system = "medcomehmi.dk"
• identifier[1].type.coding.code = #outbound-eua-ack-id
• identifier[1].system = "urn:ietf:rfc:3986"
• identifier[1].value = "urn:uuid:44444444-4444-4444-4444-444444444444"
• sender = Reference(ReceiverOrg)
• recipient = Reference(SenderOrg)
• received = "2026-11-26T12:00:12+01:00"
• medium[0].coding.system = "medcomehmi.dk"
• medium[0].coding.code = #EDIFACT
• medium[0].text = "Inbound ACK Format"
• medium[1].coding.system = "medcomehmi.dk"
• medium[1].coding.code = #OIOXML
• medium[1].text = "Outbound EUA ACK Format"
• extension[0].url = "medcomehmi.dk"
• extension[0].valueCode = #POSITIVE
• extension[1].url = "medcomehmi.dk"
• extension[1].valueBoolean = true
```

## 5.4 Konverterings- og EDS-sporbarhed (Provenance)

```fsh
Instance: ProvenanceMessageConversion01
InstanceOf: Provenance
Title: "EDS & Konverteringshændelse hos Sender MSH"
Description: "Dokumenterer konvertering fra OrigMsgID (1111...) til MsgID (2222...)"
• target = Reference(OutboundMessageCorrelation01)
• occurredDateTime = "2026-11-26T12:00:04+01:00"
• recorded = "2026-11-26T12:00:04.250+01:00"
• activity.coding.system = "medcomehmi.dk"
• activity.coding.code = #converted
• agent[0].type.coding.system = "medcomehmi.dk"
• agent[0].type.coding.code = #MSH
• agent[0].who = Reference(SenderOrg)
// Kilde-ID før konvertering (OrigMsgID)
• entity[0].role = #source
• entity[0].what.identifier.system = "urn:ietf:rfc:3986"
• entity[0].what.identifier.value = "urn:uuid:11111111-1111-1111-1111-111111111111"
// Afledt ID efter konvertering (MsgID)
• entity[1].role = #derivation
• entity[1].what.identifier.system = "urn:ietf:rfc:3986"
• entity[1].what.identifier.value = "urn:uuid:22222222-2222-2222-2222-222222222222"
```
