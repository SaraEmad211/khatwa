# 📱 Khatwa App

Khatwa is a **Flutter application** powered by **Firebase** that helps users stay organized, track their habits, manage tasks, and take notes in a personalized way.

---

## 🚀 Features  

### 🔑 Authentication  
- Sign up & log in with **email, username & password** (email verification required).  
- Sign in with **Google account**.  
- **Password reset** functionality.  

---

### 🏠 Home  
- Provides a quick overview of what the app can do.  

---

### 📝 Notes  
- **Custom Folders**: Create folders with different shapes.  
- **Custom Notes**:  
  - Choose text formatting & note colors.  
  - Add images to notes.  
- **CRUD Operations**: Add, edit, delete folders or notes (support bulk deletion).  
- **Search**: Find folders by name or notes by title.  

---

### 📊 Habit Tracker  
- **Dynamic Checklist** for daily habits.  
- **Progress Bar** with emoji feedback based on completion %.  
- **Streaks Tracking**: Longest continuous habit streak without interruption.  
- **CRUD Operations**: Add, edit, delete habits (with name & assigned days).  
- **Search**: Quickly find habits.  
- **Calendar View**: Track daily achievements visually.  

---

### ✅ To-Do List  
- Add tasks with:  
  - Name & description  
  - Start time & end time  
  - Reminder (5 minutes before start)  
  - Priority (Urgency & Importance → Priority Matrix system)  
- Display tasks in **2 modes**:  
  - **List View**: Sorted by Priority Matrix with detailed info (editable).  
  - **Matrix View**: Visual Priority Matrix representation.  
- **Calendar Integration**:  
  - Track tasks for any day of the year.  
  - Day marked green if all habits are completed.  

---

### ⏳ Loading State  
- Displays a **Loading Screen** with a message until all data is ready.  

---

### 👤 Profile  
- Displays user **name, email, and phone** (if available).  
- Edit **username & phone number**.  

---

### 📈 Dashboard  
- Displays:  
  - Longest streak (with start & end dates).  
  - **3 tabs**: Weekly, Monthly, Yearly progress.  
  - Charts for tasks & habit progress in each tab.  

---

## 🛠️ Tech Stack  
- **Flutter** (UI)  
- **Firebase** (Authentication, Firestore, Storage)  
- **flutter_screenutil** (responsive UI)  
- **Awesome Dialog** (beautiful dialogs)  
