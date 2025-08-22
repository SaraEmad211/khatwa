import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/drawer.dart';
import 'package:session3/screens/to_do_list/addTask.dart';
import 'package:session3/package/horizontal_calendar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:session3/screens/to_do_list/priorityMatrix.dart';

class ToDoList extends StatefulWidget {
  
  const ToDoList({super.key});

  @override
  State<ToDoList> createState() => _ToDoListState();
}

class _ToDoListState extends State<ToDoList> {
        bool showMatrix = false;

  List<String> monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
List tasks=[];
String currentMonthName = "";
    DateTime? selectedDateFromCalendar=DateTime.now();

@override
void initState() {
  super.initState();

   currentMonthName = monthNames[DateTime.now().month - 1];
   get_data();
}

void get_data() async {
   QuerySnapshot<Map<String, dynamic>> data=await FirebaseFirestore.instance.collection("users").doc(FirebaseAuth.instance.currentUser!.uid).collection("tasks_collection").get();
setState(() {
  tasks = data.docs
      .map((doc) {
        var t = doc.data();
        t["id"] = doc.id;
        return t;
      })
      .where((task) {
        if (selectedDateFromCalendar == null || task["date"] == null) return false;

      
   DateTime  taskDate = DateTime.parse(task["date"]);

       
        return taskDate.year == selectedDateFromCalendar!.year &&
            taskDate.month == selectedDateFromCalendar!.month &&
            taskDate.day == selectedDateFromCalendar!.day;
      })
      .toList();
        tasks.sort((a, b) => getPriority(a).compareTo(getPriority(b)));

});

       if (tasks.isNotEmpty) {
    int doneCount = tasks.where((task) => task["isDone"] == true).length;
    double progress = (doneCount / tasks.length) * 100;

    saveDailyProgress(progress); 
  }
}

int getPriority(Map<String, dynamic> task) {
  final urgency = task['urgency'] ?? "Low";
  final importance = task['importance'] ?? "Low";

  if (importance == 'High' && urgency == 'High') return 1; 
  if (importance == 'High' && urgency == 'Low') return 2;  
  if (importance == 'Low' && urgency == 'High') return 3; 
  return 4; 
}
void saveDailyProgress(double progress) async {
  String dateKey =
    "${selectedDateFromCalendar!.year.toString().padLeft(4, '0')}-"
    "${selectedDateFromCalendar!.month.toString().padLeft(2, '0')}-"
    "${selectedDateFromCalendar!.day.toString().padLeft(2, '0')}";

  await FirebaseFirestore.instance
      .collection("users")
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection("toDo_daily_progress")
      .doc("main") 
      .set({
    dateKey: {
      "progress": progress,
    }
  }, SetOptions(merge: true)); 
}


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      endDrawer: dr_awer(context),

      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 120, 46, 188),
              title: Text(currentMonthName , style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255), fontSize: 24.sp),
),
      actions: [
          IconButton(
            icon: Icon(showMatrix ? Icons.list : Icons.grid_view,color: Colors.white,),
            onPressed: () {
              setState(() {
                showMatrix = !showMatrix;
              });
            },
          ),
        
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
   
      
      floatingActionButton:Transform.translate(
  offset: Offset(0, -10), 
        child: FloatingActionButton(
          onPressed: () async {
           await Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => Addtask(nameOfButton: "Create"),
  ),
);
  get_data();
          },
          backgroundColor: Color.fromARGB(255, 120, 46, 188),
          child: Icon(Icons.add,color: Colors.white,),
        ),
      ),

   
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        backgroundColor: Colors.white,
        
      body: SingleChildScrollView(child: Column(
        children: [
          Container(
            height: 150.h,
            decoration: BoxDecoration(color: Color.fromARGB(255, 120, 46, 188)),
            child: Column(children: [
                            HorizontalDatePicker( onDateSelected: (date) {
    setState(() {
      selectedDateFromCalendar = date;
    });
    get_data();
   
  },),
            ],),
          ),
          showMatrix?
          Column(
  children: [
    Row(
      children: [
        RotatedBox(
          quarterTurns: 3,
          child: Row(
            children: [
              Text("Low Urgent"),
              SizedBox(width: 70.h,),
               Text("High Urgent"),

            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: PriorityMatrixWidget(tasks: tasks.cast<Map<String, dynamic>>(),selectedDateFromCalendar: selectedDateFromCalendar,),
        ),
      ],
    ),
     SizedBox(height: 8.h),
Row(
  
            children: [
                            SizedBox(width: 50.w,),

              Text("Low Importace"),
              SizedBox(width: 70.w,),
                            Text("High Importace"),

            ],
          ),  ],
)
:
           ListView.builder(
             padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            shrinkWrap: true,
physics: NeverScrollableScrollPhysics(),

            itemBuilder: (context,index){
final task = tasks[index];
final isDone = task["isDone"] ?? false;
final title = task["name"] ?? "No title";
final startTime = task["startTime"] ?? "00:00";
final endTime = task["endTime"] ?? "00:00";  
final taskId = task["id"];
            return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
children: [
        SizedBox(
              width: 50.w,
              child: Text(
                startTime.split("–")[0],
                style:  TextStyle(fontSize: 12.sp, color: Colors.grey),
              ),
            ),
             Column(
              children: [
                Container(
                  width:  10.w,
                  height: 10.h,
                  decoration: BoxDecoration(
                    color: isDone ? Colors.grey : Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
                if (index != tasks.length - 1)
                  Container(
                    width:  2.w,
                    height: 50.h,
                    color: Colors.grey.shade300,
                  ),
              ],),
                           SizedBox(width: 8.w),
 Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  Text(
                    "$startTime - $endTime",
                    style: const TextStyle(color: Colors.grey),
                  ),


                ],
              ),
            ),
             Row(
              children: [
                Checkbox(
                  value: isDone,
                  onChanged: (newValue) async {

 await FirebaseFirestore.instance
        .collection("users")
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection("tasks_collection")
        .doc(taskId)
        .update({
      "isDone": newValue,
    });              
    setState(() {
      tasks[index]["isDone"] = newValue;
         if (tasks.isNotEmpty) {
    int doneCount = tasks.where((task) => task["isDone"] == true).length;
    double progress = (doneCount / tasks.length) * 100;

    saveDailyProgress(progress); 
  }
    });
   
        },

                  activeColor: Colors.blue,
                ),
                TextButton(
  onPressed: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Addtask(nameOfButton: "Detail", taskid: taskId),
      ),
    );
    get_data();
  },
 
  child: const Text(
    "detail",
    style: TextStyle(color: Colors.grey),
  ),
)
,
              ],
            ),

],
              );
            })
            

        ],
      ),),   );
  }
}
