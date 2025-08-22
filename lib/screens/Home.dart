
import 'package:flutter/material.dart';
import 'package:session3/package/drawer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  
  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
              endDrawer: dr_awer(context),

      appBar: AppBar(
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
      body:  SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              children: [
    
                  Container(
                    
                    decoration: BoxDecoration(
                    color: Color(0xff5F419D),
                    borderRadius: BorderRadius.circular(20.r)
                    ),
                    width: 300.w,
                    height: 250.h,
                    
                    child: Column(
                  
                      children: [
                        SizedBox(height: 10.h,),
                        Row(
                          children: [
                            Padding(
                              padding:  EdgeInsets.only(left: 20.w),
                              
                              child: Text("Habit Tracker",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 30.sp),),
                            ),
                            SizedBox(width: 10.w,),
                            Icon(Icons.timelapse,color: Colors.white,)
                  
                          ],
                        ),
                  Padding(
                    padding:  EdgeInsets.only(left: 10.0.w,top: 20.h),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month_outlined,color: Colors.white,size: 150,),
                        SizedBox(width: 20.w),
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 0.0),
                              child: Image.asset("assets/fire.png", height: 60.h, width: 60.w),
                            ),
                            SizedBox(height: 20.h,),
                  Text("Reading\nCode\nExercise",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 20.sp),),
                  
                          ],
                        ),
                  
                      ],
                    ),
                  ),
                  
                  
                  
                      ],
                    ),
                  )
            
                ,
        SizedBox(height: 20.h,)
                ,
                  Container(
                    
                    decoration: BoxDecoration(
                    color: Color(0xffDBC1F4),
                    borderRadius: BorderRadius.circular(20.r)
                    ),
                    width: 300.w,
                    height: 250.h,
                    
                    child: Column(
                  
                      children: [
                        
                        Padding(
                          padding:  EdgeInsets.only(right: 140.0.w),
                          child: Text("Notes",style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff5F419D)
                  ,fontSize: 30.sp),),
                        ),
                  SizedBox(height: 15.h,),
                   Row(
                     children: [
                          Padding(
                            padding:  EdgeInsets.only(left: 10.0.w),
                            child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.deepPurple),
                          SizedBox(width: 8.w),
                          Text("Write notes quickly",
                              style: TextStyle(
                                color: Color(0xff5F419D),
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              )),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.deepPurple),
                          SizedBox(width: 8.w),
                          Text("Organize by folders",
                              style: TextStyle(
                                color: Color(0xff5F419D),
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              )),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.deepPurple),
                          SizedBox(width: 8.w),
                          Text("Customize folder icons",
                              style: TextStyle(
                                color: Color(0xff5F419D),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.deepPurple),
                          SizedBox(width: 8.w),
                          Text("Easy and clean design",
                              style: TextStyle(
                                color: Color(0xff5F419D),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.deepPurple),
                          SizedBox(width: 8.w),
                          Text("Everything in one place",
                              style: TextStyle(
                                color: Color(0xff5F419D),
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              )),
                        ],
                      ),
                    ],
                  )
                  
                  
                          ),
                           Padding(
                             padding:  EdgeInsets.only(bottom: 100.h),
                             child: Image.asset("assets/writing.png", height: 60.h, width: 60.w),
                           )
                  
                     ],
                   )
                  
                      ],
                    ),
                  ),
        
                  SizedBox(height: 20.h,),
       
            
                  Container(
  decoration: BoxDecoration(
    color: Colors.deepPurple,
    borderRadius: BorderRadius.circular(20.r),
  ),
  width: 300.w,
  height: 250.h,
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children:  [
          Text(
            "To-Do List",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 28.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Icon(Icons.alarm, color: Colors.white, size: 24.sp),
        ],
      ),
       SizedBox(height: 16.h),
       Text(
        "• Plan your day with ease",
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      SizedBox(height: 6.h),
       Text(
        "• Add tasks with a calendar.",
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      SizedBox(height: 6.h),
       Text(
        "• Set a start and end time.",
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      SizedBox(height: 6.h),
       Text(
        "• Get reminders for important tasks.",
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
      SizedBox(height: 6.h),
       Text(
        "• Stay organized and on track.",
        style: TextStyle(color: Colors.white, fontSize: 16.sp),
      ),
    ],
  ),
)

            
              ],
            ),
          ),
        ),
      ),

    );
  }
}