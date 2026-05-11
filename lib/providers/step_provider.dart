import 'package:flutter/material.dart';

class StepProvider with ChangeNotifier {
  int _steps = 0;

  int get steps => _steps;

  void updateSteps(int steps) {
    _steps = steps;
    notifyListeners();
  }
}