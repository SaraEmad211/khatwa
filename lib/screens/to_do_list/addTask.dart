import 'package:alarm/alarm.dart';
import 'package:alarm/model/alarm_settings.dart';
import 'package:alarm/model/notification_settings.dart';
import 'package:alarm/model/volume_settings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:session3/screens/to_do_list/task.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

  // import 'package:permission_handler/permission_handler.dart';


// ignore: must_be_immutable
class Addtask extends StatefulWidget {
  String nameOfButton;
 final String? taskid;
   Addtask({super.key,required this.nameOfButton, this.taskid});

  @override
  State<Addtask> createState() => _AddtaskState();
}

class _AddtaskState extends State<Addtask> {
  TextEditingController name=TextEditingController();
    TextEditingController desc=TextEditingController();

   DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
    TimeOfDay? reminderTime;

  bool  isSwitched=false;
  String? urgency = "Low"; 
  String? importance = "Low";

  TextEditingController descriptionController = TextEditingController();
  bool remindMe = false;
  // ignore: non_constant_identifier_names
  CollectionReference<Map<String, dynamic>> tasks_collection= FirebaseFirestore.instance.collection("users").doc(FirebaseAuth.instance.currentUser!.uid).collection("tasks_collection");


  @override
  void initState()  {
    // TODO: implement initState
    super.initState();
     startTime=TimeOfDay.now();
    endTime=startTime;
    selectedDate=DateTime.now();
    isSwitched=false;
if (widget.taskid != null) {
    initialzedata();
  }  
   
    
  }
  Future<void> initialzedata() async {
 DocumentSnapshot docSnapshot = await tasks_collection.doc(widget.taskid).get();
setState(() {
   var data = docSnapshot.data() as Map<String, dynamic>;
 selectedDate=DateTime.parse(data["date"]);
    startTime=parseTime(data["startTime"]);
    endTime=parseTime(data["endTime"]);
    name.text=data["name"];
    desc.text=data["description"];
        isSwitched=data["isSwitched"];
        urgency=data["urgency"];
        importance=data["importance"];

});
 

   
   
  }
   addTask_database() async {
    if (name.text.isEmpty || selectedDate == null || startTime == null || endTime == null) {
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Please fill in all required fields.')),
  );
  return;}
   if (selectedDate!.isBefore(DateTime.now().subtract(Duration(days: 1)).copyWith(
    hour: 0, minute: 0, second: 0, millisecond: 0))) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Date can\'t be in the past.')),
    );
    return;
  }
  final nowDate = DateTime.now();
final today = DateTime(nowDate.year, nowDate.month, nowDate.day);
final pickedDate = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day);

if (pickedDate.isAtSameMomentAs(today) && endTime!.isBefore(startTime!)) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('End time must be after start time.')),
  );
  return;
}

           Task task=Task(name: name.text,desciption:desc.text, startTime: startTime, endTime: endTime, reminderTime: reminderTime, date: selectedDate,isDone: false,isSwitched:isSwitched
           ,importance: importance,urgency: urgency
);
final docRef = await tasks_collection.add(task.toMap());

           if(isSwitched){
           
DateTime taskStartDateTime = DateTime(
  selectedDate!.year,
  selectedDate!.month,
  selectedDate!.day,
  startTime!.hour,
  startTime!.minute,
);

DateTime reminderDateTime = taskStartDateTime.subtract(Duration(minutes: 5));

if (reminderDateTime.isBefore(DateTime.now())) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Reminder time is in the past!')),
  );
  return;
}

