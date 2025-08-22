import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// ignore: must_be_immutable
class PriorityMatrixWidget extends StatefulWidget {
  final List<Map<String, dynamic>> tasks;
    DateTime? selectedDateFromCalendar;

   PriorityMatrixWidget({super.key, required this.tasks,required this.selectedDateFromCalendar});

  @override
  State<PriorityMatrixWidget> createState() => _PriorityMatrixWidgetState();
}

class _PriorityMatrixWidgetState extends State<PriorityMatrixWidget> {
 
  void saveDailyProgress(double progress) async {
  String dateKey =
    "${widget.selectedDateFromCalendar!.year.toString().padLeft(4, '0')}-"
    "${widget.selectedDateFromCalendar!.month.toString().padLeft(2, '0')}-"
    "${widget.selectedDateFromCalendar!.day.toString().padLeft(2, '0')}";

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
    return SizedBox(
      width: 320.w, 
      height: 300.h, 
      child: Stack(
        children: [
         
          Column(
            children: [
              SizedBox(height: 20.h,),
              Expanded(
                child: Row(
                  children: [
                    _buildCell(
                      context,
                      color: Colors.amber.shade200,
                      title: "Plan",
                      filteredTasks: widget.tasks.where((t) => t["importance"] == "High" && t["urgency"] == "Low").toList(),
                    ),
                    _buildCell(
                      context,
                      color: Colors.green.shade300,
                      title: "Do Now",
                      filteredTasks: widget.tasks.where((t) => t["importance"] == "High" && t["urgency"] == "High").toList(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    _buildCell(
                      context,
                      color: Colors.white,
                      title: "Delete",
                      filteredTasks: widget.tasks.where((t) => t["importance"] == "Low" && t["urgency"] == "Low").toList(),
                    ),
                    _buildCell(
                      context,
                      color: Colors.blue.shade200,
                      title: "Delegate",
                      filteredTasks: widget.tasks.where((t) => t["importance"] == "Low" && t["urgency"] == "High").toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),

         
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _AxisPainter(),
              ),
            ),
          ),

    
        ],
      ),
    );
  }

  Widget _buildCell(BuildContext context,
      {required Color color,
      required String title,
      required List<Map<String, dynamic>> filteredTasks}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style:  TextStyle(
                fontSize: 14.sp, 
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: filteredTasks.map((task) {
                  final isDone = task["isDone"] ?? false;
                  final taskId = task["id"];
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          task["name"] ?? "No title",
                          style: TextStyle(
                            fontSize: 12.sp,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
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
      task["isDone"] = newValue;
         if (widget.tasks.isNotEmpty) {
    int doneCount = widget.tasks.where((task) => task["isDone"] == true).length;
    double progress = (doneCount / widget.tasks.length) * 100;

    saveDailyProgress(progress); 
  }
    });
   
        },

                  activeColor: Colors.blue,
                ),
                  
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AxisPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade700
      ..strokeWidth = 2.w;

  
    final startX = Offset(0, size.height);
    final endX = Offset(size.width, size.height);
    canvas.drawLine(startX, endX, paint);

  
    canvas.drawLine(endX, endX + const Offset(-10, -5), paint);
    canvas.drawLine(endX, endX + const Offset(-10, 5), paint);

    
    final startY = Offset(0, size.height);
    final endY = Offset(0, 0);
    canvas.drawLine(startY, endY, paint);

   
    canvas.drawLine(endY, endY + const Offset(-5, 10), paint);
    canvas.drawLine(endY, endY + const Offset(5, 10), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
