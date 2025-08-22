
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HorizontalDatePicker extends StatefulWidget {
  final ValueChanged<DateTime> onDateSelected;

  const HorizontalDatePicker({super.key, required this.onDateSelected});

  @override
  _HorizontalDatePickerState createState() => _HorizontalDatePickerState();
}

class _HorizontalDatePickerState extends State<HorizontalDatePicker> {
  DateTime selectedDate = DateTime.now();
  int displayedMonth = DateTime.now().month;
  int displayedYear = DateTime.now().year;

  late ScrollController _scrollController;
  late int initialIndex;

  final List<String> weekdaysShort = [
    '',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  List<DateTime> getDatesInRange() {
    final end = DateTime(displayedYear, displayedMonth + 1, 0);
    final totalDays = end.day;
    return List.generate(totalDays,
        (index) => DateTime(displayedYear, displayedMonth, index + 1));
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    selectedDate = now;
    displayedMonth = now.month;
    displayedYear = now.year;
    initialIndex = now.day - 1;
    _scrollController = ScrollController();

   
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        (initialIndex * 61.1) - MediaQuery.of(context).size.width / 2 + 48.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dates = getDatesInRange();

    return SizedBox(
      height: 140.h,
      child: Column(
        children: [
       
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () {
                  setState(() {
                    if (displayedMonth == 1) {
                      displayedMonth = 12;
                      displayedYear -= 1;
                    } else {
                      displayedMonth -= 1;
                    }
                  });
                },
              ),
              Text(
                '${monthNames[displayedMonth - 1]} $displayedYear',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                onPressed: () {
                  setState(() {
                    if (displayedMonth == 12) {
                      displayedMonth = 1;
                      displayedYear += 1;
                    } else {
                      displayedMonth += 1;
                    }
                  });
                },
              ),
            ],
          ),

          Expanded(
            child: ListView.builder(
              
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                final isSelected = date.day == selectedDate.day &&
                    date.month == selectedDate.month &&
                    date.year == selectedDate.year;

                final dayName = weekdaysShort[date.weekday];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedDate = date;
                    });
                    widget.onDateSelected(date);
                  },
                  child: Container(
                    margin:
                         EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.orange
                          : Color.fromARGB(255, 120, 46, 188),
                      borderRadius: BorderRadius.circular(12.h),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          //  SizedBox(height: 5.h),
                          Text(
                            date.day.toString(),
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
