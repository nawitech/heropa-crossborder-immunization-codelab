### What this guide is for

This is the companion guide for the **Crossborder Immunization codelab**, a hands-on session at the Bangkok workshop on 30 November and 1 December 2026.

On Day 1 you learn the building blocks one at a time: capturing structured data, supporting a workflow, working offline and syncing, and seeing the same record from different places. The codelab is where they come together. You take one story, a child vaccinated in one country and cared for in another, and you build the part of it that runs on a phone and in a clinic.

This guide holds everything the codelab app reads and explains why it is shaped the way it is. You will edit some of these files during the lab. The others you can open to see how the pieces fit.

### A subset of the full guide

This is **not** the full guide. It is a small slice of the [SMART Trust demo implementation guide](https://worldhealthorganization.github.io/smart-trust-demo/), which follows the same child through four moments: a birth abroad, registration at home, verification and scheduling at the clinic, and a visit back across the border. The codelab covers a simplified version of the middle two. For the whole story, the personas, the full business processes and the trust and credential layers, go to the full guide. Its [journeys page](https://worldhealthorganization.github.io/smart-trust-demo/journeys.html) is a good place to start.

### What you will learn

| Capability | What it means in the lab | Where you will see it |
|---|---|---|
| **Structured data capture** | A registration form is a FHIR Questionnaire. When the community health worker saves it, the Patient is extracted from the answers, so nobody types the same data twice. | [Structured data capture](structured-data-capture.html) |
| **Workflow support** | A PlanDefinition holds the infant vaccine schedule. The app reads it and works out which dose is due when, from the child's date of birth. | [Workflows](workflows.html) |
| **Mapping codes** | A vaccine on a foreign card carries a different code from the one Onesa uses. A ConceptMap translates one to the other. | [Decision logic](decision-logic.html) |
| **Checking a card** | A scan of a simulated digital vaccination card is checked against a trust list. Only a genuine card is accepted, and only for the right child. | [Register at the community](community-registration.html) |
| **Offline first and sync** | The phone keeps working with no connection. When it is back online it sends its data to the server and pulls what others have recorded. | [Register at the community](community-registration.html) |
| **Seeing the record from different places** | A community health worker records at the village. A nurse sees the same child at the health center, read only. Two people, two settings, one record. | [See the record at the facility](facility-view.html) |
| **Configuring screens** | What each screen shows is set by configuration files, not code. You change one and watch the screen change. | [Views](views.html) |

### How the lab flows

1. Sign in as the community health worker and register a child.
2. See the schedule the PlanDefinition produces.
3. Change how the patient card looks by editing a view configuration.
4. Scan the simulated card. Every dose on it is marked as given.
5. Sync, then sign in as the nurse and see the same child and doses.
6. Add a second workflow of your own: a monthly visit plan and a short visit form. Record a visit, change how the visits card looks, and see it at the clinic.

The course manual that goes with the lab has the exact steps. This guide is the reference behind them.

### Where to go next

If you finish early, or want to take this further after the workshop, the full guide covers what the codelab leaves out: verifying a card against the real GDHCN trust network, importing a record and recommending the next dose, and sharing a family's records across a border as a health link.

### Fictional by design

Taifafeki, Onesa and every person in this guide are fictional. The card in the lab is simulated and signed by a lab key. No real certificate, ministry or health record is involved.
