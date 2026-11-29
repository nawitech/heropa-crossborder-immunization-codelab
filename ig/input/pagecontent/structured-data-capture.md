### The idea

A paper form asks questions and someone copies the answers into a system later. Structured data capture removes the copying. The form is data, the answers are data, and the system builds its records from the answers directly.

This is the part of the codelab you will have met in the structured data capture codelab earlier in the workshop. Here it is used for one job: registering a child.

### Two resources, two jobs

| Resource | What it holds | In the lab |
|---|---|---|
| **Questionnaire** | The form itself: the questions, their types, which are required, which appear only when another is answered | `Questionnaire-PatientRegistration`, shown to the community health worker |
| **QuestionnaireResponse** | One person's answers to one form | What the app holds the moment the health worker taps Submit |

A Questionnaire is written once and used many times. Because it is a file and not code, a program can change the form without a new version of the app.

### Extraction: from answers to records

Answers are not yet a Patient. **Extraction** is the step that turns a QuestionnaireResponse into the real records the rest of the system uses.

There are several ways to do it. The lab uses **template-based extraction**:

1. The Questionnaire carries a small, nearly complete Patient inside it, called a template.
2. Wherever a value in the template should come from an answer, the template holds a short FHIRPath expression, such as "the answer to the family name question".
3. On submit, the app fills the template from the answers and saves the result.

Here is the shape of it, for the family name:

```json
"_family": {
  "extension": [{
    "url": "http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-templateExtractValue",
    "valueExpression": {
      "language": "text/fhirpath",
      "expression": "item.where(linkId='child-family-name').answer.value.first()"
    }
  }]
}
```

The `linkId` is the name of the question. It is how the template finds the answer. That is why, when you add a question in the lab, you give it a new `linkId`.

### Why this matters

- **No double entry.** The answers go straight into the Patient.
- **No custom code per form.** The same extraction engine serves every form. What differs is the template inside each.
- **It works offline.** The form and its template are bundled in the app, so extraction happens on the phone with no connection. The result syncs later.
- **The form and its extraction travel together.** Change the question and the template in one file, and both change.

### In the lab

In step 1 you add a question to the registration form. The new question is captured and saved in the answers. To put it into the Patient as well, you would add a line to the template. The lab stops at the form so you can see the idea first.

When a form needs to produce more than one resource, or needs logic that a template cannot express, other extraction methods exist, such as a StructureMap. They are beyond this lab.