final alarmSettings = AlarmSettings(
  id: docRef.id.hashCode, 
  dateTime: reminderDateTime,
  assetAudioPath: 'assets/audio/Security alarm.mp3', 
  loopAudio: true,
  vibrate: true,
  volumeSettings: VolumeSettings.fade(
    volume: 0.8,
    fadeDuration: Duration(seconds: 3),
    volumeEnforced: true,
  ),
  notificationSettings: NotificationSettings(
    title: '⏰ Task Reminder',
    body: 'Your task "${name.text}" starts in 5 minutes!',
    stopButton: 'Stop',
    // icon: Icons.notification_important,
  ),
);
// _checkAndRequestPermissions();
await Alarm.set(alarmSettings: alarmSettings);

           }
           
  }
  delete_database() async {
   if (widget.taskid != null) {
    await tasks_collection.doc(widget.taskid).delete();
 final alarmId = widget.taskid.hashCode;
    await Alarm.stop(alarmId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task deleted successfully')),
    );

    Navigator.of(context).pop();
  }}
 Future<void> update_database() async {
  if (name.text.isEmpty || selectedDate == null || startTime == null || endTime == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please fill in all required fields.')),
    );
    return;
  }

  final docRef = tasks_collection
      .doc(widget.taskid);

  final snapshot = await docRef.get();

  if (!snapshot.exists) return;

  final oldData = snapshot.data()!;

  Task newTask = Task(
    name: name.text,
    desciption: desc.text,
    startTime: startTime,
    endTime: endTime,
    reminderTime: reminderTime,
    date: selectedDate,
    isDone: oldData['isDone'] ?? false, 
    isSwitched: isSwitched,
    importance: importance,
    urgency: urgency
  );

  final newData = newTask.toMap();

 
  newData.removeWhere((key, value) => value == null);

  bool isDifferent = false;

  for (final key in newData.keys) {
    if ("${oldData[key]}" != "${newData[key]}") {
      isDifferent = true;
      break;
    }
  }

  if (isDifferent) {
    await docRef.update(newData);
    final alarmId = widget.taskid.hashCode;

    if (!isSwitched) {
      
      await Alarm.stop(alarmId);
    } else {
      
      DateTime taskStartDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        startTime!.hour,
        startTime!.minute,
      );

      DateTime reminderDateTime = taskStartDateTime.subtract(Duration(minutes: 5));

      if (reminderDateTime.isAfter(DateTime.now())) {

        final alarmSettings = AlarmSettings(
          id: alarmId,
          dateTime: reminderDateTime,
          assetAudioPath: 'assets/audio/alarm.mp3',
          loopAudio: true,
          vibrate: true,
          volumeSettings: VolumeSettings.fade(
            volume: 1,
            fadeDuration: Duration(seconds: 5),
            volumeEnforced: true,
          ),
          notificationSettings: NotificationSettings(
            title: '⏰ Task Reminder',
            body: 'Your task "${name.text}" starts in 5 minutes!',
            stopButton: 'Stop',
          ),
        );
          await Alarm.stop(alarmId);
          // _checkAndRequestPermissions();
        await Alarm.set(alarmSettings: alarmSettings);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reminder time is in the past!')),
        );
      }
    }

    }
   
}


