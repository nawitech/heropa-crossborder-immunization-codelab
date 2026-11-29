### Two short processes

The codelab runs two business processes. Each is a cut-down version of a process in the [full guide](https://worldhealthorganization.github.io/smart-trust-demo/business-processes.html).

| Process | Setting | Actor | Page |
|---|---|---|---|
| Register a child and record a card | Community | Community health worker | [Register at the community](community-registration.html) |
| See the record | Facility | Nurse | [See the record at the facility](facility-view.html) |
| Record a monthly visit | Community | Community health worker | [Monthly visits](routine-visits.html) |

A third page, [Decision logic](decision-logic.html), explains the rules both processes lean on: which dose is due when, and how a vaccine on a foreign card becomes a dose in the Onesa schedule.

### The actors and what they touch

| Actor | Signs in as | Reads | Writes |
|---|---|---|---|
| Community health worker | `chw` | Patients, schedule, visits | Patient, Immunization, Encounter |
| Nurse | `nurse` | Patients, schedule, Immunization, Encounter | Nothing (read only) |
| The app | Either | Questionnaire, PlanDefinition, ConceptMap | QuestionnaireResponse, Patient, Immunization |
| The server | n/a | Everything synced to it | Everything synced to it |

Both people belong to the same care team in the lab data, so each can see what the other has synced.
