import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


Icon getDialogIcon(DialogType type) {
  switch (type) {
    case DialogType.success:
      return Icon(Icons.check_circle, color: Colors.white);
    case DialogType.error:
      return Icon(Icons.error, color: Colors.white);
    case DialogType.warning:
      return Icon(Icons.warning, color: Colors.white);
    default:
      return Icon(Icons.info, color: Colors.white);
  }
}


void showCustomDialog({
  required BuildContext context,
  required String title,
  required String desc,
  required DialogType type,
   VoidCallback? onOkPressed,
}) {
  AwesomeDialog(
    context: context,
    dialogType: DialogType.noHeader, 
    customHeader: CircleAvatar(
      backgroundColor: Colors.deepPurple,
      radius: 30.r,
      child: getDialogIcon(type),
    ),
    title: title,
    desc: desc,
    btnOkColor: Colors.deepPurple,
    btnOkOnPress:onOkPressed,
  ).show();
}
