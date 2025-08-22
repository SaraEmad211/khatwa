import 'package:flutter/material.dart';

class PeriodSelector extends StatelessWidget {
  final String period; // Weekly - Monthly - Yearly
  final int selectedYear;
  final int selectedMonth; // 1 → January ... 12 → December
  final Function(int) onYearSelected;
  final Function(int) ?onMonthSelected;

  const PeriodSelector({
    super.key,
    required this.period,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onYearSelected,
    required this.onMonthSelected,
  });

  static const List<String> monthNames = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];

  @override
  Widget build(BuildContext context) {
    if (period != "Monthly") {
      return Text(
        selectedYear.toString(),
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.white),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18,color: Colors.redAccent,),
          onPressed: () {
            int newMonth = selectedMonth - 1;
            int newYear = selectedYear;
            if (newMonth == 0) {
              newMonth = 12;
              newYear -= 1;
              onYearSelected(newYear);
            }
if (onMonthSelected != null) {
  onMonthSelected!(newMonth);
}
          },
        ),

       
        Column(
          children: [
            Text(
              monthNames[selectedMonth - 1],
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold,color: Colors.white),
            ),
            Text(
              selectedYear.toString(),
              style: const TextStyle(
                  fontSize: 14, color: Colors.white),
            ),
          ],
        ),

      
        IconButton(
          icon: const Icon(Icons.arrow_forward_ios, size: 18,color: Colors.redAccent,),
          onPressed: () {
            int newMonth = selectedMonth + 1;
            int newYear = selectedYear;
            if (newMonth == 13) {
              newMonth = 1;
              newYear += 1;
              onYearSelected(newYear);
            }
if (onMonthSelected != null) {
  onMonthSelected!(newMonth);
}
          },
        ),
      ],
    );
  }
}
