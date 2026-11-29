# Crossborder Immunization codelab

A Heropa codelab for the Bangkok workshop (30 Nov and 1 Dec 2026).

A child was born and vaccinated abroad and comes home to Onesa with a digital vaccination card (DVC). A community health worker registers the child in the OHS Player Client application, scans the card, and the doses on it are marked as given. A nurse at the facility signs in separately and sees the synced record, read only.

Learners edit the registration Questionnaire, the infant PlanDefinition and a ViewDefinition, build the app, and use it on their phone.

## What is in this repo

| Path | What it is |
| --- | --- |
| `ig/` | The small lab IG (Onesa Immunization Starter). Published to GitHub Pages by `.github/workflows/ig.yml`. Its resources are copied into the app at image build. |
| `workspace/` | The learner workspace image: JDK, the app checkout with a warm Gradle cache, code-server in light mode, the build watcher and `gen-dvc`. |
| `backend/` | Keycloak realm (users `chw` and `nurse`), HAPI config, the gateway build and the seed script. Taken from the OHS Player infrastructure codelab, without the web portal, pipeline and Superset. |
| `nginx/` | One address with a path for each part: `/ide/`, `/preview/`, `/keycloak/`, `/gateway/`. |
| `course-manual.md` | The short learner manual. Screenshot placeholders are in `screenshots/`. |
| `provision-heropa.sh`, `lab-init.sh` | Prepare the VM and start the lab, as in the engine codelab. |

## Run it

On the Heropa VM (8 GB memory, 40 GB disk):

```
sudo ./provision-heropa.sh
./lab-init.sh
```

`lab-init.sh --info` prints the addresses again. `--reset` throws away the learner's code and the data. `--clean` prepares the VM for saving as a template.

## The app

The app changes are on the `crossborder-lab` branch of `player-reference`, and the workspace image builds from that branch. They add:

- a Patients entry on the home screen with a Register button, and a registration form (`Questionnaire-PatientRegistration.json`)
- a vaccine schedule on the child's profile, built from `PlanDefinition-OnesaInfantSchedule.json`
- a Scan card screen that reads the QR (or pasted text), checks the signature in the browser against `trust-list.json`, refuses a card for another child, and marks each dose on the card as given through `ConceptMap-ProductToOnesaEpi.json`
- a read-only view for the `nurse` sign-in (no Register button, no scan, no add)

## Not done yet

This is a first draft. Nothing here has been built or run.

1. The app branch compiles and shows the sign-in screen on the web build. The lab builds it with `:shared:wasmJsBrowserDevelopmentExecutableDistribution` and nginx serves `shared/build/dist/wasmJs/developmentExecutable`. Still untested: registering a child, the schedule, and scanning, which need the backend.
2. The schedule uses the PlanDefinition's `timingAge` only. The FHIRPath conditions in it are not evaluated yet.
3. Auth in the app is set by the workspace environment (`OAUTH_*` and `FHIR_BASE_URL` in `docker-compose.yml`). The phone and the nurse open `<lab address>/app/` directly, and the app redirects back to that address. Check the sign-in, and that the Keycloak client accepts it.
4. Access. Check that the gateway lets the nurse read the CHW's records, and that every resource the app creates passes its sync rules. Both users are in the `/Practitioner` group for now.
5. `gen-dvc` has not been run. The Python packages install at image build.
6. Screenshots for the manual.
