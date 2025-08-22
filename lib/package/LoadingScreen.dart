import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoadingScreen extends StatelessWidget {
  final Color backgroundColor;
  final Color indicatorColor;
  final String? message; 

  const LoadingScreen({
    Key? key,
    this.backgroundColor = const Color.fromARGB(255, 120, 46, 188),
    this.indicatorColor = Colors.white,
    this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: indicatorColor),
            if (message != null) ...[
               SizedBox(height: 16.h),
              Text(
                message!,
                style: TextStyle(color: indicatorColor, fontSize: 16.sp),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
