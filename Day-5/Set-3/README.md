
# Set 3 - Hospital Patient Records and Clinical Notes

## Business Scenario

A hospital originally stores patient information, doctor details,
department, visit details, diagnosis, prescription, billing and
clinical notes in one wide table.

The database is normalized into five SQL Server tables and
clinical notes are maintained as flexible MongoDB documents.


Database name: HospitalClinicalNotes

Collection name: clinical_notes

## Normalization

The original wide table is normalized into 3NF.

The five tables are:

- Patient
- Doctor
- Department
- Visit
- Billing

Clinical notes are stored separately in MongoDB because
their structure can vary between medical specialties.

## Constraints

- Primary keys identify each record.
- Foreign keys maintain relationships.
- Visit dates are restricted to a valid operational range.
- Bill amounts cannot be negative.
- Visit status defaults to Open.
- Unique constraints prevent duplicate patient numbers,
  doctor numbers and invoice numbers.


