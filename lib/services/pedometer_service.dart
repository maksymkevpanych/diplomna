import 'package:pedometer/pedometer.dart';

class PedometerService {
  Stream<StepCount> getStepStream() {
    return Pedometer.stepCountStream;
  }
}