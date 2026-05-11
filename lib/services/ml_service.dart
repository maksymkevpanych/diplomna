class MLService {

  double predictNext(List<int> steps) {
    int n = steps.length;
    if (n < 2) return steps.isEmpty ? 5000 : steps.last.toDouble();

    double xMean = (n - 1) / 2;
    double yMean = steps.reduce((a, b) => a + b) / n;

    double numerator = 0;
    double denominator = 0;

    for (int i = 0; i < n; i++) {
      numerator += (i - xMean) * (steps[i] - yMean);
      denominator += (i - xMean) * (i - xMean);
    }

    double a = numerator / denominator;
    double b = yMean - a * xMean;

    return a * n + b;
  }
  int predictEndOfDay(int currentSteps) {
    int hour = DateTime.now().hour;

    int startHour = 7;
    int endHour = 22;

    // якщо ще ранок — прогноз слабкий
    if (hour <= startHour) return currentSteps;

    // якщо вже ніч — день завершений
    if (hour >= endHour) return currentSteps;

    int activeHoursPassed = hour - startHour;
    int totalActiveHours = endHour - startHour;

    if (activeHoursPassed == 0) activeHoursPassed = 1;

    double rate = currentSteps / activeHoursPassed;

    return (rate * totalActiveHours).toInt();
  }
  int getGoal(List<int> history) {
    double predicted = predictNext(history);
    return (predicted * 1.1).toInt();
  }
  int predictWithHistory(int currentSteps, List<int> history) {
    int hour = DateTime.now().hour;

    int startHour = 7;
    int endHour = 22;

    if (hour <= startHour) return currentSteps;
    if (hour >= endHour) return currentSteps;

    int activeHoursPassed = hour - startHour;
    int totalActiveHours = endHour - startHour;

    if (activeHoursPassed == 0) activeHoursPassed = 1;

    // 🔹 поточний темп
    double currentRate = currentSteps / activeHoursPassed;
    double todayPrediction = currentRate * totalActiveHours;

    // 🔹 середнє по історії
    double avgHistory = history.isNotEmpty
        ? history.reduce((a, b) => a + b) / history.length
        : todayPrediction;

    // 🔹 комбінуємо (ML-ish)
    double finalPrediction =
        (todayPrediction * 0.6) + (avgHistory * 0.4);

    return finalPrediction.toInt();
  }

  String getUserType(int steps) {
    if (steps < 4000) return "Пасивний";
    if (steps < 8000) return "Середній";
    return "Активний";
  }

  String getRecommendation(int steps, int goal) {
    if (steps < goal * 0.5) {
      return "Ти значно відстаєш 😴";
    } else if (steps < goal) {
      return "Майже досяг цілі 💪";
    } else {
      return "Ти перевищив норму 🔥";
    }
  }
}