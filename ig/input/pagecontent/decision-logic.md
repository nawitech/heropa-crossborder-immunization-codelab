### The rules behind the screens

Two files carry the rules. Both are in this guide and both are open to you in the lab.

### Which dose is due when

The schedule is the PlanDefinition [Onesa infant immunization schedule](PlanDefinition-onesa-infant-schedule.html). Each action is one dose with a timing relative to birth. The app adds that timing to the child's date of birth to get the due date.

| Dose | Code | Due at |
|---|---|---|
| Hepatitis B, birth dose | `XXU-EPI-HEPB-BD` | Birth |
| BCG | `XXU-EPI-BCG` | Birth |
| Pentavalent 1 | `XXU-EPI-PENTA-1` | 6 weeks |
| Oral polio 1 | `XXU-EPI-OPV-1` | 6 weeks |
| Pneumococcal 1 | `XXU-EPI-PCV-1` | 6 weeks |
| Measles and rubella 1 | `XXU-EPI-MR-1` | 9 months |

In the lab you move a dose, or add a second measles and rubella dose at 15 months, and watch the schedule change.

**A note on conditions.** Each action also carries a condition, that the child has a date of birth. The lab app reads the timings and does not evaluate the conditions. A real deployment would, and the conditions are where rules like "only if the earlier dose was given" would go.

### What a vaccine on a card becomes

A card names vaccines by product code. Onesa schedules doses by its own codes. The ConceptMap [Product to Onesa EPI](ConceptMap-product-to-onesa-epi.html) joins them.

| Product on the card | Meaning | Onesa dose |
|---|---|---|
| `08` | Hepatitis B, paediatric | `XXU-EPI-HEPB-BD` |
| `19` | BCG | `XXU-EPI-BCG` |
| `102` | DTP-HepB-Hib | `XXU-EPI-PENTA-1` |
| `02` | Oral polio | `XXU-EPI-OPV-1` |
| `133` | Pneumococcal conjugate | `XXU-EPI-PCV-1` |
| `04` | Measles and rubella | `XXU-EPI-MR-1` |

When a card carries a product with no entry here, the app records nothing for it. That is how a country keeps control of what counts toward its own schedule.

### Why this is a map and not a rule inside the app

The mapping lives in the guide, not in the code, so a country can change it without a new release of the app. That is the point of the lab: the behavior you see comes from files you can read and edit.
