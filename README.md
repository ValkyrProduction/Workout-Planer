# 🏋️‍♂️ Workout Planner (SwiftUI)

A simple **workout tracking app** built with **SwiftUI** and **UserDefaults** for data persistence.  
It allows you to create, edit, and manage custom workouts with exercises, sets, reps, and dates — all stored locally on the device.

---

## ✨ Features
- 📋 Create custom workouts (e.g., Push Day, Leg Day, etc.)
- 🏃 Add exercises with sets and reps
- ✏️ Edit existing workouts and exercises
- 🗑 Delete exercises or whole workouts
- 💾 Automatic saving using `UserDefaults` with `Codable`
- 📅 Each workout includes a creation date
- 📱 Clean and simple UI built with SwiftUI

---

## 🛠 Tech Stack
- **SwiftUI** – declarative UI framework
- **Foundation** – data handling
- **UserDefaults** – lightweight local persistence
- **Codable** – encoding & decoding workouts/exercises

---

## 📂 Project Structure
- `WorkoutStore` → ObservableObject handling workout persistence  
- `Workout` & `Exercise` → Codable models for data  
- `ContentView` → Main list of workouts  
- `WorkoutDetailView` → Displays workout details  
- `AddWorkoutView` & `EditWorkoutView` → Forms to add or edit workouts  
- `ExerciseRowView` → Reusable row for displaying exercises  

---

## 🚀 Getting Started
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/workout-planner.git
