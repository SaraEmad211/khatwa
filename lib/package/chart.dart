
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:session3/screens/habit_tracker/DailyHabitData.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PerformanceChart extends StatefulWidget {
  final String period; // Weekly - Monthly - Yearly
  final Map<String, DailyHabitData>? habitsProgress;
  final Map<String, double>? toDoProgress;

  const PerformanceChart({
    super.key,
    required this.period,
    required this.habitsProgress,
    required this.toDoProgress,
  });

  @override
  State<PerformanceChart> createState() => _PerformanceChartState();
}

class _PerformanceChartState extends State<PerformanceChart> {
  String selectedType = "habits"; // habits | tasks

  @override
  Widget build(BuildContext context) {
    double maxX;
    int step;
    List<FlSpot> habitsspots = [];
    List<FlSpot> toDoSpots = [];

    if (widget.period == "Yearly") {
   habitsspots = widget.habitsProgress!.entries.map((entry) {
    final month = double.tryParse(entry.key) ?? 0;

    final progress = entry.value.progress * 100;

    return FlSpot(month, progress);
  }).toList();

      if (widget.toDoProgress != null && widget.toDoProgress!.isNotEmpty) {
        toDoSpots = widget.toDoProgress!.entries.map((entry) {

          final month = double.tryParse(entry.key) ?? 0;
          return FlSpot(month, entry.value);
        }).toList();
      }
    } else {
      final sortedKeys = widget.habitsProgress!.keys.toList()
        ..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

      habitsspots = sortedKeys.map((key) {
        final date = DateTime.parse(key);
        final progress = (widget.habitsProgress![key]?.progress ?? 0) * 100;

        double xValue;
        if (widget.period == "Current Week") {
          xValue = date.weekday.toDouble();
        } else {
          xValue = date.day.toDouble();
        }
        return FlSpot(xValue, progress);
      }).toList();

      if (widget.toDoProgress != null && widget.toDoProgress!.isNotEmpty) {
        final sortedToDoKeys = widget.toDoProgress!.keys.toList()
          ..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

        toDoSpots = sortedToDoKeys.map((key) {
          final date = DateTime.parse(key);
          final progress = (widget.toDoProgress![key] ?? 0);

          double xValue;
          if (widget.period == "Current Week") {
            
            xValue = date.weekday.toDouble();
          } else {
            xValue = date.day.toDouble();
          }
          return FlSpot(xValue, progress.toDouble());
        }).toList();
      }
    }

    if (widget.period == "Current Week") {
      maxX = 7;
      step = 1;
    } else if (widget.period == "Monthly") {
      maxX = 30;
      step = 5;
    } else {
      maxX = 12;
      step = 1;
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text("Track by Habits"),
              selected: selectedType == "habits",
              onSelected: (_) {
                setState(() => selectedType = "habits");
              },
              selectedColor: Colors.red.shade300,
            ),
             SizedBox(width: 5.w),
            ChoiceChip(
              label: const Text("Track by Tasks"),
              selected: selectedType == "tasks",
              onSelected: (_) {
                setState(() => selectedType = "tasks");
              },
              selectedColor: Colors.blue.shade300,
            ),
          ],
        ),
         SizedBox(height: 20.w),

        Expanded(
          child: LineChart(
            LineChartData(
              backgroundColor: Colors.white,
              gridData: FlGridData(show: true),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  axisNameWidget: const Text(
                    "Progress %",
                    style: TextStyle(color: Colors.white),
                  ),
                  axisNameSize: 30,
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 20,
                    getTitlesWidget: (value, meta) {
                      if (value % 20 == 0) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        );
                      }
                      return Container();
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: step.toDouble(),
                    getTitlesWidget: (value, meta) {
  if (widget.period == "Current Week") {
   
    const weekDays = {
      1: "Mon",
      2: "Tue",
      3: "Wed",
      4: "Thu",
      5: "Fri",
      6: "Sat",
      7: "Sun",
    };

    final dayName = weekDays[value.toInt()];
    if (dayName != null) {
      return Text(
        dayName,
        style: const TextStyle(fontSize: 12, color: Colors.white),
      );
    }
    return Container();
  } else if (widget.period == "Yearly") {
   
    const months = {
      1: "Jan",
      2: "Feb",
      3: "Mar",
      4: "Apr",
      5: "May",
      6: "Jun",
      7: "Jul",
      8: "Aug",
      9: "Sep",
      10: "Oct",
      11: "Nov",
      12: "Dec",
    };

    final monthName = months[value.toInt()];
    if (monthName != null) {
      return Padding(
        padding: const EdgeInsets.all(5.0),
        child: Transform.rotate(
          angle: -0.8, 
          child: Text(
            monthName,
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
        ),
      );

    }
    return Container();
  } else {
   
    if (value % step == 0) {
      return Text(
        value.toInt().toString(),
        style: const TextStyle(fontSize: 12, color: Colors.white),
      );
    }
    return Container();
  }
}

                  ),
                ),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              minX: 1,
              maxX: maxX.toDouble(),
              minY: 0,
              maxY: 100,
              lineBarsData: [
                if (selectedType == "habits")
                  LineChartBarData(
                    spots: habitsspots,
                    isCurved: true,
                    color: Colors.red,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(show: false),
                  ),
                if (selectedType == "tasks")
                  LineChartBarData(
                    spots: toDoSpots,
                    isCurved: true,
                    color: Colors.blue,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(show: false),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
