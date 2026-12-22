db = db.getSiblingDB("HospitalClinicalNotes")
db.createCollection("clinical_notes", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: [
                "patient_number",
                "visit_id",
                "diagnosis",
                "recorded_at"
            ],
            properties: {
                patient_number: {
                    bsonType: "string"
                },
                visit_id: {
                    bsonType: "int"
                },
                diagnosis: {
                    bsonType: "string"
                },
                recorded_at: {
                    bsonType: "date"
                },
                note_type: {
                    bsonType: "string"
                },
                observations: {
                    bsonType: "object"
                },
                medication_review: {
                    bsonType: "array",
                    items: {
                        bsonType: "object",
                        required: ["medicine"],
                        properties: {
                            medicine: { bsonType: "string" },
                            dosage: { bsonType: "string" },
                            frequency: { bsonType: "string" }
                        }
                    }
                },
                follow_up: {
                    bsonType: "object"
                },
                neurological_exam: {
                    bsonType: "object"
                }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
})
db.clinical_notes.insertMany([
    {
        patient_number: "PAT1001",
        visit_id: NumberInt(1),
        diagnosis: "Hypertension",
        recorded_at: ISODate("2026-11-03T09:30:00Z"),
        note_type: "cardiology_review",
        observations: {
            blood_pressure: "138/88",
            pulse: "82 bpm",
            symptoms: ["mild headache", "fatigue"]
        },
        medication_review: [
            {
                medicine: "Amlodipine",
                dosage: "5 mg",
                frequency: "once daily"
            }
        ],
        follow_up: {
            required: true,
            date: ISODate("2026-12-03T09:00:00Z"),
            instructions: "Review blood pressure readings"
        }
    },
    {
        patient_number: "PAT1003",
        visit_id: NumberInt(3),
        diagnosis: "Migraine",
        recorded_at: ISODate("2026-12-02T11:15:00Z"),
        note_type: "neurology_assessment",
        observations: {
            triggers: ["bright light", "sleep disruption"],
            aura_present: false
        },
        neurological_exam: {
            orientation: "alert and oriented",
            pain_score: NumberInt(6)
        },
        follow_up: {
            required: true,
            instructions: "Maintain symptom diary"
        }
    }
])
db.clinical_notes.find(
    { diagnosis: "Hypertension" },
    {
        _id: 0,
        patient_number: 1,
        visit_id: 1,
        diagnosis: 1,
        recorded_at: 1
    }
)