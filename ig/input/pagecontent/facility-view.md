### See the record at the facility

**Setting:** facility. **Actor:** nurse (Chanthason). **Where:** a laptop at the district health center.

The nurse does not register anyone. The nurse looks at what has been recorded in the community, and sees it only after it has synced.

| # | Step | What the app does | FHIR |
|---|---|---|---|
| 1 | Sign in | The nurse signs in with a different user. The app starts in its facility view. | `Practitioner`, `PractitionerRole` |
| 2 | Wait for sync | The screen is empty at first. After the community health worker's phone has synced to the server, the nurse's screen syncs from it. | n/a |
| 3 | Open the child | The patient list shows Somsak. The profile shows his details, the schedule and the doses. | `Patient`, `PlanDefinition` |
| 4 | See the doses | The doses from the card are listed as given, with their dates. | `Immunization` |
| 5 | Nothing to change | The buttons for registering and scanning are not shown. The nurse reads, and does not edit. | n/a |

### What to notice

- **One record, two places.** The nurse is looking at what the community health worker recorded, on a different device, through the server.
- **Different people, different screens.** The same app shows a different set of actions to each. What a person can do is configured separately from what they can see.
- **Sync is visible.** Because both sides start empty, you watch the record travel.
