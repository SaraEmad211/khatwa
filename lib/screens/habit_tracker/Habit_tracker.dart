// ignore_for_file: file_names, camel_case_types, non_constant_identifier_names, use_build_context_synchronously, duplicate_ignore

import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/LoadingScreen.dart';
import 'package:session3/package/drawer.dart';
import 'package:session3/screens/habit_tracker/DailyHabitData.dart';
import 'package:session3/screens/habit_tracker/Manage_Habits.dart';
import 'package:session3/screens/habit_tracker/habit.dart';
// import 'package:session3/package/backbutton.dart';
import 'package:table_calendar/table_calendar.dart';
// import 'package:shared_preferences/shared_preferences.dart';




class habit_tracker extends StatefulWidget {
  const habit_tracker({super.key});

  @override
  State<habit_tracker> createState() => _habit_trackerState();
}

class _habit_trackerState extends State<habit_tracker> {
List <QueryDocumentSnapshot>data=[];
CollectionReference<Map<String, dynamic>>? habitsCollection;
List<Habit> habits = [];
int global_streak=0;
Set<String> completedDays = {};
List<String> weekDays = [ 'Mon', 'Tue', 'Wed', 'Thu', 'Fri','Sat', 'Sun'];
String todayName='';
// Map<String, List<String>> dailyHabits = {}; //key : day , value : list of habits that checked
Map<String, DailyHabitData> dailyHabits = {}; //key : day , value : list of habits that checked

DateTime? lastStreakUpdateDate;
Timer? dateChangeTimer;
DateTime lastCheckedDate = DateTime.now();
CalendarFormat _calendarFormat = CalendarFormat.month;
DateTime _focusedDay = DateTime.now();
DateTime? _selectedDay;
List<bool> selectedDays = List.filled(7, false); 
DateTime now = DateTime.now();
int longestStreak=0 ;
bool isLoading = true;

bool isYesterday(DateTime date) {
  final today = DateTime.now();
  final yesterday = DateTime(today.year, today.month, today.day).subtract(Duration(days: 1));
  final onlyDate = DateTime(date.year, date.month, date.day);

  return onlyDate == yesterday;
}

@override
void initState() {
  super.initState();
  initializeData().then((_) {
  
// longestStreak = dailyHabits.values.map((h) => h.streak).fold(0, (prev, elem) => elem > prev ? elem : prev);

    now = DateTime.now();
    todayName = weekDays[(now.weekday-1)];

    final today = DateTime(now.year, now.month, now.day);

    if (lastStreakUpdateDate == null || !isSameDate(today, lastStreakUpdateDate!)) {
      for (var habit in habits) {
        habit.ischecked = false;
      }
      lastStreakUpdateDate = today;
      update_firebase();
    }

    dateChangeTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      final now = DateTime.now();
      final nowDate = DateTime(now.year, now.month, now.day);

      if (!isSameDate(nowDate, lastCheckedDate)) {
        resetHabitsForNewDay();
        lastCheckedDate = nowDate;
    todayName = weekDays[(now.weekday-1 )];
        update_firebase();
        setState(() {});
      }
    });

    setState(() {});
  });
}

