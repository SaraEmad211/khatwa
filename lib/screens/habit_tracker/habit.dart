class Habit{
  bool ischecked=false;
  String name="";
  List<String> days=[];
    Habit({required this.name, required this.ischecked,required this.days});
    factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      name: map['name'] ?? '',
      ischecked: map['ischecked'] ?? false,
      days: List<String>.from(map['days'] ?? []),    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ischecked': ischecked,
      'days': days,
    };}

}