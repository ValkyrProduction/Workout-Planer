import SwiftUI
import Foundation

class WorkoutStore: ObservableObject {
    @Published var workouts: [Workout] = [] {
        // auto save function
        didSet {
            save()
        }
    }
    
    private let key = "workout_key" // userdefaults knows under what name it needs to be saved
    // immediately loads the data asap the app will be started
    init() {
        load()
    }
    
    /* - takes the data from UserDefaults(if anything is there)
       - tries to make it to a workout with JSONDecoder
       - if it works then it will be in "Workouts" */
    func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Workout].self, from: data) {
            workouts = decoded
        }
    }
    // saves the created workout in UserDefaults via JSON
    func save() {
        if let encoded = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
}

struct Exercise: Identifiable, Codable {
    var id = UUID()
    var name: String
    var sets: String
    var reps: String
}

struct Workout: Identifiable, Codable {
    var id = UUID()
    var name: String
    var exercises: [Exercise]
    var date: Date
    
    init(name: String, exercises: [Exercise] = [], date: Date = Date()) {
        self.name = name
        self.exercises = exercises
        self.date = date
    }
}

struct ExerciseRowView: View {
    let exercise: Exercise
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text("\(exercise.sets) Sätze × \(exercise.reps) Wdh.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}

struct WorkoutDetailView: View {
    @ObservedObject var store: WorkoutStore
    let workout: Workout
    @State private var showingEditSheet = false
    
    var body: some View {
        List {
            Section {
                ForEach(workout.exercises) { exercise in
                    ExerciseRowView(exercise: exercise)
                }
            } header: {
                Text("Übungen")
            }
            
            Section {
                HStack {
                    Text("Erstellt am:")
                    Spacer()
                    Text(workout.date, style: .date)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle(workout.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Bearbeiten") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditWorkoutView(store: store, workout: workout)
        }
    }
}

struct EditWorkoutView: View {
    @ObservedObject var store: WorkoutStore
    var workout: Workout
    
    @State private var workoutName: String
    @State private var exercises: [Exercise]
    
    @Environment(\.dismiss) var dismiss
    
    init(store: WorkoutStore, workout: Workout) {
        self.store = store
        self.workout = workout
        _workoutName = State(initialValue: workout.name)
        _exercises = State(initialValue: workout.exercises)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Workout Name") {
                    TextField("Workout Name", text: $workoutName)
                }
                
                Section("Übungen") {
                    ForEach(exercises.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Übungsname", text: $exercises[index].name)
                            HStack {
                                TextField("Sätze", text: $exercises[index].sets)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                TextField("Wiederholungen", text: $exercises[index].reps)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteExercise)
                    
                    Button("Übung hinzufügen") {
                        exercises.append(Exercise(name: "", sets: "", reps: ""))
                    }
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Workout bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        saveWorkout()
                        dismiss()
                    }
                    .disabled(workoutName.isEmpty || exercises.isEmpty)
                }
            }
        }
    }
    
    private func deleteExercise(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
    }
    
    private func saveWorkout() {
        if let index = store.workouts.firstIndex(where: { $0.id == workout.id }) {
            store.workouts[index].name = workoutName
            store.workouts[index].exercises = exercises.filter { !$0.name.isEmpty && !$0.sets.isEmpty && !$0.reps.isEmpty }
        }
    }
}

struct AddWorkoutView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: WorkoutStore
    
    @State private var workoutName = ""
    @State private var exercises: [Exercise] = [Exercise(name: "", sets: "", reps: "")]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Workout Name") {
                    TextField("z.B. Push-Tag, Bein-Tag, etc.", text: $workoutName)
                }
                
                Section("Übungen") {
                    ForEach(exercises.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Übungsname", text: $exercises[index].name)
                            HStack {
                                TextField("Sätze", text: $exercises[index].sets)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                TextField("Wiederholungen", text: $exercises[index].reps)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteExercise)
                    
                    Button("Übung hinzufügen") {
                        exercises.append(Exercise(name: "", sets: "", reps: ""))
                    }
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Neues Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        let validExercises = exercises.filter { !$0.name.isEmpty && !$0.sets.isEmpty && !$0.reps.isEmpty }
                        let newWorkout = Workout(name: workoutName, exercises: validExercises)
                        store.workouts.append(newWorkout)
                        dismiss()
                    }
                    .disabled(workoutName.isEmpty || exercises.allSatisfy { $0.name.isEmpty || $0.sets.isEmpty || $0.reps.isEmpty })
                }
            }
        }
    }
    
    private func deleteExercise(at offsets: IndexSet) {
        if exercises.count > 1 {
            exercises.remove(atOffsets: offsets)
        }
    }
}

struct ContentView: View {
    @StateObject private var store = WorkoutStore()
    @State private var showingAddSheet = false

    var body: some View {
        NavigationView {
            List {
                ForEach(store.workouts) { workout in
                    NavigationLink(destination: WorkoutDetailView(store: store, workout: workout)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(workout.name)
                                .font(.headline)
                            Text("\(workout.exercises.count) Übungen")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(workout.date, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                .onDelete { indexSet in
                    store.workouts.remove(atOffsets: indexSet)
                }
            }
            .navigationTitle("Meine Workouts")
            .toolbar {
                Button(action: {
                    showingAddSheet = true
                }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddWorkoutView(store: store)
            }
        }
    }
}

#Preview {
    ContentView()
}
