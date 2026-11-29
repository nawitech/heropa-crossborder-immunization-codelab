# Crossborder Immunization codelab

A child was born and vaccinated abroad. The family has come home with the child's digital vaccination card. You are the health worker who registers the child and checks the card. A nurse at the clinic then sees the result.

Follow the steps in order. Your instructor will explain as you go.

This lab is a taste, not a full course. Each of the three edits below uses an idea you have met already. The form comes from the structured data capture codelab. The schedule comes from the FHIR engine codelab, where you saw plans and workflows. The screen settings are explained on the Views page of the guide this lab belongs to. Here you change one small thing in each and watch it work on a real phone. Afterwards you can go much further with any of them on your own.

The lab has two parts. Steps 0 to 6 are part 1: you register a child, see the schedule, scan the card and see the result at the clinic. Steps 7 to 10 are part 2: you add a workflow of your own, a monthly visit plan with a short visit form and a card that shows the visits, and see the visits at the clinic.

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
   - Date of birth: `15/09/2026`
3. Tap Review, then Submit. Open Amina. Her vaccine schedule is there, with your new dose.

![Screenshot: the registration form on the phone](screenshots/04-register.png)

## 5. Scan the card

1. In the editor, open the terminal and run:

   ```
   gen-dvc --name "Amina Otieno" --dob 2026-09-15 --vaccine hepb,bcg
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

## 7. Add a monthly visit plan

*How it works:* this is a second plan, so a second workflow. The first plan lists vaccine doses. This one lists routine visits, one a month for five months. The app reads it the same way and shows a card on the child's profile. No code changes.

1. Click **Insert** on the block below. It creates `configs/PlanDefinition-RoutineVisits.json`, with visits 1 and 2.

<!-- codelab-insert file="shared/src/commonMain/composeResources/files/configs/PlanDefinition-RoutineVisits.json" create="true" -->
```json
{
  "resourceType": "PlanDefinition",
  "id": "onesa-routine-visits",
  "url": "http://nawi.ke/fhir/onesa-immunization/PlanDefinition/onesa-routine-visits",
  "name": "OnesaRoutineVisits",
  "title": "Onesa monthly child visits",
  "status": "draft",
  "type": {
    "coding": [
      {
        "system": "http://terminology.hl7.org/CodeSystem/plan-definition-type",
        "code": "clinical-protocol"
      }
    ]
  },
  "description": "A routine visit once a month for the first five months.",
  "action": [
    {
      "id": "xxu-visit-1",
      "title": "Visit 1",
      "code": [
        {
          "coding": [
            {
              "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/onesa-visit-schedule",
              "code": "XXU-VISIT-1",
              "display": "Visit 1"
            }
          ]
        }
      ],
      "timingAge": {
        "value": 1,
        "unit": "months",
        "system": "http://unitsofmeasure.org",
        "code": "mo"
      }
    },
    {
      "id": "xxu-visit-2",
      "title": "Visit 2",
      "code": [
        {
          "coding": [
            {
              "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/onesa-visit-schedule",
              "code": "XXU-VISIT-2",
              "display": "Visit 2"
            }
          ]
        }
      ],
      "timingAge": {
        "value": 2,
        "unit": "months",
        "system": "http://unitsofmeasure.org",
        "code": "mo"
      }
    }
  ]
}
```

2. Add the other three visits. Copy the last action and paste it after itself. Change `id` to `xxu-visit-3`, the title to `Visit 3`, the code to `XXU-VISIT-3` and the age `value` to `3`. Do the same for visits 4 and 5.
3. Click **Save all** and wait for `BUILD OK`.
4. On your phone, reload the app and open Amina. A **Monthly visits** card lists five visits. The first two say Overdue, because Amina is about eleven weeks old.

![Screenshot: the monthly visits card](screenshots/07-visits-card.png)

## 8. Add a visit form

*How it works:* the same idea as the registration form in step 1. The form is a Questionnaire, and when you submit it a template turns the answers into a record. Here the record is an Encounter, which is FHIR's record of a visit. The lab keeps the visit and its date. The other answers are asked in the form. To keep them too, you would extract them in the same way.

1. Click **Insert** on the block below. It creates `configs/Questionnaire-VisitCheck.json`.

<!-- codelab-insert file="shared/src/commonMain/composeResources/files/configs/Questionnaire-VisitCheck.json" create="true" -->
```json
{
  "resourceType": "Questionnaire",
  "id": "visit-check",
  "url": "http://nawi.ke/fhir/onesa-immunization/Questionnaire/visit-check",
  "name": "VisitCheck",
  "title": "Record a visit",
  "status": "draft",
  "subjectType": [
    "Patient"
  ],
  "contained": [
    {
      "resourceType": "Encounter",
      "id": "visit-encounter-template",
      "status": "finished",
      "class": {
        "system": "http://terminology.hl7.org/CodeSystem/v3-ActCode",
        "code": "AMB",
        "display": "ambulatory"
      },
      "type": [
        {
          "coding": [
            {
              "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/onesa-visit",
              "code": "routine-visit",
              "display": "Routine child visit"
            }
          ],
          "text": "Routine child visit"
        }
      ],
      "period": {
        "_start": {
          "extension": [
            {
              "url": "http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-templateExtractValue",
              "valueExpression": {
                "language": "text/fhirpath",
                "expression": "item.where(linkId='visit-date').answer.value.first()"
              }
            }
          ]
        }
      }
    }
  ],
  "item": [
    {
      "linkId": "visit",
      "text": "Record a visit",
      "type": "group",
      "repeats": false,
      "extension": [
        {
          "url": "http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-extractAllocateId",
          "valueString": "visitId"
        },
        {
          "url": "http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-templateExtract",
          "extension": [
            {
              "url": "template",
              "valueReference": {
                "reference": "#visit-encounter-template"
              }
            },
            {
              "url": "fullUrl",
              "valueString": "'urn:uuid:' + %visitId"
            }
          ]
        }
      ],
      "item": [
        {
          "linkId": "visit-date",
          "text": "Date of visit",
          "type": "date",
          "required": true,
          "extension": [
            {
              "url": "http://hl7.org/fhir/StructureDefinition/entryFormat",
              "valueString": "d/M/y"
            }
          ]
        },
        {
          "linkId": "immunized",
          "text": "Has the child had all the vaccines due so far?",
          "type": "boolean"
        },
        {
          "linkId": "muac",
          "text": "MUAC colour",
          "type": "choice",
          "answerOption": [
            {
              "valueCoding": {
                "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/muac",
                "code": "green",
                "display": "Green"
              }
            },
            {
              "valueCoding": {
                "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/muac",
                "code": "yellow",
                "display": "Yellow"
              }
            },
            {
              "valueCoding": {
                "system": "http://nawi.ke/fhir/onesa-immunization/CodeSystem/muac",
                "code": "red",
                "display": "Red"
              }
            }
          ],
          "extension": [
            {
              "url": "http://hl7.org/fhir/StructureDefinition/questionnaire-itemControl",
              "valueCodeableConcept": {
                "coding": [
                  {
                    "system": "http://hl7.org/fhir/questionnaire-item-control",
                    "code": "radio-button"
                  }
                ]
              }
            }
          ]
        },
        {
          "linkId": "vitamin-a",
          "text": "Has the child had vitamin A?",
          "type": "boolean"
        },
        {
          "linkId": "deworming",
          "text": "Has the child been dewormed?",
          "type": "boolean"
        },
        {
          "linkId": "visits-up-to-date",
          "text": "Is the child up to date with clinic visits?",
          "type": "boolean"
        },
        {
          "linkId": "has-symptoms",
          "text": "Does the child have any symptoms?",
          "type": "boolean"
        },
        {
          "linkId": "symptoms",
          "text": "What are the symptoms?",
          "type": "string",
          "enableWhen": [
            {
              "question": "has-symptoms",
              "operator": "=",
              "answerBoolean": true
            }
          ]
        }
      ]
    }
  ]
}
```

2. Click **Save all** and wait for `BUILD OK`.
3. On your phone, reload the app and open Amina. The Monthly visits card now has a **Record visit** button. Tap it and fill in the form. Answer yes to symptoms to see the extra question appear. Tap Review, then Submit.
4. Visit 1 now says Done.

![Screenshot: the visit form](screenshots/08-visit-form.png)

## 9. Change how the visits look

*How it works:* the same as the patient card in step 3. The visits card is drawn from a configuration file, so you change the screen by changing the file.

1. Click **Insert** on the block below. It creates `configs/Binary-VisitItemConfig.json`.

<!-- codelab-insert file="shared/src/commonMain/composeResources/files/configs/Binary-VisitItemConfig.json" create="true" -->
```json
{
  "resourceType": "http://ohs.dev/StructureDefinition/ViewConfig",
  "viewType": "VisitItem",
  "property": [
    {
      "name": "heading",
      "type": "string",
      "valueString": "Monthly visits"
    },
    {
      "name": "showDueDate",
      "type": "boolean",
      "valueBoolean": true
    },
    {
      "name": "showStatus",
      "type": "boolean",
      "valueBoolean": true
    },
    {
      "name": "highlightOverdue",
      "type": "boolean",
      "valueBoolean": true
    }
  ]
}
```

2. Change `heading` to `Child visits`. Change `highlightOverdue` from `true` to `false`.
3. Click **Save all**, wait for `BUILD OK`, and reload the app on your phone. The card has the new heading, and Overdue no longer shows in red.

![Screenshot: the visits card changed](screenshots/09-visits-config.png)

## 10. See the visits at the clinic

1. On your phone, open the menu and tap Sync now.
2. In the nurse browser, tap Sync now, and open Amina.
3. The nurse sees the Monthly visits card with Visit 1 done. There is no Record visit button, because the nurse reads and does not edit.

![Screenshot: the nurse view of the visits](screenshots/10-nurse-visits.png)

## Stretch

Make a card that has been changed after signing. The app should refuse it.

```
gen-dvc --name "Amina Otieno" --dob 2026-09-15 --vaccine hepb,bcg --tamper
```

## If you fall behind

Type one of these in the **Terminal** tab. The first rows put your files in the state they have at the end of that step. The app rebuilds. Your own versions are copied to `~/backups` first.

| Type | What happens |
|---|---|
| `step 1` | The new question is in the form |
| `step 2` | Step 1, and the new dose is in the schedule |
| `step 3` | Steps 1 and 2, and the card settings are changed |
| `step 7` | Steps 1 to 3, and the visit plan has visits 1 and 2 |
| `step 8` | Steps 1 to 3, and the plan has five visits and the visit form is there |
| `step 9` | Steps 1 to 3, and the visits card settings are there |
| `step reset` | All your files go back to how they started, and the files you created are removed |

Still stuck? Ask your instructor. The whole lab can be reset with `./lab-init.sh --reset`.
