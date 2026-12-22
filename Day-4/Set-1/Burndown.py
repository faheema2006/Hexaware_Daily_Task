import matplotlib.pyplot as plt
days = ["Start", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]
remaining = [23, 21, 19, 17, 17, 15, 12, 8, 5, 2, 0]
plt.plot(days, remaining, marker="o")
plt.title("10-Day Sprint Burndown Chart")
plt.xlabel("Sprint Days")
plt.ylabel("Remaining Story Points")
plt.grid(True)
plt.savefig("burndown_chart.png")
plt.show()