import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends StatelessWidget {
  final List<int> history;

  const StatsScreen({required this.history});

  // 🔹 беремо тільки останні 7 днів
  List<int> getLast7Days() {
    if (history.length <= 7) return history;
    return history.sublist(history.length - 7);
  }

  @override
  Widget build(BuildContext context) {
    final data = getLast7Days();

    final avg = data.reduce((a, b) => a + b) / data.length;
    final maxValue = data.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: Color(0xFF0F172A),

      appBar: AppBar(
        title: Text("Статистика"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔥 HEADER
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),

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
                    color: Colors.black26,
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: Offset(0, 5),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Активність за тиждень",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Аналіз фізичної активності",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // 🔥 INFO ROW
            Row(
              children: [

                Expanded(
                  child: buildInfoCard(
                    "Середнє",
                    "${avg.toInt()}",
                    Icons.analytics,
                  ),
                ),

                SizedBox(width: 12),

                Expanded(
                  child: buildInfoCard(
                    "Максимум",
                    "$maxValue",
                    Icons.local_fire_department,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // 🔥 CHART CARD
            Expanded(
              child: Container(
                padding: EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                    ),
                  ],
                ),

                child: buildBarChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
          ),
        ],
      ),

      child: Column(
        children: [

          Icon(
            icon,
            color: Color(0xFF38BDF8),
            size: 28,
          ),

          SizedBox(height: 10),

          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBarChart() {
    final data = getLast7Days();

    final maxY = data.reduce((a, b) => a > b ? a : b) * 1.2;
    final avg = data.reduce((a, b) => a + b) / data.length;
    final maxValue = data.reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        maxY: maxY,

        alignment: BarChartAlignment.spaceAround,

        borderData: FlBorderData(show: false),

        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,

          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.white10,
              strokeWidth: 1,
            );
          },
        ),

        // 🔥 AVG LINE
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: avg,
              strokeWidth: 2,
              dashArray: [4, 4],
              color: Colors.white38,
            ),
          ],
        ),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,

              getTitlesWidget: (value, meta) {
                return Text(
                  "${(value ~/ 1000)}k",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),

          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,

              getTitlesWidget: (value, meta) {
                int index = value.toInt();

                if (index >= data.length) {
                  return Container();
                }

                List<String> days = [
                  "Пн",
                  "Вт",
                  "Ср",
                  "Чт",
                  "Пт",
                  "Сб",
                  "Нд"
                ];

                return Padding(
                  padding: const EdgeInsets.only(top: 8),

                  child: Text(
                    days[index % 7],

                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),

          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),

        barGroups: data.asMap().entries.map((entry) {
          int index = entry.key;
          int steps = entry.value;

          return BarChartGroupData(
            x: index,

            barRods: [
              BarChartRodData(
                toY: steps.toDouble(),

                width: 18,

                borderRadius: BorderRadius.circular(8),

                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,

                  colors: steps == maxValue
                      ? [
                    Color(0xFF14B8A6),
                    Color(0xFF2DD4BF),
                  ]
                      : [
                    Color(0xFF60A5FA),
                    Color(0xFF3B82F6),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}