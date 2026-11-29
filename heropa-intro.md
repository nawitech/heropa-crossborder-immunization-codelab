![Open Health Stack Software Foundation](images/ohs-logo.png)

# Crossborder Immunization codelab

A child was born and vaccinated abroad. The family has come home with the child's digital vaccination card. In this lab you are the community health worker who registers the child on a phone and scans the card. A nurse at the clinic then sees the same record in a browser. Along the way you change a few small things and watch each one work in a real app. You install nothing.

The lab is a taste, not a full course. It uses ideas from two earlier codelabs. The registration form comes from the structured data capture codelab. The schedules come from the FHIR engine codelab, where you met plans and workflows. It belongs to the [Crossborder Immunization guide](https://nawitech.github.io/heropa-crossborder-immunization-codelab/), which explains the use case and the concepts. That guide is a small part of the full [SMART Trust demonstrator](https://worldhealthorganization.github.io/smart-trust-demo/).

## Overview

### What you'll build

You work on two screens. Your phone is the health worker. A browser tab next to the Editor is the nurse. Both run the same app, and both read from one FHIR server, so what the health worker records appears for the nurse after a sync.

![The phone and the nurse's browser both sync with one FHIR server, and the Editor changes the app they run](images/lab-flow.svg)

The lab has two parts.

*   **Part 1, steps 0 to 6.** Register a child, see the vaccine schedule, scan the digital vaccination card, and see the result at the clinic.
*   **Part 2, steps 7 to 10.** Add a workflow of your own: a monthly visit plan, a short visit form, and a card that shows the visits. Record a visit on the phone and see it at the clinic.

### What you'll learn

*   How a form built as a FHIR Questionnaire turns answers into a record, so nobody types the same data twice
*   How a PlanDefinition describes a schedule, and how the app works out what is due from the child's date of birth
*   How to add a second workflow, a monthly visit plan, without changing any code
*   How a visit form records a visit as an Encounter
*   How screens are drawn from configuration files, and how a small change to a file changes the screen
*   How a signed digital vaccination card is checked, and what happens when it has been changed
*   How the phone and the nurse's screen stay in step through a sync, with the nurse reading and not editing

### What you'll need

A phone with a camera and a recent browser, and a laptop with a recent version of Chrome, Edge, Firefox or Safari. You do not need to write code. Each change is given in full, either as a block you insert with one click or as a value to change in a file.

### Who is who

| Role | Where | Sign in |
|---|---|---|
| Health worker | Your phone | `chw` with `Chw@123` |
| Nurse | The App preview, in a browser tab next to the Editor | `nurse` with `Nurse@123` |

## Get set up

### Start your lab

1. Open the terminal of your lab VM in Heropa.
2. Go to the lab folder.

   ```
   cd ~/crossborder-codelab
   ```

3. Start the lab.

   ```
   ./lab-init.sh
   ```

4. Wait about three minutes. The command ends with a summary like the one below. **The addresses and the password in this example are placeholders and do not work.** Use the ones your own terminal prints.

   ```
   The lab is ready. Open these in the browser on your own computer.

     Editor            https://203-0-113-10.sslip.io/ide/
     Editor password   4827
     App preview       https://203-0-113-10.sslip.io/preview/
     App (phone, QR)   https://203-0-113-10.sslip.io/app/
     Sign-in, CHW      chw / Chw@123      (on the phone)
     Sign-in, nurse    nurse / Nurse@123  (in the browser next to the editor)
   ```

   The numbers in the middle of each address, here `203-0-113-10`, are the public address of your own lab. Yours is different. Under the summary the terminal also draws a QR code for the app.

5. On your phone, open the camera and scan that QR code. The app opens at its sign-in screen. Sign in as `chw` with `Chw@123`, and keep the phone with you for the rest of the lab. If the QR code has scrolled out of view, open the lab address without `/ide/` in your browser to find the same code on the start page.

### Open the Editor, the nurse and the phone

Open the Editor first, enter the password, and keep it open.

| Screen | What it is for | How to open it |
|---|---|---|
| Editor | The files you change, a terminal, the build log and the guide | The Editor address from the summary |
| Nurse | The app in a browser, read only | **Open app preview** at the bottom of the Editor. Sign in as `nurse`. |
| Phone | The app for the health worker | Scan the QR code in the terminal, or open the app address. Sign in as `chw`. |

The Editor opens with the guide on the right, one step at a time. The phone camera is also used later, to scan the vaccination card.

### Find your addresses again

Come back here after a break, or when a tab stops loading. Start the VM in Heropa if it is stopped, and go to the lab folder.

```
cd ~/crossborder-codelab
```

Run the start command again. It is safe at any time, and your changes are kept.

```
./lab-init.sh
```

To print the addresses and the password without changing anything, run this instead.

```
./lab-init.sh --info
```

### Continue in the Editor

**Your lab is ready, and the steps are in the Editor.** The rest of the lab is not on this page.

1. Go to the browser tab that shows the Editor.
2. Look at the **Guide** area on the right. It shows the steps one at a time.
3. Start at step 0, and click **Next** to move on.

If the Guide area is not there, click **Guide** in the bar at the very bottom of the Editor.
