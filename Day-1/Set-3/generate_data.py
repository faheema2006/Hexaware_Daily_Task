import csv
import random
from datetime import datetime, timedelta
random.seed(42)
with open("patients.csv", "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["patientId", "name", "doctorId", "urgency", "arrivalTime", "slot", "start", "end"])
    start_time = datetime(2026, 12, 16, 8, 0)
    for i in range(1, 20001):
        arrival = start_time + timedelta(minutes=random.randint(0, 480))
        urgency = random.randint(1, 5)
        doctor = random.randint(101, 110)
        slot = random.randint(1, 1000)
        appointment_start = start_time + timedelta(minutes=random.randint(0, 480))
        duration = random.choice([15, 30, 45, 60])
        appointment_end = appointment_start + timedelta(minutes=duration)
        writer.writerow([
            i,
            "Patient" + str(i),
            doctor,
            urgency,
            arrival.strftime("%H:%M"),
            slot,
            appointment_start.strftime("%H:%M"),
            appointment_end.strftime("%H:%M")
        ])
print("20,000 patient records generated successfully!")