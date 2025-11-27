//
//  AddItemView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI
import SwiftData
import UserNotifications
import PhotosUI // <-- WYMAGANY IMPORT DO ZDJĘĆ

struct AddItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var itemType: ItemType = .task
    @State private var title: String = ""
    @State private var isAllDay: Bool = false
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date().addingTimeInterval(3600)
    @State private var setNotification: Bool = true
    
    @State private var priority: Priority = .none
    @State private var category: Category = .school
    
    // --- STANY DLA ZDJĘCIA ---
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    // -------------------------

    var body: some View {
        NavigationView {
            Form {
                Section("Podstawowe") {
                    Picker("Typ", selection: $itemType) {
                        ForEach(ItemType.allCases, id: \.self) { type in
                            Text(type.description).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    TextField("Tytuł (np. Sprawdzian z matmy)", text: $title)
                }
                
                // --- ZMIANA UI: Kategoria POD Priorytetem ---
                Section("Szczegóły") {
                    // 1. Priorytet
                    Picker("Priorytet", selection: $priority) {
                        ForEach(Priority.allCases, id: \.self) { prio in
                            // Wyświetlamy kropkę koloru obok nazwy
                            HStack {
                                Circle().fill(prio.color).frame(width: 10, height: 10)
                                Text(prio.description)
                            }
                            .tag(prio)
                        }
                    }
                    
                    // 2. Kategoria (teraz w osobnej linii poniżej)
                    Picker("Kategoria", selection: $category) {
                        ForEach(Category.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                }
                // --------------------------------------------

                Section("Czas i Powiadomienia") {
                    Toggle("Cały dzień", isOn: $isAllDay)
                    DatePicker("Start", selection: $startDate, displayedComponents: isAllDay ? .date : [.date, .hourAndMinute])
                    
                    if !isAllDay {
                        DatePicker("Koniec", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
                        Toggle("Przypomnij mi (15 min przed)", isOn: $setNotification)
                    }
                }
                
                // --- SEKCJA ZDJĘCIA ---
                Section("Załącznik") {
                    // Wybierak zdjęć
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                        HStack {
                            Image(systemName: "photo")
                            Text(selectedImageData == nil ? "Dodaj zdjęcie" : "Zmień zdjęcie")
                        }
                    }
                    .onChange(of: selectedPhotoItem) { newItem in
                        Task {
                            // Konwersja wybranego elementu na dane (Data)
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                selectedImageData = data
                            }
                        }
                    }
                    
                    // Podgląd wybranego zdjęcia
                    if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)
                            .cornerRadius(10)
                            .listRowInsets(EdgeInsets()) // Rozciąga zdjęcie na całą szerokość
                    }
                }
                // ----------------------
            }
            .navigationTitle("Nowe Zadanie")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Anuluj") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        saveItem()
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        let newItem = PlannerItem(
            title: title,
            startDate: startDate,
            endDate: endDate,
            isAllDay: isAllDay,
            itemType: itemType,
            priority: priority,
            category: category,
            imageData: selectedImageData // <-- Zapisujemy zdjęcie
        )
        modelContext.insert(newItem)
        
        if setNotification && !isAllDay && startDate > Date() {
            scheduleNotification(for: newItem)
        }
    }
    
    private func scheduleNotification(for item: PlannerItem) {
        let content = UNMutableNotificationContent()
        content.title = "Przypomnienie: \(item.title)"
        content.body = "To zadanie zaczyna się za 15 minut!"
        content.sound = .default
        
        let triggerDate = item.startDate.addingTimeInterval(-900)
        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