TimeOfDay parseTime(String timeString) {
  final parts = timeString.split(":");
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);
  return TimeOfDay(hour: hour, minute: minute);
}
DateTime convertTimeOfDayToDateTime(TimeOfDay time) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, time.hour, time.minute);
}
String getDurationBetweenTimes() {
  if (startTime == null || endTime == null) return "";

  final start = convertTimeOfDayToDateTime(startTime!);
  final end = convertTimeOfDayToDateTime(endTime!);

  Duration duration = end.difference(start);

  if (duration.isNegative) {
  
    duration += Duration(days: 1); 
  }

  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);

  return "${hours}h ${minutes}m";
}
  Widget buildOption(String label, String group, Function(String) onSelect) {
    bool isSelected = (group == label.toLowerCase());
    return GestureDetector(
      onTap: () => onSelect(label.toLowerCase()),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.purple : Colors.grey,
            width: 2.w,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      
      appBar: AppBar(
                  backgroundColor: Colors.deepPurpleAccent,

          automaticallyImplyLeading: false,
        title: Text("${widget.nameOfButton} Task",style: TextStyle(color: Colors.white,fontSize: 25.sp),),
        actions: [
          IconButton(onPressed: (){
                 Navigator.of(context).pop();
          }, icon: Icon(Icons.close,color: Colors.white)
          )
        ],
      ),
      body: SingleChildScrollView(
        child: 
          Column(
            children: [
              
               Container(
                          decoration: BoxDecoration(color: Colors.deepPurpleAccent),
              width: MediaQuery.of(context).size.width,
              height: 100.h,
              child: 
              Column(
                children: [
                   Padding(
                    padding:  EdgeInsets.only(right: 250.w),
                    child: Text("Name",style: TextStyle(color: Colors.white),),
                  ),
                  textfield(context,name,"Enter Task Name", Colors.white),
                ],
              )),
              SizedBox(height:20.h,),
              Padding(
                padding:  EdgeInsets.only(right: 260.w),
                child: Text("Date",style: TextStyle(color: Colors.black,fontSize: 25.sp),),
              ),
               pick_date(context)
               ,
                         SizedBox(height: 20.h,),
           pick_time(context),
                          SizedBox(height:  20.h,),
                            Text(
      "Duration: ${getDurationBetweenTimes()}",
      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
    ),
                              SizedBox(height:  20.h,),

                           Padding(
                padding:  EdgeInsets.only(right: 200.w),
                child: Text("Description",style: TextStyle(color: Colors.black,fontSize: 25.sp),),
              ),
              textfield(context, desc, "enter details", Colors.black),
                              SizedBox(height: 20.h,),
          
           Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Remind me", style: TextStyle(fontSize: 18.sp)),
                              SizedBox(width: 150.w
,),
          
              Switch(
          value: isSwitched,
          onChanged: (value) {
            setState(() {
              isSwitched = value;
            });
          },
          activeColor: Colors.deepPurpleAccent,
              ),
            ],
          ),                      
                  // Urgency section
             Text("Select Urgency:", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text("Low Urgency"),
                  value: "Low",
                  groupValue: urgency,
                  onChanged: (val) {
                    setState(() {
                      urgency = val;
                    });
                  },
                ),
                RadioListTile<String>(
                  title: const Text("High Urgency"),
                  value: "High",
                  groupValue: urgency,
                  onChanged: (val) {
                    setState(() {
                      urgency = val;
                    });
                  },
                ),
              ],
            ),

             Text("Select Importance:", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text("Low Importance"),
                  value: "Low",
                  groupValue: importance,
                  onChanged: (val) {
                    setState(() {
                      importance = val;
                    });
                  },
                ),
                RadioListTile<String>(
                  title: const Text("High Importance"),
                  value: "High",
                  groupValue: importance,
                  onChanged: (val) {
                    setState(() {
                      importance = val;
                    });
                  },
                ),
              ],
            ),

          


              widget.nameOfButton=="Create"?
               ElevatedButton(
                      style: ElevatedButton.styleFrom(
                           backgroundColor: Colors.deepPurpleAccent,
                          shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(10.r),
                          ),
                        ),
                      onPressed: ()async{
                      addTask_database();
                        Navigator.of(context).pop();
              
                      }, child: Text("Create Task",style: TextStyle(color: Colors.white,fontSize: 20.sp),)):
                      SingleChildScrollView(
                        child: Padding(
                          padding:  EdgeInsets.only(left: 20.w),
                          child: Row(
                              //mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                           backgroundColor: Colors.deepPurpleAccent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadiusGeometry.circular(10.r),
                                          ),
                                        ),
                              onPressed: ()async{
                                                   await update_database();
                                Navigator.of(context).pop();
                                           
                              }, child: Text("Save Changes",style: TextStyle(color: Colors.white,fontSize: 20.sp),)),
                              SizedBox(width: 70.w,),
                               IconButton(
                              onPressed: (){
                                delete_database();
                               },
                              icon:Icon(Icons.delete),
                            ),
                            ],
                          ),
                        ),
                      ),
          
            ],
          ),
        
      ),
    );
  }

  Row pick_time(BuildContext context) {
    return Row(
  mainAxisAlignment: MainAxisAlignment.center,
 
 children: [
   SizedBox(
    width: 150.w,
     child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
  // backgroundColor: Colors.deepPurpleAccent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.circular(10.r),
  ),
),
                  onPressed: ()async{
                    TimeOfDay? picked=await
                    showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (picked != null) {
         setState(() {
      startTime = picked;
         });
       }
                 }, child: Column(
                   children: [
                    Row(
                      children: [
                      Icon(Icons.hourglass_bottom)
,
                        Text("Start Time"),
                      ],
                    ),
                    Text(
  startTime != null
      ? startTime!.format(context)
      : "Select Time",
),

                   ],
                 )),
   ),
   SizedBox(width:25.w,),
                SizedBox(
                        width: 150.w,

                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
  // backgroundColor: Colors.deepPurpleAccent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.circular(10.r),
  ),
),
                  onPressed: ()async{
                    TimeOfDay? picked=await
                    showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (picked != null) {
                      setState(() {
                        endTime = picked;
                      });
                    }
                                   }, child: Column(
                   children: [
                    Row(
                      children: [
                      Icon(Icons.hourglass_bottom)
,
                        Text("End Time"),
                      ],
                    ),
                     Text(
  endTime != null
      ? endTime!.format(context)
      : "Select Time",
),

                   ],
                 )),),
                
 ],
 );
  }

  SizedBox pick_date(BuildContext context) {
    return SizedBox(
          width: 350.w,
           child: ElevatedButton(
            style: ButtonStyle(),
            onPressed: ()async{
            DateTime? picked=await showDatePicker(context: context, firstDate: DateTime(2025), lastDate: DateTime(2030),initialDate: DateTime.now());
              if (picked != null) {
    setState(() {
      selectedDate = picked;
    });
  }
           }, child: Row(
             children: [
              Text(
  selectedDate != null
      ? DateFormat('dd MMMM yyyy').format(selectedDate!)
      : 'Select Date'
)
,
               SizedBox(width: 170.w,),
               Icon(Icons.calendar_today)
             ],
           )),
         );
  }

  SizedBox textfield(BuildContext context,TextEditingController controllerr,String hint,Color color ) {
    return SizedBox(
      width: 290.w,
      child: TextField(
        
        controller:controllerr ,
        style: TextStyle(color:color),
          decoration: InputDecoration(
          hintText: hint,  
          border: OutlineInputBorder(), 
          enabledBorder: UnderlineInputBorder( 
            borderSide: BorderSide(color: Colors.white),
          ),
         focusedBorder: UnderlineInputBorder( 
            borderSide: BorderSide(color: const Color.fromARGB(255, 225, 221, 235), width: 1.w),
          ),
        ),
      ),
    );
  }
}