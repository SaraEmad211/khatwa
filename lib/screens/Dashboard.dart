import 'package:flutter/material.dart';
import 'package:session3/getprogress.dart';
import 'package:session3/package/LoadingScreen.dart';
import 'package:session3/package/MonthCarousel.dart';
import 'package:session3/package/chart.dart';
import 'package:session3/package/drawer.dart';
import 'package:session3/screens/habit_tracker/DailyHabitData.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String selectedTab = "Current Week"; 
 int selectedYear = DateTime.now().year; 
  int selectedMonth = DateTime.now().month; 
DailyProgressData? data;
Map<String, DailyHabitData>? habitdata;
Map<String, double> ?toDoData; 



  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    data = await getDailyProgressData();
    if (selectedTab == "Current Week") {
  habitdata = filterhabitsByWeek(data!.dailyHabits);
  toDoData =filtertaskByWeek(data!.toDoProgress);
 
} else if (selectedTab == "Monthly") {
  habitdata = filterhabitsByMonth(data!.dailyHabits, selectedYear, selectedMonth);
  toDoData =filtertaskByMonth(data!.toDoProgress, selectedYear, selectedMonth);
 
} else { // Yearly
  habitdata = filterhabitsByYear(data!.dailyHabits, selectedYear, selectedMonth);
  toDoData =filtertaskByYear(data!.toDoProgress, selectedYear, selectedMonth);


}
    setState(() {}); 
  }

  @override
  Widget build(BuildContext context) {
      if (data == null) {
  return const LoadingScreen(message: 'Loading...');
 }
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 120, 46, 188),
      endDrawer: dr_awer(context),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 120, 46, 188),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context)
                .pushReplacementNamed("MainNavigationScreen");
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_open, color: Colors.white),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
             Text(
              "Dashboard",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 40.sp),
            ),
             SizedBox(height: 16.h),
        
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildTab("Current Week"),
                 SizedBox(width: 8.w),
                buildTab("Monthly"),
                 SizedBox(width: 8.w),
                buildTab("Yearly"),
              ],
            ),
        
             SizedBox(height: 20.h),
          if (selectedTab != "Current Week")
      PeriodSelector(
        period: selectedTab,
        selectedYear: selectedYear,
        selectedMonth: selectedMonth,
        onYearSelected: (year) {
          setState(() {
            selectedYear = year;
              if (selectedTab == "Monthly") {
        habitdata = filterhabitsByMonth(data!.dailyHabits, selectedYear, selectedMonth);
        toDoData = filtertaskByMonth(data!.toDoProgress, selectedYear, selectedMonth);
    
      } else if (selectedTab == "Yearly") {
        habitdata = filterhabitsByYear(data!.dailyHabits, selectedYear, selectedMonth);
        toDoData = filtertaskByYear(data!.toDoProgress, selectedYear, selectedMonth);
      }
          });
        },
        onMonthSelected: selectedTab == "Monthly"
            ? (month) {
                setState(() {
                  selectedMonth = month;
                  habitdata = filterhabitsByMonth(data!.dailyHabits, selectedYear, selectedMonth);
            toDoData = filtertaskByMonth(data!.toDoProgress, selectedYear, selectedMonth);
     
                });
              }
            : null, 
      ),
        
                       SizedBox(height: 20.h),
        SizedBox(
          height: 250.h, 
          width: 300.w,
          child: PerformanceChart(period: selectedTab, habitsProgress: habitdata ?? {},toDoProgress: toDoData ?? {},),
        ),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          color: Colors.purple[300],
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Longest Streak",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
           SizedBox(height: 12.h),
          Text(
            "${data!.longestStreak} Days",
            style: TextStyle(
              color: Colors.yellowAccent,
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
           SizedBox(height: 6.h),
       Row(
  mainAxisSize: MainAxisSize.min,
  children: [
     Text("From",style: TextStyle(color: Colors.yellowAccent),),
         SizedBox(width: 5.w),
    Text(data!.longestStreakStart,style: TextStyle(color: Colors.white),),
    SizedBox(width: 5.w),
    Icon(Icons.arrow_forward, size: 16,color: Colors.black,),
    SizedBox(width: 5.w),
    Text(data!.longestStreakEnd,style: TextStyle(color: Colors.white),),
  ],
)
,
           SizedBox(height: 12.h),
          Text(
            "🎉 Keep going! Every day counts in your journey! 🚀",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
            ),
          ),
        )
        
          ],
        ),
      ),
    );
  }

  Widget buildTab(String title) {
    bool isSelected = selectedTab == title;
    return GestureDetector(
     onTap: () {
  setState(() {
    selectedTab = title;
    if (selectedTab == "Current Week") {
     

      habitdata = filterhabitsByWeek(data!.dailyHabits);
        toDoData =filtertaskByWeek(data!.toDoProgress);
   

    } else if (selectedTab == "Monthly") {
      habitdata = filterhabitsByMonth(data!.dailyHabits, selectedYear, selectedMonth);
        toDoData =filtertaskByMonth(data!.toDoProgress, selectedYear, selectedMonth);
     


    } else { // Yearly
      habitdata = filterhabitsByYear(data!.dailyHabits, selectedYear, selectedMonth);
        toDoData =filtertaskByYear(data!.toDoProgress, selectedYear, selectedMonth);

    }
  });
},

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white, width: 1.w), 
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
