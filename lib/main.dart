// ignore_for_file: avoid_print

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:session3/package/bottomBar.dart';
import 'package:session3/screens/Dashboard.dart';
import 'package:session3/screens/Profile.dart';

import 'package:session3/screens/habit_tracker/Habit_tracker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:session3/screens/notes/Folders_notes.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:session3/screens/to_do_list/to_do_list.dart'; 
import 'package:session3/screens/Home.dart'; 
import 'package:alarm/alarm.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:session3/views/Login_view.dart';
import 'package:session3/views/signup_view.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Alarm.init();
  
  runApp(ScreenUtilInit(

     designSize: Size(360, 756), 
      minTextAdapt: true,
      builder: (context, child) {

        return MyApp();
      },
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
  //   final size = MediaQuery.of(context).size;

  // print("Width: ${size.width}");
  // print("Height: ${size.height}");

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        quill.FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      theme: ThemeData(
        fontFamily:  'MyCustomFont',
        appBarTheme: const AppBarTheme(
          color: Color.fromARGB(255, 120, 46, 188),

        ),
        scaffoldBackgroundColor: const Color(0xffE9E6FB),
      ),
      home: const SplashScreen(),
      routes: {
        "SignUp": (context) => SignUpView(),
        "Login": (context) => LoginView(),
        "Home": (context) => Home(),
        "notesFolders": (context) => Folders_notes(),
        "habit_tracker": (context) => habit_tracker(),
        "to do": (context) => ToDoList(),
        "MainNavigationScreen": (context) => MainNavigationScreen(),
        "Profile": (context) => Profile(),
        "Dashboard": (context) => Dashboard(),
        "habit_tracker_tab": (context) =>
            const MainNavigationScreen(initialIndex: 2),
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    bool loggedIn = FirebaseAuth.instance.currentUser != null &&
        FirebaseAuth.instance.currentUser!.emailVerified;

    await Future.delayed(const Duration(seconds: 2)); 
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            loggedIn ? MainNavigationScreen() : LoginView(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffE9E6FB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:  [
            // Icon(Icons.hourglass_empty, size: 60, color: Colors.purple),
            Image.asset("assets/load.png"),
            SizedBox(height: 20.h),
            CircularProgressIndicator(color: Colors.purple),
          ],
        ),
      ),
    );
  }
}