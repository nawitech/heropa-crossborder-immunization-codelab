# Crossborder Immunization codelab on Heropa

This repository runs the Crossborder Immunization codelab for the Bangkok workshop (30 November and 1 December 2026) on a Heropa VM. Learners need a browser and a phone. They follow `course-manual.md`, which the Editor shows one step at a time. This guide is for the Heropa administrator who builds and maintains the course.

It follows the layout of the other Heropa codelab repositories. `lab-init.sh`, `provision-heropa.sh`, the nginx front and the editor extension come from the engine and data capture codelabs. The backend comes from the OHS Player infrastructure codelab, without the web portal, pipeline and Superset.

## What a learner gets

A child was born and vaccinated abroad and comes home to Onesa with a digital vaccination card (DVC). The learner is the community health worker. They register the child in the OHS Player Client application, see the vaccine schedule, scan the card, and every dose on it is marked as given. A nurse login on a laptop sees the same child and doses, read only, after both sides have synced.

Learners edit three small things (the registration Questionnaire, the infant PlanDefinition and a view configuration), build the app, and use it on their phone. In the second half they add a workflow of their own: a monthly visit PlanDefinition, a short visit Questionnaire and a configuration for the visits card. The phone is the health worker. The App preview next to the editor is the nurse.

The IG that explains the use case, the journey and the concepts is in `ig/` and is published to GitHub Pages.

## How it works

| Container | What it does |
|---|---|
| `crossborder-workspace` | code-server, the JDK, the app checkout with a warm Gradle cache, the build watcher, the lab commands |
| `postgres` | The database for Keycloak and HAPI |
| `keycloak` | Sign-in, with the users `chw` and `nurse` |
| `hapi-fhir` | The FHIR server |
| `fhir-gateway` | The OHS FHIR gateway in front of HAPI, enforcing who can read and write what |
| `seed` | Runs once. Loads the facility, the two practitioners and a care team |
| `nginx` | The only published service. It terminates HTTPS. |

| Address | What it is |
|---|---|
| `/` | Start page with the QR code, the sign-ins and the nurse view |
| `/ide/` | The editor |
| `/app/` | The app, built after every save. The phone and the nurse both open this. |
| `/preview/` | The App preview pane inside the editor |
| `/keycloak/` | Sign-in |
| `/gateway/` | The FHIR gateway the app syncs to |

The app is a web build of the OHS Player Client application. `codelab-watch` rebuilds it with `:shared:wasmJsBrowserDevelopmentExecutableDistribution` when a file under `shared` is saved, and nginx serves `shared/build/dist/wasmJs/developmentExecutable`. The camera needs HTTPS, so the lab gets a Let's Encrypt certificate. Without one it runs in a reduced mode and the card is pasted as text.

### The lab commands (in `workspace/bin`)

| Command | What it does |
|---|---|
| `gen-dvc` | Prints a signed digital vaccination card as a QR code in the terminal, and saves a PNG. `--tamper` changes it after signing. |
| `step 1`, `2`, `3`, `reset` | Puts the three files a learner edits in the state they have at the end of that step. Backups go to `~/backups`. |
| `step 7`, `8`, `9` | Steps 1 to 3 plus the files created in the second half of the lab |
| `build`, `build-log` | Build the app now, and show the log |
| `codelab-watch` | Rebuilds on save. Started by the entrypoint. |

### The workspace image

The editor runs from a private image, `ghcr.io/nawitech/crossborder-codelab-workspace`, because the app code it holds is not published. It is built on a laptop with `tools/build-image.sh` and pushed. The VM pulls it. For a local test, `LOCAL=1 ./tools/build-image.sh` builds `crossborder-codelab-workspace:local`, which you then set as `WORKSPACE_IMAGE` in `.env`.

### What is in this repo

| Path | What it is |
|---|---|
| `ig/` | The IG (Onesa Immunization Starter), published by `.github/workflows/ig.yml`. Its Questionnaire, PlanDefinition and ConceptMap are copied into the app at image build. |
| `workspace/` | The image: Dockerfile, the lab commands, the editor settings, the guide extension, the `step` solutions |
| `backend/` | The Keycloak realm, the HAPI config, the gateway build and the seed script |
| `nginx/` | The front and the start page |
| `course-manual.md` | The learner manual, mounted into the Editor, so a `git pull` on the VM updates it |
| `heropa-intro.md` | The Overview and Get set up sections of the Heropa course. `heropa-html/` is made from it. |
| `tools/` | `build-image.sh`, and `manual-to-html.py`, which makes `heropa-html/` from `heropa-intro.md` |
| `HANDOFF.md` | What to check when testing the whole lab on a laptop |

## Runbook: build the course in Heropa

Do these in order. Each command is on its own, so run them one at a time.

### 0. Build and push the workspace image (on your laptop)

The app is not published, so the image is built where the app is checked out.

1. Create a GitHub token (classic) with `write:packages`. Sign in to the registry.

```bash
echo "$TOKEN" | docker login ghcr.io -u roywanyaga --password-stdin
```

2. On an Apple Silicon Mac, open Docker Desktop, go to **Settings**, **General**, and turn on **Use Rosetta for x86_64/amd64 emulation**. Click **Apply & restart**. Without it, the amd64 build is very slow.
3. From this folder, with the app in `../player-reference`:

```bash
./tools/build-image.sh
```

It copies the app into `player-local/` (ignored by git), builds for linux/amd64 and pushes. The first push is large.

4. On GitHub, open the package under the `nawitech` organization, check it is private, and check its access lets the organization read it.
5. Create a second token with only `read:packages`. This one goes on the VM.

### 1. Create the build template and environment

