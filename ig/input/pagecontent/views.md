### How a screen is put together

The app does not hard-code what a patient card or a dose row looks like. Each piece of a screen is described by configuration, and the app turns the description into the screen.

Four parts work together:

1. **A query** picks the data to show, for example the patient's name, age and status, as one flat row.
2. **A join** combines rows from more than one resource when a screen needs them, for example a patient and their doses.
3. **A component** is the piece of the screen that draws a row, such as a card or a list item.
4. **A view configuration** sets how that component looks and behaves: which fields to show, how much spacing, and so on.

Of these, the view configuration is what you work with in the lab. It is a small file of named settings, each with a type and a value. A setting like `showGender` is a yes or no. A setting like `padding` is a number.

### An example: a dose row

A dose in a child's profile is one row on the screen. Here is how each part is described.

**The query** says which columns to pull from each Immunization. It is written in a standard query language for FHIR data, and each column has a name and a path into the resource:

```json
{ "name": "vaccineName", "path": "vaccineCode.coding.display.first()" },
{ "name": "occurrenceDate", "path": "occurrence" },
{ "name": "immunizationStatus", "path": "status" }
```

**The component** is the piece of the app that draws one dose: the vaccine name, a date and a status.

**The configuration** then adjusts it. For the dose row it holds two yes or no settings, `showDate` and `showStatus`. Set `showDate` to false and the date disappears from every dose row, with no change to the query or the app.

### Why bother

The same app can show different things to different users and different programs without a code change. A program that does not record gender hides it by switching one setting off. That is the same idea as the registration form and the schedule: describe it, do not code it.

### In the lab

You will edit one configuration file, the patient card, and rebuild. The next page lists the views the codelab screens use and what each one controls.
