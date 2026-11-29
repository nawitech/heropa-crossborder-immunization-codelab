### Register a child and record a card

**Setting:** community. **Actor:** community health worker (Vilay). **Where:** a phone, possibly offline.

Vilay meets Khamla in Village 04. Khamla has Somsak's digital vaccination card from Taifafeki. Vilay registers him and records what is on the card.

| # | Step | What the app does | FHIR |
|---|---|---|---|
| 1 | Sign in | The sign-in service checks the user. The app learns who she is and which team she belongs to. | `Practitioner`, `PractitionerRole`, `CareTeam` |
| 2 | Open the registration form | The app loads the form from configuration. It needs no connection. | `Questionnaire` |
| 3 | Fill in the form | Vilay enters the child's name, sex and date of birth. | `QuestionnaireResponse` |
| 4 | Save | The app extracts a Patient from the answers using the form's own template. No separate mapping code is needed. | `Patient` |
| 5 | See the schedule | The app reads the infant schedule and works out when each dose is due from the date of birth. | `PlanDefinition` |
| 6 | Scan the card | The phone camera reads the card's QR code. The app checks the signature against the trust list and checks the name and date of birth match the registered child. A card for a different child is refused. | HC1 card, trust list |
| 7 | Record the doses | Each vaccine on the card is translated to its Onesa dose. Every dose found is saved as given. Doses already recorded are skipped. | `ConceptMap`, `Immunization` |
| 8 | Sync | Everything is held on the phone first. When there is signal, the phone sends it to the server and pulls what others have added. | `Patient`, `Immunization` |

### What to notice

- **Capture and extraction are one design.** The form says what to ask and how the answers become a Patient. Change the form, and the extraction follows.
- **Nothing waits for the network.** Steps 1 to 7 work with no connection. Only step 8 needs one.
- **A card can be wrong.** Step 6 is where a tampered card or the wrong child's card is stopped.

### What you should end up with

Somsak, registered as a Patient, with two Immunizations from his birth day. These are the example instances in this guide:

- [Somsak](Patient-somsak.html)
- [Hepatitis B, birth dose](Immunization-somsak-hepb-bd.html)
- [BCG](Immunization-somsak-bcg.html)
