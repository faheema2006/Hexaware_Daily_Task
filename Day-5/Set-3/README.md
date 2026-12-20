
# Set 3 - Hospital Patient Records and Clinical Notes

## Business Scenario

A hospital originally stores patient information, doctor details,
department, visit details, diagnosis, prescription, billing and
clinical notes in one wide table.

The database is normalized into five SQL Server tables and
clinical notes are maintained as flexible MongoDB documents.

## Deliverables

1. schema.sql
2. seed_data.sql
3. collections.js
4. er_diagram.mmd
5. normalization_and_assumptions.txt
6. README.md

## SQL Server Execution

1. Open SQL Server Management Studio.
2. Open schema.sql.
3. Execute the script.
4. Open seed_data.sql.
5. Execute the script.
6. Check the Patient, Doctor, HospitalDepartment, Visit
   and Billing tables.

Database name: HospitalPatientRecordsDB

## MongoDB Execution

1. Open MongoDB Shell (mongosh).
2. Open collections.js.
3. Execute the commands.
4. Check the clinical_notes collection.
5. Run the diagnosis query to retrieve Hypertension notes.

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

## Assumptions

Three assumptions are documented in
normalization_and_assumptions.txt.

## Important Note

The schema script recreates the assignment tables.
Do not execute it in a database containing important data
that you need to preserve.