/////////////////////////////////////////////////////
Future<void> initializeData() async {
  final String userId = FirebaseAuth.instance.currentUser!.uid;

  habitsCollection = FirebaseFirestore.instance
      .collection("users")
      .doc(userId)
      .collection("habitsCollection");

  final docSnapshot = await habitsCollection!.doc('main').get();

  if (docSnapshot.exists) {
    final data = docSnapshot.data()!;
    // global_streak = data['global_streak'] ?? 0;
if (data['completed_days'] != null) {
  List<String> daysList = (data['completed_days'] as List).map((e) {
    final d = DateTime.parse(e);
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }).toList();

  daysList.sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

DateTime? latestachievedDate;
if (daysList.isNotEmpty) {
  latestachievedDate = DateTime.parse(daysList.last);
}

 
  print("'''''''''''''''''''''''''''''''''''''''''''''''''''''''");
   print(latestachievedDate);
     print("'''''''''''''''''''''''''''''''''''''''''''''''''''''''");


final today = DateTime.now();
           

if (latestachievedDate != null &&
    (isYesterday(latestachievedDate) || isSameDate(today, latestachievedDate)))
{
           global_streak = data['global_streak'] ?? 0;
  } else {
   global_streak = 0;
  }
  completedDays = daysList.toSet();

}
if (data['daily_habits'] != null) {
  final dailyHabitsMap = (data['daily_habits'] ?? {}) as Map;

  dailyHabits =  dailyHabitsMap.map(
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

    final lastDate = data['last_date'];
    if (lastDate != null && lastDate != '') {
      lastStreakUpdateDate = DateTime.tryParse(lastDate);
    }

    final habitsList = (data['habits'] ?? []) as List<dynamic>;
habits = habitsList.map((h) => Habit.fromMap(h)).toList();

  }

 if (!mounted) return; 
  setState(() {
    isLoading=false;
  });}
//////////////////////////////////////////////////////////////////

@override
void dispose() {
  dateChangeTimer?.cancel();
  super.dispose();
}
////////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
     if (isLoading) {
    return const LoadingScreen(message: 'Loading your habits...');
  }


    return PopScope(
           onPopInvokedWithResult: (didPop, result) async {
             if (didPop) {
        await update_firebase();

        }
           },

      child: Scaffold(
        endDrawer: dr_awer(context),
    
        floatingActionButton:FloatingActionButton(onPressed: () {
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => ManageHabits(
      habits: habits,
      habitsCollection: habitsCollection!,
      weekDays: weekDays,
      updateFirebase: update_firebase,
    ),
  ),
);
update_streak();
        },
        child: Icon(Icons.task),),
        backgroundColor: Color.fromARGB(255, 137, 108, 176),
        appBar: AppBar(
          title: Text("My Habits",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold)),
            // leading: backbutton (context),

           actions: [
    Builder(
      builder: (context) => IconButton(
        icon: Icon(Icons.menu_open,color: Colors.white,), 
        onPressed: () {
          Scaffold.of(context).openEndDrawer(); 
        },
      ),
    ),
  ],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10.h,),
                habits_container(context),
                SizedBox(height: 20.h,),
                  SizedBox(
  width: 300.w,
  child: progressBarWithEmoji(),
),

                   SizedBox(height: 20.h),
                  Text(
                    "🔥 Streak: $global_streak",
                    style: TextStyle(color: Colors.white, fontSize: 18.sp),
                  ),
            
            SizedBox(height:20.h,),
            calender(),
            SizedBox(height:20.h,)
              ],
            ),
          ),
        ),
      ),
    );
  }

Container calender() {
  return Container(
                  width: 320.w,
          
           decoration: BoxDecoration(
                color: Color(0xff674595),
                borderRadius: BorderRadius.circular(20.r)
                ),  child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              availableGestures: AvailableGestures.none,
            selectedDayPredicate: (day) => _selectedDay != null && isSameDate(day, _selectedDay!),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
               if (_calendarFormat != format) {
  setState(() {
    _calendarFormat = format;
  });
}
              },
              daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
                fontWeight: FontWeight.bold,
            ),
            weekendStyle: TextStyle(
              color: Colors.pinkAccent,
              fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          
            ),
          ),
          headerStyle: HeaderStyle(
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
             formatButtonVisible: false,
          
            
            titleCentered: true, 
         
             leftChevronIcon: Icon(Icons.chevron_left, color: Colors.pinkAccent),
            rightChevronIcon: Icon(Icons.chevron_right, color: Colors.pinkAccent),
          ),
          
            calendarStyle: CalendarStyle(
              defaultTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              weekendTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          
              ),
              todayTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          
              ),
              selectedTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          
              ),
            ),
            calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, _) {
              return _buildDayCell(day);
            },
            todayBuilder: (context, day, _) {
              return _buildDayCell(day, isToday: true);
            },
            selectedBuilder: (context, day, _) {
              return _buildDayCell(day, isSelected: true);
            },
          ),
          
         
            ),
          );
}

LinearProgressIndicator progressbar() {
  
  return LinearProgressIndicator(
                         value: getProgress(),
                         backgroundColor: Colors.white24,
                         valueColor: AlwaysStoppedAnimation<Color>(Color(0xffD8B4F4)),
                         minHeight:20.h,
                         borderRadius: BorderRadius.circular(20.r),
                       );
}

