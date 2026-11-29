### Views the codelab screens use

| View | Where you see it | Settings | Type |
|---|---|---|---|
| **Patient card** | Each child in the patient list | `showStatusChip`, `showAge`, `showGender` | yes or no |
| | | `elevation`, `padding` | number |
| **Patient header** | The top of a child's profile | `showMrn`, `showBirthDate`, `showGender`, `showStatus` | yes or no |
| **Immunization item** | Each dose in the profile | `showDate`, `showStatus` | yes or no |

The app has more view configurations than these, for features the codelab does not use, such as households and allergies. They are left alone here.

### The one you edit

In the course manual you open the patient card configuration, turn off `showGender`, and change `padding` to a larger number. After the rebuild, the patient list shows the change. You never open any code.

Try the others the same way: hide the date on a dose, or the birth date in the header.

### Where the files live

Configuration files are in the app's `configs` folder, named for what they configure. Their settings are typed, so a number in a yes or no field is rejected rather than silently ignored.
