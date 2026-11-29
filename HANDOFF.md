# Handoff: end to end test of the Crossborder Immunization lab

Goal: run the whole lab locally in Docker Desktop and walk the learner path once, as the CHW and then as the nurse. Fix what breaks. Report what you changed.

## Repos

- Lab repo (this one): `heropa-crossborder-immunization-codelab`. Docker compose lab: workspace, postgres, keycloak, hapi-fhir, fhir-gateway, seed, nginx.
- App repo: `../player-reference`, branch `crossborder-lab` (uncommitted changes). The lab image builds the app from it.

## Facts you must not re-derive

- The web app is built by `:shared`, not `:webApp` (`:webApp` has no sources). `shared/build.gradle.kts` sets the bundle name to `ohs-player-reference-app`.
- The lab was written without being run. Nothing in `docker-compose.yml`, `lab-init.sh`, the realm, the seed script, nginx or `gen-dvc` has been executed.
- The app compiles and shows the sign-in screen (`:shared:wasmJsBrowserDevelopmentRun`).
- App config comes from env vars: `OAUTH_ISSUER`, `OAUTH_CLIENT_ID`, `OAUTH_WEB_REDIRECT_URL`, `FHIR_BASE_URL` (see `docker-compose.yml`, workspace service).
- Sign-ins: `chw` / `Chw@123` and `nurse` / `Nurse@123`. The app treats a username starting with `nurse` as the read-only facility view.
- The card checker is `shared/src/webMain/resources/dvc-verify.js`. It reads `trust-list.json` next to it. `gen-dvc` (workspace/bin) writes that file with `--export-trust` and signs cards with the matching key in `~/.dvc`.

## Run it locally

```
brew install qrencode gettext    # if missing
LAB_CERT=none LAB_HOST=localhost IDE_AUTH=none ./lab-init.sh
```

This serves plain HTTP on localhost, which browsers treat as secure for the camera. The workspace image builds the app from `PLAYER_REPO`/`PLAYER_REF` in `workspace/Dockerfile`. For a local run, point `PLAYER_REPO` at the local checkout (copy it into the build context or use a bind mount) instead of GitHub, since the branch is not pushed. On Apple Silicon the code-server package in the Dockerfile is amd64. Change it to arm64 or build with `--platform linux/amd64`.

## What to check, in order

1. `./lab-init.sh` finishes. Keycloak answers at `/keycloak/realms/ohs-player/.well-known/openid-configuration`.
2. The seed container logs "Seeded the facility, the CHW and the nurse". `Practitioner/chw` and `Practitioner/nurse` exist in HAPI.
3. The app at `/app/` loads, and "Continue to sign in" goes to Keycloak and back. Fix redirect URIs in the realm if Keycloak refuses.
4. Sign in as `chw`. The initial sync completes through the gateway. Fix gateway access rules if it returns 403.
5. Patients list is empty. Register a child: Amina Otieno, 20 Nov 2026, female. She appears in the list.
6. Her profile shows the vaccine schedule from the PlanDefinition (six doses, due dates from her birth date).
7. In the workspace terminal run `gen-dvc --name "Amina Otieno" --dob 2026-11-20 --vaccine hepb,bcg`. Paste the `HC1:` text into Scan vaccination card. Hep B and BCG go to Given. Run it with `--tamper` and confirm the app refuses it. Run it with another name and confirm it refuses the mismatch.
8. Sync as `chw`. In a second browser profile sign in as `nurse`, sync, and confirm Amina and the two given doses appear, with no Register, Scan or Add buttons.
9. Edit a file the learner edits (add "Place of birth" to `Questionnaire-PatientRegistration.json`, add MR 2 at 15 months to the PlanDefinition, change `Binary-PatientCardConfig.json`) and confirm the watcher rebuilds and the change shows.

## Known risks

- The gateway may not let the nurse read the CHW's records, or may reject some resources the app creates (Patient, Immunization). Look at the `ohs_player_access` plugin rules and the CareTeam the seed script writes.
- The schedule only uses `timingAge` from the PlanDefinition. The FHIRPath conditions in it are not evaluated.
- `gen-dvc` has never run. The Python packages (`pycose`, `cbor2`, `base45`, `qrcode`) install in the image. If the card fails to verify, compare its COSE_Sign1 against what `dvc-verify.js` expects (tag 18, ES256, protected header with alg and kid, payload keys 1, 4, 6 and -260).
- `lab-init.sh --reset` should bring Keycloak and HAPI back with the users seeded again.

## Rules

- Keep the learner manual (`course-manual.md`) short. Do not add background text.
- Write for a layperson. No em dashes in any document you write.
- Do not commit or push unless asked. List the files you changed at the end.
- Report what passed, what failed and what you could not test.

## Also test: the step command

In the workspace terminal, run `step 1`, `step 2`, `step 3` and `step reset`. Each should print where the backup went, change the three files in `configs/` (the form, the schedule and the card settings), and trigger a rebuild that ends in `BUILD OK`. `step reset` must return all three to how they started. `step 9` should print the usage line.

## Also test: the monthly visits workflow (steps 7 to 10 of the manual)

This is new app code, so it needs a full build and a walk-through.

1. Build the app. New code: `ScheduleService.visits`, `VisitConfig.kt`, `VisitsCard.kt`, the Record visit route in `App.kt`, `submitVisitCheck` in `QuestionnaireService.kt`, and `Encounter` in the sync list in `AppFhirSyncTask.kt`.
2. In the workspace Terminal, run `step 9`. It creates the three visit files. Wait for `BUILD OK`.
3. Register a child with date of birth 15/09/2026. The Monthly visits card should show five visits, the first two Overdue.
4. Tap Record visit, fill in the form (answer yes to symptoms to see the extra question), Submit. Visit 1 should say Done.
5. Sync on the phone, sync in the nurse browser. The nurse should see Visit 1 Done and no Record visit button.
6. **Check the gateway lets an Encounter through.** It is a new resource type for the sync and the gateway rules. If the upload fails, or the sync stops working for Patients and Immunizations too, tell me before anything else. That is the main risk.
7. Check the extracted Encounter: it should have `period.start` set from the date answered in the form, `status` finished and the type code `routine-visit`.
8. Run `step 7`, `step 8`, `step 3` and `step reset` and check the files appear and disappear, and the card goes back.