Container habits_container(BuildContext context) {
final selectedDate = _selectedDay ?? DateTime.now();
final selectedDayName = weekDays[selectedDate.weekday - 1];
final selectedDateStr = "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
final checkedHabitsForDay = dailyHabits[selectedDateStr]?.checkedHabits??[] ;

  return Container(
                decoration: BoxDecoration(
  color: Color(0xff674595),
  borderRadius: BorderRadius.circular(20.r),
  boxShadow: [
    BoxShadow(
      color: Colors.black26,
      blurRadius: 5,
      offset: Offset(0,2),
    ),
  ],
)
,
                width: 300.w,
               child: Column(
                children:  habits
    .where((habit) => habit.days.contains(selectedDayName)) 
    .map(
                  (habit){
                    return CheckboxListTile(
                       title: MaterialButton(
                        onPressed: (){},
                      onLongPress: () {
List<bool> localSelectedDays = List.generate(7,(index) => habit.days.contains(weekDays[index]),
);
TextEditingController editNameController = TextEditingController(text: habit.name);

edit_habits(context, editNameController, localSelectedDays, habit);
},

                         child:
                      
 
                         Text(
                                           habit.name,
                                           style: TextStyle(color: Colors.white),
                           )
                       ),
                          checkColor: Color(0xff674595),
                         activeColor: Color(0xffDBB8F6),
                         side: BorderSide(color: Colors.white),
                         value: checkedHabitsForDay.contains(habit.name),
                   onChanged: (bool? newValue) async {
  final selectedDate = _selectedDay ?? DateTime.now();
  if (!isSameDate(selectedDate, DateTime.now())) return;
  habit.ischecked = newValue!;

            final today = DateTime.now();
final todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

if (newValue == true) {
      dailyHabits.putIfAbsent(
    todayStr,
    () => DailyHabitData(
      checkedHabits: [],
      progress: 0.0,
      streak: 0,
    ),
  );  //add key if not exist
  if (!dailyHabits[todayStr]!.checkedHabits.contains(habit.name)) {
    dailyHabits[todayStr]!.checkedHabits.add(habit.name);
  }
    
} 
else {
   dailyHabits[todayStr]!.checkedHabits.remove(habit.name);  //habit is un checked
}
              update_streak();
setState(() {});
  dailyHabits[todayStr]!.progress= getProgress();
    dailyHabits[todayStr]!.streak= global_streak;
          await update_firebase();  //to ubdate streak & dailyHabits
  

          }
          );},
          
                  
                ).toList(),
               ),
              );
}

