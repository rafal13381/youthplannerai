//
//  SmartFlowViews..swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI
import SwiftData

// --- 1. Widok dla Inteligentnej Nauki ---
struct SmartLearningView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var examName: String = ""
    @State private var materialRange: String = ""
    @State private var examDate: Date = Date()
    @State private var difficulty: Double = 2.0
    @State private var showingAlert = false

    var body: some View {
        Form {
            Section("Dane Sprawdzianu") {
                TextField("Nazwa sprawdzianu (np. Matma)", text: $examName)
                TextField("Zakres materiału (np. Rozdziały 1-3)", text: $materialRange)
                DatePicker("Data sprawdzianu", selection: $examDate, in: Date()..., displayedComponents: .date)
            }
            
            Section("Ocena trudności") {
                Text("Jak dużo trzeba się nauczyć?")
                Slider(value: $difficulty, in: 1...3, step: 1)
                Text(difficulty == 1 ? "Mało" : (difficulty == 2 ? "Średnio" : "Dużo"))
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            Button(action: createStudyPlan) {
                Text("Wygeneruj Plan Nauki")
            }
            .disabled(examName.isEmpty || materialRange.isEmpty)
        }
        .navigationTitle("Inteligentna Nauka")
        .navigationBarTitleDisplayMode(.inline)
        // Zastosowanie niestandardowego tła
        .scrollContentBackground(.hidden)
        .background(Color("AppBackground"))
        .alert("Błąd Daty", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Data sprawdzianu musi być w przyszłości.")
        }
    }
    
    func createStudyPlan() {
        let daysUntilExam = Calendar.current.dateComponents([.day], from: Date(), to: examDate).day ?? 0
        
        guard daysUntilExam > 0 else {
            showingAlert = true
            return
        }

        let numberOfSessions: Int
        switch difficulty {
        case 1.0: numberOfSessions = max(1, daysUntilExam / 3)
        case 2.0: numberOfSessions = max(1, daysUntilExam / 2)
        case 3.0: numberOfSessions = max(1, daysUntilExam)
        default:  numberOfSessions = 1
        }
        
        let intervalInDays = Double(daysUntilExam) / Double(numberOfSessions)

        for i in 0..<numberOfSessions {
            let daysToAdd = Int(Double(i) * intervalInDays)
            let taskDate = Calendar.current.date(byAdding: .day, value: daysToAdd, to: Date()) ?? Date()
            let title = "Nauka: \(examName) (\(i+1)/\(numberOfSessions))"
            let description = "Materiał: \(materialRange)"
            
            // Przypisanie priorytetu na podstawie trudności
            let priority: Priority = (difficulty == 3.0) ? .high : ((difficulty == 2.0) ? .medium : .low)
            
            let newStudyTask = PlannerItem(title: "\(title) - \(description)", startDate: taskDate, endDate: taskDate, isAllDay: true, itemType: .task, priority: priority)
            modelContext.insert(newStudyTask)
        }
        
        let examEvent = PlannerItem(title: "SPRAWDZIAN: \(examName)", startDate: examDate, endDate: examDate, isAllDay: true, itemType: .event, priority: .high)
        modelContext.insert(examEvent)
        
        dismiss()
    }
}


// --- 2. Widok dla Inteligentnych Obowiązków ---
struct SmartChoresView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var choreName: String = ""
    @State private var measurement: String = ""
    @State private var priority: Priority = .none

    var body: some View {
        Form {
            Section("Obowiązek") {
                TextField("Nazwa obowiązku (np. Sprzątanie pokoju)", text: $choreName)
                TextField("Jak zmierzyć? (np. Utrzymać porządek przez 3 dni)", text: $measurement)
                Picker("Priorytet", selection: $priority) {
                    ForEach(Priority.allCases, id: \.self) { prio in
                        Text(prio.description).tag(prio)
                    }
                }
            }
            
            Button(action: createChoreTask) {
                Text("Dodaj Mierzalny Obowiązek")
            }
            .disabled(choreName.isEmpty || measurement.isEmpty)
        }
        .navigationTitle("Inteligentne Obowiązki")
        .navigationBarTitleDisplayMode(.inline)
        // Zastosowanie niestandardowego tła
        .scrollContentBackground(.hidden)
        .background(Color("AppBackground"))
    }
    
    func createChoreTask() {
        let title = "\(choreName) (Cel: \(measurement))"
        let newTask = PlannerItem(title: title, startDate: Date(), endDate: Date().addingTimeInterval(3600), itemType: .task, priority: priority)
        modelContext.insert(newTask)
        dismiss()
    }
}


// --- 3. Widok dla Inteligentnych Projektów ---
struct SmartProjectsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var projectName: String = ""
    @State private var tasks: String = ""
    @State private var priority: Priority = .medium // Domyślny priorytet dla projektów

    var body: some View {
        Form {
            Section("Projekt") {
                TextField("Nazwa projektu", text: $projectName)
                Picker("Priorytet projektu", selection: $priority) {
                    ForEach(Priority.allCases, id: \.self) { prio in
                        Text(prio.description).tag(prio)
                    }
                }
                
                Section(header: Text("Wypisz zadania (każde w nowej linii)")) {
                    TextEditor(text: $tasks)
                        .frame(minHeight: 150, alignment: .leading)
                        .foregroundColor(.primary)
                }
            }
            
            Button(action: createProjectPlan) {
                Text("Rozpisz Projekt")
            }
            .disabled(projectName.isEmpty || tasks.isEmpty)
        }
        .navigationTitle("Inteligentne Projekty")
        .navigationBarTitleDisplayMode(.inline)
        // Zastosowanie niestandardowego tła
        .scrollContentBackground(.hidden)
        .background(Color("AppBackground"))
    }
    
    func createProjectPlan() {
        let taskList = tasks.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        guard !taskList.isEmpty else {
            dismiss()
            return
        }

        let projectStartDate = Date()

        // Stwórz zadania projektu z wybranym priorytetem
        for (index, taskName) in taskList.enumerated() {
            let taskDate = Calendar.current.date(byAdding: .day, value: index, to: projectStartDate) ?? projectStartDate
            let newItem = PlannerItem(title: "\(projectName): \(taskName)", startDate: taskDate, endDate: taskDate, isAllDay: true, itemType: .task, priority: priority)
            modelContext.insert(newItem)
        }
        
        // Stwórz zadanie "Sprawdzenie postępów"
        let reviewDate = Calendar.current.date(byAdding: .day, value: taskList.count, to: projectStartDate) ?? projectStartDate
        let reviewTask = PlannerItem(title: "Sprawdzenie postępów: \(projectName)", startDate: reviewDate, endDate: reviewDate, isAllDay: true, itemType: .task, priority: priority)
        modelContext.insert(reviewTask)

        dismiss()
    }
}
