// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'habit.dart';

class ManageHabits extends StatefulWidget {
  final List<Habit> habits;
  final CollectionReference<Map<String, dynamic>> habitsCollection;
  final List<String> weekDays;
  final Function updateFirebase;

  const ManageHabits({
    super.key,
    required this.habits,
    required this.habitsCollection,
    required this.weekDays,
    required this.updateFirebase,
  });

  @override
  State<ManageHabits> createState() => _ManageHabitsState();
}

class _ManageHabitsState extends State<ManageHabits> {
  List<Habit> filteredHabits = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredHabits = widget.habits;
  }

  void filterHabits(String query) {
    setState(() {
      filteredHabits = widget.habits
          .where((habit) =>
              habit.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> addHabitDialog() async {
    TextEditingController nameController = TextEditingController();
    List<bool> localSelectedDays = List.filled(7, false);

    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xffEDE8FA),
              title: const Text("Add Habit"),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Title"),
                    ),
                    ...List.generate(7, (index) {
                      return CheckboxListTile(
                        title: Text(widget.weekDays[index]),
                        value: localSelectedDays[index],
                        onChanged: (val) {
                          setDialogState(() {
                            localSelectedDays[index] = val!;
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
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
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) return;

                    final newHabit = Habit(
                      name: nameController.text.trim(),
                      ischecked: false,
                      days: [
                        for (int i = 0; i < 7; i++)
                          if (localSelectedDays[i]) widget.weekDays[i]
                      ],
                    );

                    setState(() {
                      widget.habits.add(newHabit);
                      filteredHabits = widget.habits;
                    });

                    await widget.updateFirebase();
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                )
              ],
            );
          },
        );
      },
    );
  }

  Future<void> editHabitDialog(Habit habit) async {
    TextEditingController nameController =
        TextEditingController(text: habit.name);
    List<bool> localSelectedDays = List.generate(
        7, (index) => habit.days.contains(widget.weekDays[index]));

    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Text("Edit Habit"),
                  const Spacer(),
                  TextButton(
               onPressed: () async {
                      setState(() {
                        widget.habits.remove(habit);
                        filteredHabits = widget.habits;
                      });
                      await widget.updateFirebase();
                      Navigator.pop(context);
                    },
                    child:Image.asset("assets/delete.png", width: 30.w, 
  height: 30.h,),

                  )
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Title"),
                    ),
                    ...List.generate(7, (index) {
                      return CheckboxListTile(
                        title: Text(widget.weekDays[index]),
                        value: localSelectedDays[index],
                        onChanged: (val) {
                          setDialogState(() {
                            localSelectedDays[index] = val!;
                          });
                        },
                      );
                    }),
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
                    child: const Text("Cancel")),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
                    onPressed: () async {
                      setState(() {
                        habit.name = nameController.text.trim();
                        habit.days = [
                          for (int i = 0; i < 7; i++)
                            if (localSelectedDays[i]) widget.weekDays[i]
                        ];
                      });
                      await widget.updateFirebase();
                      Navigator.pop(context);
                    },
                    child: const Text("Save"))
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
               appBar: AppBar(  title: Text("Manage Habits",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
      leading:  IconButton(
    icon: Icon(Icons.arrow_back,color: Colors.white,),
    onPressed: () {
Navigator.pushNamedAndRemoveUntil(context, "habit_tracker_tab", (route) => false);
    },
      ),),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff674595),
        onPressed: addHabitDialog,
       child: Image.asset("assets/add habit.png"),
      ),
      //backgroundColor: const Color.fromARGB(255, 137, 108, 176),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10.r),
            child: TextField(
              controller: searchController,
              onChanged: filterHabits,
              decoration: const InputDecoration(
                labelText: "Search Habit",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredHabits.length,
              itemBuilder: (context, index) {
                final habit = filteredHabits[index];
                return Card(
  elevation: 4,
  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12.r),
  ),
  color: const Color(0xffEDE8FA),
  child: ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leading: Icon(Icons.check_circle_outline, color: Colors.deepPurple),
    title: Text(
      habit.name,
      style:  TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.bold,
        fontSize: 18.sp,
      ),
    ),
    subtitle: Text(
      habit.days.join(", "),
      style: const TextStyle(color: Colors.grey),
    ),
    trailing: Icon(Icons.edit, color: Colors.deepPurple),
    onTap: (){editHabitDialog(habit);},
    onLongPress: () => editHabitDialog(habit),
  ),
);

               
              },
            ),
          )
        ],
      ),
    );
  }
}