Future<dynamic> edit_habits(BuildContext context, TextEditingController editNameController, List<bool> localSelectedDays, Habit habit) {
  return showDialog(
context: context,
builder: (context) {
  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setDialogState) {
      return AlertDialog(
        backgroundColor: Color(0xffEDE8FA),
        title: Row(
          children: [
            Text("Edit Habit"),
            SizedBox(width: 60.w,),
             TextButton(
onPressed: () async {
 
setState(() {
  habits.remove(habit);
});

 await update_firebase();

Navigator.pop(context);
},
child:Image.asset("assets/delete.png", width: 30.w, 
  height: 30.h,),
),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editNameController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              Column(
                children: List.generate(7, (index) {
                  return checkBoxlist_days(index, localSelectedDays, setDialogState);
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
                style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
      backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
            onPressed: () {
              // Update habit details
              setState(() {
                habit.name = editNameController.text.trim();
                habit.days = [
                  for (int i = 0; i < 7; i++)
                    if (localSelectedDays[i]) weekDays[i]
                ];
              });

              Navigator.pop(context);
            },
            child: Text("Save"),
          ),
         

        ],
      );
    },
  );
},
);
}

update_firebase() async {
   longestStreak = dailyHabits.values.map((h) => h.streak).fold(0, (prev, elem) => elem > prev ? elem : prev);
    String? longestStreakStart;
  String? longestStreakEnd;
if (longestStreak > 0) {
  for (var entry in dailyHabits.entries) {
    if (entry.value.streak == longestStreak) {
      longestStreakEnd = entry.key;
      DateTime end = DateTime.parse(longestStreakEnd);
      DateTime start = end.subtract(Duration(days: longestStreak - 1));
      longestStreakStart = start.toIso8601String().split('T')[0];
      break; 
    }
  }
} else {
 final today = DateTime.now();
  final todayStr = today.toIso8601String().split('T')[0];
  longestStreakStart = todayStr;
  longestStreakEnd = todayStr;
}


  await habitsCollection!
.doc('main')
.set({
  'global_streak': global_streak,
  'last_date': lastStreakUpdateDate?.toIso8601String() ?? '',
  'habits': habits.map((h) => h.toMap()).toList(),
'completed_days': completedDays.toList(),
  'progress':getProgress(),
'daily_habits': dailyHabits.map((key, value) => MapEntry(key, value.toMap())),
"longestStreak":longestStreak,
'longestStreakStart': longestStreakStart,
  'longestStreakEnd': longestStreakEnd
});
}

  CheckboxListTile checkBoxlist_days(int index, List<bool> localSelectedDays, StateSetter setDialogState) {
    return CheckboxListTile(
                    title: Text(weekDays[index]),
                    value: localSelectedDays[index],
                    onChanged: (bool? newValue) {
                      setDialogState(() {
                        localSelectedDays[index] = newValue!;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Color(0xffDBB8F6),
                    checkColor: Colors.white,
                  );
  }
  

double getProgress() {
  final today = DateTime.now();
  final todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
  final todayHabits = habits.where((h) => h.days.contains(todayName)).toList();
  int done = todayHabits.where((h) => dailyHabits[todayStr]?.checkedHabits.contains(h.name) ?? false).length;
  
  int total = todayHabits.length;
print("done: $done");
print("total: $total");
print("/////////////////////////////////////////////////////////////////////////////${done / total}");

  if (total == 0) return 0;
  return done / total;
}


  bool isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
bool update_streak() {
  final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
  print("/////////////////////////////////////////////////////////////////////////////${getProgress()}");
  final isFullProgress = (getProgress() == 1.0);
        
  if (isFullProgress) {
    if (!completedDays.contains(todayStr)) {
      global_streak++;
      lastStreakUpdateDate = today;
      completedDays.add(todayStr);
      return true;
    }
  } 
  else {
    if (completedDays.contains(todayStr)) {
      global_streak = (global_streak > 0) ? global_streak - 1 : 0;
      completedDays.remove(todayStr);
      lastStreakUpdateDate = null;
      return true;
    }
  }

  return false;
}


void resetHabitsForNewDay() {
  for (var habit in habits) {
    habit.ischecked = false;
  }
}

Widget _buildDayCell(DateTime day, {bool isToday = false, bool isSelected = false}) {
String dayStr = "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";
bool isCompleted = completedDays.contains(dayStr);

  Color? bgColor=Colors.transparent;

  if (isCompleted) {
    bgColor = Colors.green;
  } else if (isSelected) {
    bgColor = Colors.deepPurple;
  } else if (isToday) {
    bgColor = Colors.purple;
  }

  
    return Container(
      margin: const EdgeInsets.all(6.0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
      ),
      alignment: Alignment.center,
      child: Text(
        '${day.day}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  

 

}
String getProgressEmoji(double progress) {
  if (progress == 0) return "😔";       // 0%
  else if (progress > 0 && progress < 0.5) return "🙂"; // 1%-49%
  else if (progress >= 0.5 && progress < 1) return "😃"; // 50%-99%
  else return "🏆";                     // 100%
}
Widget progressBarWithEmoji() {
  double progress = getProgress();
  String emoji = getProgressEmoji(progress);

  return Column(
    children: [
      Text(
        emoji,
        style: TextStyle(fontSize: 40.sp),
      ),
      SizedBox(height: 8.h),
      LinearProgressIndicator(
        value: progress,
        backgroundColor: Colors.white24,
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xffD8B4F4)),
        minHeight: 20.h,
        borderRadius: BorderRadius.circular(20.r),
      ),
    ],
  );
}

}
