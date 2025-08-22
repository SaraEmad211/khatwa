import 'package:flutter/material.dart';
import 'package:session3/screens/Home.dart';
import 'package:session3/screens/habit_tracker/Habit_tracker.dart';
import 'package:session3/screens/notes/Folders_notes.dart';
import 'package:session3/screens/to_do_list/to_do_list.dart';


class MainNavigationScreen extends StatefulWidget {
    final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Screens
  final List<Widget> _screens = [
    Home(),
    Folders_notes(),
    habit_tracker(),
    ToDoList(),
  ];



  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
    @override
void initState() {
  super.initState();
  _selectedIndex = widget.initialIndex; 
}
  @override
  Widget build(BuildContext context) {


    return Scaffold(
  
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
         type: BottomNavigationBarType.fixed,
        backgroundColor: Color.fromARGB(255, 231, 223, 238),
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: const Color.fromARGB(255, 0, 0, 0),
         selectedIconTheme: IconThemeData(size: 45), 
  unselectedIconTheme: IconThemeData(size: 20),
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes),
            label: 'Habits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist),
            label: 'To-Do',
          ),
        ],
      ),
    );
  }
}
