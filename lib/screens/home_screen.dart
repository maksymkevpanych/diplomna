import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:math';

import '../providers/step_provider.dart';
import '../services/pedometer_service.dart';
import '../services/ml_service.dart';
import '../services/database_service.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PedometerService _pedometer = PedometerService();
  final MLService ml = MLService();
  final db = DatabaseService();

  int? startSteps;

  List<int> history = [];

  Future<void> requestPermission() async {
    var status = await Permission.activityRecognition.request();

    if (status.isGranted) {
      print("Дозвіл отримано ✅");
    } else {
      print("Дозвіл НЕ отримано ❌");
    }
  }

  Future<void> loadHistory() async {
    history = await db.getAllSteps();

    if (history.isEmpty) {
      history = [3000, 4000, 5000];
    }

    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    requestPermission();
    loadHistory();

    _pedometer.getStepStream().listen(
          (event) {
        print("RAW STEPS: ${event.steps}");

        if (event.steps == 0) {
          startFakeSteps();
        } else {
          if (startSteps == null) {
            startSteps = event.steps;
          }

          int todaySteps = event.steps - startSteps!;

          Provider.of<StepProvider>(context, listen: false)
              .updateSteps(todaySteps);
        }
      },
      onError: (error) {
        startFakeSteps();
      },
    );
  }

  Future<void> saveTodaySteps(int steps) async {
    String today = DateTime.now().toString().substring(0, 10);

    await db.insertSteps(today, steps);
  }

  void startFakeSteps() {
    int fakeSteps = 1000;
    Random random = Random();

    Timer.periodic(Duration(seconds: 2), (timer) {
      fakeSteps += random.nextInt(10) + 1;

      Provider.of<StepProvider>(context, listen: false)
          .updateSteps(fakeSteps);
    });
  }

  Widget buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),

      child: Column(
        children: [
          Icon(icon, size: 30, color: Color(0xFF38BDF8),),

          SizedBox(height: 10),

          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
            ),
          ),

          SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRecommendationCard(String recommendation) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Рекомендація",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 10),

          Text(
            recommendation,
            style: TextStyle(
                fontSize: 16,
                color: Colors.white70,),

          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = Provider.of<StepProvider>(context).steps;

    final predicted = ml.predictWithHistory(steps, history);
    final goal = ml.getGoal(history);
    final recommendation = ml.getRecommendation(steps, goal);
    final userType = ml.getUserType(steps);

    double progress = steps / goal;

    if (progress > 1) progress = 1;

    return Scaffold(
      backgroundColor: Color(0xFF0F172A),

      appBar: AppBar(
        title: Text("Step ML"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: SingleChildScrollView(
          child: Column(
            children: [

              // 🔥 ГОЛОВНА КАРТКА
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),

                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,

                    colors: [
                      Color(0xFF2563EB),
                      Color(0xFF7C3AED),
                    ],
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    Icon(
                      Icons.directions_walk,
                      color: Colors.white,
                      size: 50,
                    ),

                    SizedBox(height: 10),

                    Text(
                      "$steps",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "кроків сьогодні",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    SizedBox(height: 20),

                    // 🔥 ПРОГРЕС
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF38BDF8),
                        ),
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(
                      "$goal ціль",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // 🔥 ІНФО КАРТКИ
              Row(
                children: [

                  Expanded(
                    child: buildInfoCard(
                      "Тип",
                      userType,
                      Icons.person,
                    ),
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: buildInfoCard(
                      "Прогноз",
                      "$predicted",
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              buildRecommendationCard(recommendation),

              SizedBox(height: 20),

              // 🔥 КНОПКА ЗБЕРЕГТИ
              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  onPressed: () async {
                    await saveTodaySteps(steps);
                    await loadHistory();
                  },

                  icon: Icon(Icons.save),
                  label: Text("Зберегти сьогодні"),

                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Color(0xFF2563EB),
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12),

              // 🔥 КНОПКА СТАТИСТИКА
              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            StatsScreen(history: history),
                      ),
                    );
                  },

                  icon: Icon(Icons.bar_chart),
                  label: Text("Статистика"),

                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    foregroundColor: Color(0xFF38BDF8),
                    side: BorderSide(
                      color: Color(0xFF38BDF8),
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}