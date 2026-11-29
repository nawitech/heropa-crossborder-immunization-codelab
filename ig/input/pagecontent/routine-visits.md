### A second workflow: monthly visits

The first half of the lab works with the vaccine schedule. The second half adds a new workflow of your own: a routine visit once a month for the first five months of a child's life. It uses the same three building blocks, so it shows that the pattern is reusable, not specific to vaccines.

**Setting:** community. **Actor:** community health worker (Vilay). **Where:** a phone, possibly offline.

### The three parts

| Part | File in the lab | What it does |
|---|---|---|
| **The plan** | [PlanDefinition-onesa-routine-visits](PlanDefinition-onesa-routine-visits.html) | Five actions, one a month from one month to five months. The app turns it into a Monthly visits card on the child's profile. |
| **The form** | [Questionnaire-visit-check](Questionnaire-visit-check.html) | A short form for what the health worker checks at a visit. |
| **The screen** | `Binary-VisitItemConfig.json` | Sets how the Monthly visits card looks: its heading, whether it shows due dates and status, and whether an overdue visit is highlighted. |

In the lab you create these three files yourself, so what you see in this guide is the finished result.

### What the form asks

1. Date of visit
2. Has the child had all the vaccines due so far?
3. MUAC colour (green, yellow or red)
4. Has the child had vitamin A?
5. Has the child been dewormed?
6. Is the child up to date with clinic visits?
7. Does the child have any symptoms? If yes, what are they?

The last question appears only when the answer to the one before it is yes. That is conditional logic inside the form, and it needs no code.

### The steps

| # | Step | What the app does | FHIR |
|---|---|---|---|
| 1 | Open the child | The profile shows the Monthly visits card. Each visit has a due date worked out from the date of birth, and a status of Done, To do or Overdue. | `PlanDefinition` |
| 2 | Record a visit | The health worker taps Record visit and fills in the form. | `Questionnaire`, `QuestionnaireResponse` |
| 3 | Save | The app extracts an Encounter from the answers, for this child, with the date of the visit. | `Encounter` |
| 4 | See it done | The next visit in the plan now shows as Done. | `Encounter` |
| 5 | Sync | The visit goes to the server. | `Encounter` |
| 6 | See it at the facility | The nurse sees the same card, with the visit done and no Record visit button. | `Encounter` |

### Due and done, again

This is the same idea as the vaccine schedule. The plan says what is due. The record says what happened. Here the record is an Encounter, and the app counts the child's finished visit Encounters to decide which planned visits are done. It counts them in order, so the first recorded visit marks Visit 1 done.

### What the lab keeps and leaves out

The lab keeps the visit and its date. The other answers are asked in the form but are not stored. Keeping them is the same pattern as before: each answer would be extracted into its own record, such as an Observation for the MUAC colour. A real deployment would do that, so the answers could be reported on.

The lab also marks visits done in order and does not check the date of each visit against the plan. A fuller workflow would.
