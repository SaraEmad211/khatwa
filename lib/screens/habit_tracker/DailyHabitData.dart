class DailyHabitData {
  final List<String> checkedHabits; 
 double progress; 
int streak;

  DailyHabitData({
    required this.checkedHabits,
    required this.progress,
        required this.streak,

  });
  
  Map<String, dynamic> toMap() {
    return {
      'checkedHabits': checkedHabits,
      'progress': progress,
      'streak': streak,
    };
  }

 
  factory DailyHabitData.fromMap(Map<String, dynamic> map) {
    return DailyHabitData(
      checkedHabits: List<String>.from(map['checkedHabits'] ?? []),
      progress: (map['progress'] ?? 0.0).toDouble(),
      streak: map['streak'] ?? 0,
    );
  }
}
