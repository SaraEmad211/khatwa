import 'package:flutter/material.dart';

class Task {
  String name;
    String desciption;

  TimeOfDay? startTime;
  TimeOfDay? endTime;
  TimeOfDay? reminderTime;
  DateTime ?date;
    bool isDone;
        bool isSwitched ;
  String? urgency ; 
  String? importance;

  Task({
    required this.name,
        required this.desciption,

    required this.startTime,
    required this.endTime,
    required this.reminderTime,
    required this.date,
        required this.isDone,
required this.isSwitched,
required this.urgency
,required this.importance

  });
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': desciption,
      'startTime': startTime != null ? '${startTime!.hour}:${startTime!.minute}' : null,
      'endTime': endTime != null ? '${endTime!.hour}:${endTime!.minute}' : null,
      'reminderTime': reminderTime != null ? '${reminderTime!.hour}:${reminderTime!.minute}' : null,
      'date': date?.toIso8601String(),
       'isDone':isDone,
       'isSwitched':isSwitched,
       'urgency':urgency,
       'importance':importance

    };
  }
  
}
