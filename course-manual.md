# Crossborder Immunization codelab

A child was born and vaccinated abroad. The family has come home with the child's digital vaccination card. You are the health worker who registers the child and checks the card. A nurse at the clinic then sees the result.

Follow the steps in order. Your instructor will explain as you go.

This lab is a taste, not a full course. Each of the three edits below uses an idea you have met already. The form comes from the structured data capture codelab. The schedule comes from the FHIR engine codelab, where you saw plans and workflows. The screen settings are explained on the Views page of the guide this lab belongs to. Here you change one small thing in each and watch it work on a real phone. Afterwards you can go much further with any of them on your own.

If you change more than one file, click **Save all** at the bottom of the editor. Saving starts a build.

## 0. Open both screens

You need two screens. The health worker is on your phone. The nurse is in your browser, next to this editor.

1. On your phone, scan the QR code on the lab start page. Sign in as `chw` with password `Chw@123`.
2. In your browser, open the App preview next to this editor. Sign in as `nurse` with password `Nurse@123`.

Both lists are empty. That is right.

![Screenshot: the start page with the QR code](screenshots/00-start-page.png)

## 1. Add a question to the registration form

*How it works:* the form is a FHIR Questionnaire. When you submit it, the app reads the answers and builds the Patient from them, using a template inside the form. That is structured data capture and extraction, so nobody types the same data twice.

1. In the file list, open `configs/Questionnaire-PatientRegistration.json`.
2. Copy the "Family name" question and paste it under itself.
3. Change the copy: `linkId` to `place-of-birth` and `text` to `Place of birth`.
4. Save with `Ctrl+S`.
5. Wait for `BUILD OK` in the Build log.

![Screenshot: the question copied in the editor](screenshots/01-add-question.png)

## 2. Add a dose to the schedule

*How it works:* the schedule is a PlanDefinition. It is a plan: a list of actions, each with a timing. The app works out when each dose is due from the child's date of birth. This is the workflow idea in its simplest form.

1. Open `configs/PlanDefinition-OnesaInfantSchedule.json`.
2. Copy the last action (Measles and rubella 1) and paste it after itself.
3. Change the copy: `id` to `xxu-epi-mr-2`, the title to `Measles and rubella 2`, the code to `XXU-EPI-MR-2`, and the age to `15` months.
4. Save and wait for `BUILD OK`.

![Screenshot: the new dose in the schedule file](screenshots/02-add-dose.png)

## 3. Change how a child looks in the list

*How it works:* nothing about this screen is written in code. A configuration file says what the card shows, and the app draws the screen from it. Change the file and the screen follows.

1. Open `configs/Binary-PatientCardConfig.json`.
2. Find `showGender` and change `true` to `false`.
3. Find `padding` and change `16.0` to `28.0`.
4. Save and wait for `BUILD OK`.

![Screenshot: the card settings in the editor](screenshots/03-card-config.png)

## 4. Register the child

1. On your phone, reload the app.
2. On the Patients screen, tap the + button. Fill in the form:
   - Given name: `Amina`
   - Family name: `Otieno`
   - Place of birth: anything
   - Gender: Female
   - Date of birth: `20/11/2026`
3. Tap Review, then Submit. Open Amina. Her vaccine schedule is there, with your new dose.

![Screenshot: the registration form on the phone](screenshots/04-register.png)

## 5. Scan the card

1. In the editor, open the terminal and run:

   ```
   gen-dvc --name "Amina Otieno" --dob 2026-11-20 --vaccine hepb,bcg
   ```

2. On your phone, in Amina's profile, tap Scan vaccination card. Point the camera at the QR code in the terminal.
3. The app says the card is genuine. Hep B and BCG now show as given.

![Screenshot: the QR code in the terminal](screenshots/05-scan.png)

No camera? Copy the `HC1:` text under the code and paste it into the app.

## 6. See it at the clinic

1. In the nurse browser, look at the list. It is still empty.
2. On your phone, open the menu at the top left and tap Sync now. Wait for it to finish.
3. In the nurse browser, do the same. Amina appears, with the two doses given.

![Screenshot: the nurse view with Amina](screenshots/06-nurse.png)

## Stretch

Make a card that has been changed after signing. The app should refuse it.

```
gen-dvc --name "Amina Otieno" --dob 2026-11-20 --vaccine hepb,bcg --tamper
```

## If you fall behind

Type one of these in the **Terminal** tab. The first three put your three files in the state they have at the end of that step. The app rebuilds. Your own versions are copied to `~/backups` first.

| Type | What happens |
|---|---|
| `step 1` | The new question is in the form |
| `step 2` | Step 1, and the new dose is in the schedule |
| `step 3` | Steps 1 and 2, and the card settings are changed |
| `step reset` | All three files go back to how they started |

Still stuck? Ask your instructor. The whole lab can be reset with `./lab-init.sh --reset`.
