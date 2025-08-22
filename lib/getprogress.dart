import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:session3/screens/habit_tracker/DailyHabitData.dart';

class DailyProgressData {
  final Map<String, DailyHabitData> dailyHabits;
  final int longestStreak;
  final String longestStreakStart;
  final String longestStreakEnd;
final Map<String, double> toDoProgress; 


  DailyProgressData({
    required this.dailyHabits,
    required this.longestStreak,
    required this.longestStreakStart,
    required this.longestStreakEnd,
     required this.toDoProgress,
        

  });
}
DateTime today = DateTime.now();
DateTime startOfWeek = today.subtract(Duration(days: today.weekday - 1));

DateTime startOfMonth = DateTime(today.year, today.month, 1);
DateTime startOfYear = DateTime(today.year, 1, 1);

Map<String, DailyHabitData> filterhabitsByWeek(Map<String, DailyHabitData> allData) {
  return Map.fromEntries(
    allData.entries.where((entry) {
      DateTime date = DateTime.parse(entry.key);
      return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
             date.isBefore(today.add(const Duration(days: 1)));
    }),
  );
}

Map<String, DailyHabitData> filterhabitsByMonth(Map<String, DailyHabitData> allData,int selectedYear,int selectedMonth) {
  return Map.fromEntries(
    allData.entries.where((entry) {
      DateTime date = DateTime.parse(entry.key);
      return date.year == selectedYear && date.month == selectedMonth;
    }),
  );
}
Map<String, double> filtertaskByMonth(Map<String, double> allData,int selectedYear,int selectedMonth) {
      
  allData.forEach((key, value) {
    print(",,,,,,,filtertaskByMonth,,,,,,: $key ------------- Progress: ${value}");
  });

  return Map.fromEntries(
    allData.entries.where((entry) {
      DateTime date = DateTime.parse(entry.key);
      return date.year == selectedYear && date.month == selectedMonth;
    }),
  );
}
Map<String, DailyHabitData> filterhabitsByYear(Map<String, DailyHabitData> allData,int selectedYear,int selectedMonth) {

  Map<int, List<double>> monthlyData = {};

  allData.forEach((key, value) {
    print("filterhabitsByYear------key:${key} ------------- Progress: ${value.progress}");

    DateTime? date;
    try {
      date = DateTime.parse(key);
    } catch (e) {
      date = null;
    }

    if (date != null && date.year == selectedYear) {
      int month = date.month; 
      monthlyData.putIfAbsent(month, () => []);

      monthlyData[month]!.add(value.progress);
    }
  });

  Map<String, DailyHabitData> monthlyAvg = {};
  for (int month = 1; month <= 12; month++) {
    if (monthlyData.containsKey(month)) {
      double avg = monthlyData[month]!.reduce((a, b) => a + b) / monthlyData[month]!.length;
      monthlyAvg[month.toString()] = DailyHabitData(
        checkedHabits: [],
        progress: avg,
        streak: 0,
      );
    } else {
      monthlyAvg[month.toString()] = DailyHabitData(
        checkedHabits: [],
        progress: 0,
        streak: 0,
      );
    }
  }

  return monthlyAvg;
}




Map<String, double> filtertaskByWeek(Map<String, double> allData) {

  DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));

  return Map.fromEntries(
    allData.entries.where((entry) {
      DateTime date = DateTime.parse(entry.key);
      return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
             date.isBefore(endOfWeek.add(const Duration(days: 1)));
    }),
  );
}




Map<String, double> filtertaskByYear(Map<String, double> allData,int selectedYear,int selectedMonth) {
  Map<int, List<double>> monthValues = {};

  allData.forEach((key, value) {
    final date = tryParseDate(key);
    if (date != null && date.year == selectedYear) {
      monthValues.putIfAbsent(date.month, () => []);
      monthValues[date.month]!.add(value);
    }
  });

  Map<String, double> monthlyAvg = {};
  for (int month = 1; month <= 12; month++) {
    if (monthValues.containsKey(month)) {
      double avg = monthValues[month]!.reduce((a, b) => a + b) / monthValues[month]!.length;
      monthlyAvg[month.toString()] = avg;
    } else {
      monthlyAvg[month.toString()] = 0;
    }
  }
  return monthlyAvg;
}




Future<DailyProgressData?> getDailyProgressData() async {
  try {
    final String userId = FirebaseAuth.instance.currentUser!.uid;


    final habitsCollection = FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("habitsCollection");

    final docSnapshot = await habitsCollection.doc('main').get();
    if (!docSnapshot.exists) return null;

    final data = docSnapshot.data();
    if (data == null) return null;

  
    Map<String, DailyHabitData> dailyHabits = {};
    if (data['daily_habits'] != null) {
      final dailyHabitsMap = (data['daily_habits'] ?? {}) as Map;
      dailyHabits = dailyHabitsMap.map(
        (key, value) => MapEntry(
          key,
          DailyHabitData(
            checkedHabits: List<String>.from(value['checkedHabits'] ?? []),
            progress: (value['progress'] ?? 0).toDouble(),
            streak: (value['streak'] ?? 0).toInt(),
          ),
        ),
      );
    }


    final int longestStreak = (data['longestStreak'] ?? 0).toInt();
 final String longestStreakStart = data['longestStreakStart'] ?? 
    DateTime.now().toIso8601String().split('T')[0];

final String longestStreakEnd = data['longestStreakEnd'] ?? 
    DateTime.now().toIso8601String().split('T')[0];


final progressDoc = await FirebaseFirestore.instance
    .collection("users")
    .doc(userId)
    .collection("toDo_daily_progress")
    .doc("main")
    .get();

Map<String, double> toDoProgress = {};
if (progressDoc.exists) {
  final progressData = progressDoc.data() ?? {};
  toDoProgress = progressData.map((key, value) {
    return MapEntry(
      key,
      (value['progress'] ?? 0).toDouble(),
    );
  });
}

    

    return DailyProgressData(
      dailyHabits: dailyHabits,
      longestStreak: longestStreak,
      longestStreakStart: longestStreakStart,
      longestStreakEnd: longestStreakEnd,
       toDoProgress: toDoProgress,
    );
  } catch (e) {
    print("Error getting daily progress data: $e");
    return null;
  }
}
DateTime? tryParseDate(String key) {
  try {
    return DateTime.parse(key); 
  } catch (_) {
    try {
      final parts = key.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (_) {}
    return null; 
  }
}
