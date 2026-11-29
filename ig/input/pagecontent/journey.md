### Somsak's story

> Somsak was born in Taifafeki and vaccinated there. His family has moved home to Onesa. How does his record come with him?

This is the codelab's version of the journey in the [full guide](https://worldhealthorganization.github.io/smart-trust-demo/journeys.html). The full guide has four moments. The lab covers two of them, in simplified form.

| Moment | In the full guide | In the lab |
|---|---|---|
| Born and vaccinated abroad | Dr Anan issues two signed cards in Taifafeki | **Not built.** The lab gives you a simulated card instead |
| Found and registered at home | Vilay, a community health worker, finds the family in Village 04 | **Built.** Registration, schedule and card scan |
| A foreign record used for the next vaccine | The district health center verifies the card and schedules the next dose | **Partly built.** The nurse sees the record, read only |
| Continuity across a border | A year later the family shares records on a phone, abroad | **Not built.** Left for after the workshop |

### The people

- **Somsak** is the baby. Born 28 October 2025 in Taifafeki, he received his birth doses of hepatitis B and BCG there.
- **Khamla** is his mother. She carries his digital vaccination card.
- **Vilay** is the community health worker in Village 04. In the lab, you are Vilay.
- **Nurse Chanthason** works at the district health center. In the lab, you see what the nurse sees.

### Two settings, one record

The codelab leans on one idea from Day 1: the same record is used in more than one place, by different people, and they do not all need to do the same things.

| Setting | Who | What they can do | How they connect |
|---|---|---|---|
| **Community** | Community health worker | Register a child, see the schedule, scan the card, record doses | A phone, often offline, syncing when there is signal |
| **Facility** | Nurse | See the child, the schedule and the doses, read only | A laptop at the health center, syncing from the same server |

Both start with an empty phone or browser. The nurse sees the child only after the community health worker's phone has synced to the server and the nurse's screen has synced from it. That wait is intended, so you can see sync happen.

### How this differs from the full guide

Facilitators and curious learners will ask, so here is the honest list. The lab is simpler on purpose.

- **Who checks the card.** In the full guide, the community health worker records the doses as reported and the health center verifies the card later. In the lab, the app checks the card at the moment it is scanned and marks the doses as given. This keeps the exercise to one step. The recorded doses are still flagged as reported from a card rather than given at the clinic.
- **The trust list.** The full guide uses the real test network for cross-border trust. The lab uses its own issuer and trust list, so nothing here depends on that network.
- **The schedule conditions.** The PlanDefinition carries conditions, but the lab app reads only the timings. See [Decision logic](decision-logic.html).
- **What is left out.** Recommending the next dose, tasks, provenance, audit, the international patient summary and shared health links are all in the full guide and none are in the lab.