Set the network on the template first. When it was set on the environment instead, the saved template showed no public IP, and the console of every course copy dropped.

1. In Heropa open **Templates** and click **Add**. Name it `Crossborder Immunization build`, pick the region, and click **Create**.
2. On its **Resources** tab click **Add Resource** and add the Ubuntu 24.04 VM image.
3. Edit the VM.
   * Instance type: 2 vCPU and 8 GB memory (`t3.large`). The lab needs 8 GB.
   * Storage: 40 GB. **The size cannot be changed once the final template is saved.**
   * Connection type: SSH. Username `ubuntu`.
4. Open the row action menu of the VM and choose **Edit network**. Tick **Allocate a permanent public IP address**. Add inbound TCP rules for 80 and 443 from `0.0.0.0/0`. Port 80 is for the Let's Encrypt check. Leave outbound traffic allowed.
5. Launch an environment from this template, name it `Crossborder Immunization Draft`, and open its terminal.

### 2. Put the lab on the VM

Clone the repository.

```bash
git clone https://github.com/nawitech/heropa-crossborder-immunization-codelab ~/crossborder-codelab
```

```bash
cd ~/crossborder-codelab
```

Give the VM the read-only token, without leaving it in the shell history.

```bash
export GHCR_USER=roywanyaga
```

```bash
read -rs GHCR_TOKEN && export GHCR_TOKEN
```

Provision the VM. This installs Docker, adds swap, installs the QR tool, pulls the images, builds the gateway and seed images, and pulls the workspace image. It takes several minutes. The registry sign-in is removed after the pull, so the token does not stay in the saved template.

```bash
sudo -E ./provision-heropa.sh
```

Pick up the new `docker` group in this shell.

```bash
newgrp docker
```

Start the lab.

```bash
./lab-init.sh
```

Check disk and swap.

```bash
df -h /
```

```bash
swapon --show
```

### 3. Check the lab

1. Wait for `lab-init.sh` to print the addresses and the QR code.
2. Open the start page. It should show the QR code, the two sign-ins and the nurse view.
3. Open the Editor. The guide should be at the right showing one step at a time.
4. Scan the QR code with a phone, sign in as `chw` with `Chw@123`, and check the app loads.
5. Walk the manual from step 0 to step 6. Register a child, scan a card from `gen-dvc`, sync, and sign in as `nurse` with `Nurse@123` in the App preview to see the record.
6. Run `step 1`, `step 2`, `step 3` and `step reset` in the Terminal and check the app rebuilds each time.

### 4. Put the lab back in its starting state

Throw away the learner's code and the data, and start again.

```bash
./lab-init.sh --reset
```

Check the lab again, then stop everything and remove the password and certificate, ready for saving.

```bash
./lab-init.sh --clean
```

Stop the environment in Heropa if it asks.

### 5. Save the template

1. In the environment, open **Action** and choose **Save as template**. Name it `Crossborder Immunization`. When it is Available, open it and check its VM shows a public IP and not N/A. Add a version to the name for later ones, such as `Crossborder Immunization v2`.
2. Wait until the template is **Available**. Heropa clones the VM, its disk and its configuration. It does not copy the running state.
3. Do not launch the environment that was saved. A copy of it may exist after the template is made. It is not used by the course and can be deleted.
4. Stop the draft environment so it stops using VLUs.

### 6. Create the course

1. Under **Courses**, add a course.
   * Template: `Crossborder Immunization`
   * Policy: `OHS Player`
   * Disk: 40 GB
2. Under **Content**, add a Lab Guide named `Crossborder Immunization`. Paste each file of `heropa-html/sections/` as one section, in order: `00-overview.html`, then `01-get-set-up.html`. The steps themselves are not in Heropa. The Editor shows `course-manual.md` one step at a time.
3. Keep the course in Draft until the test passes, then publish it.

Regenerate the HTML after any change to `heropa-intro.md`.

```bash
python3 tools/manual-to-html.py
```

### 7. Test as a learner

1. Launch the course from **Courses**. Heropa makes a fresh environment from the template.
2. Open its terminal. The first start from a template gets a new public address, so the certificate must be made again.

```bash
cd ~/crossborder-codelab
```

```bash
./lab-init.sh
```

3. Open the Editor, scan the QR code with a phone, and check the app and the sign-ins work.
4. Stop the environment, start it again, and check the lab and the data are still there. This is the Day 1 to Day 2 case.

### 8. Publish, then add it to an event

1. Publish the course when the test passes.
2. For a workshop, create an event, add the course to it, and enrol the delegates.

### Updating the course after a change

Templates do not update in place. Build and push a new image from the laptop, then on the build VM:

```bash
cd ~/crossborder-codelab
```

```bash
git pull
```

```bash
docker pull ghcr.io/nawitech/crossborder-codelab-workspace:latest
```

```bash
./lab-init.sh --reset
```

Then repeat steps 4 and 5 under a new template name and point the course at it. The pull needs the sign-in from step 2 again.

### Troubleshooting the build

| What you see | What to do |
|---|---|
| `denied` or `unauthorized` when pulling the image | The token is missing or lacks `read:packages`, or the package is not shared with the organization. Run step 2 again with the token set. |
| `no space left on device` | Check `df -h /`. The images are large, so use the 40 GB disk. |
| The addresses do not load after a restart | Run `./lab-init.sh` again. It is safe at any time. `./lab-init.sh --info` prints the addresses and password. |
| The camera does not open on the phone | The lab is in reduced mode because no certificate was issued. Check ports 80 and 443 are open, then run `./lab-init.sh` again. In reduced mode, paste the card text instead. |
| The build fails in the Build log | Read the Build log above `BUILD FAILED`. `step reset` returns the three edited files to the start. |
