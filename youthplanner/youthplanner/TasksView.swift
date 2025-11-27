//
//  TasksView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI
import SwiftData

struct TasksView: View {
    @Query var items: [PlannerItem]
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""

    // Sortowanie i Filtrowanie
    private var filteredItems: [PlannerItem] {
        let sorted = items.sorted {
            if $0.isCompleted != $1.isCompleted { return !$0.isCompleted }
            if $0.priority.rawValue != $1.priority.rawValue { return $0.priority.rawValue > $1.priority.rawValue }
            return $0.startDate < $1.startDate
        }
        
        if searchText.isEmpty { return sorted }
        else { return sorted.filter { $0.title.localizedCaseInsensitiveContains(searchText) } }
    }
    
    private var todayItems: [PlannerItem] { filteredItems.filter { Calendar.current.isDateInToday($0.startDate) && !$0.isCompleted } }
    private var completedItems: [PlannerItem] { filteredItems.filter { $0.isCompleted } }
    private var upcomingItems: [PlannerItem] { filteredItems.filter { !Calendar.current.isDateInToday($0.startDate) && $0.startDate > Date() && !$0.isCompleted } }

    var body: some View {
        NavigationView {
            List {
                if !todayItems.isEmpty {
                    Section("Dziś (Do zrobienia)") {
                        ForEach(todayItems) { item in TaskRow(item: item) }
                    }
                }
                
                if !upcomingItems.isEmpty {
                    Section("Nadchodzące") {
                        ForEach(upcomingItems) { item in TaskRow(item: item) }
                    }
                }
                
                if !completedItems.isEmpty {
                    Section("Ukończone") {
                        ForEach(completedItems) { item in TaskRow(item: item).opacity(0.6) }
                        .onDelete { idx in deleteItems(at: idx, from: completedItems) }
                    }
                }
            }
            .navigationTitle("Zadania")
            .searchable(text: $searchText, prompt: "Szukaj zadań...")
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
        }
    }
    
    private func deleteItems(at offsets: IndexSet, from collection: [PlannerItem]) {
        for index in offsets { modelContext.delete(collection[index]) }
    }
}

// --- WIDOK WIERSZA (Zaktualizowany o zdjęcie) ---
struct TaskRow: View {
    @Bindable var item: PlannerItem
    
    // Stan do powiększania zdjęcia po kliknięciu
    @State private var isImagePreviewPresented = false
    
    var body: some View {
        HStack(alignment: .top) {
            // Checkbox
            Button(action: {
                withAnimation {
                    item.isCompleted.toggle()
                    item.completedDate = item.isCompleted ? Date() : nil
                }
            }) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(item.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                    .strikethrough(item.isCompleted)
                    .foregroundColor(item.isCompleted ? .secondary : .primary)
                
                HStack {
                    Label(item.category.rawValue, systemImage: item.category.icon)
                        .font(.caption2)
                        .padding(4)
                        .background(item.category.color.opacity(0.2))
                        .cornerRadius(4)
                        .foregroundColor(item.category.color)
                    
                    if item.priority != .none {
                        Circle().fill(item.priority.color).frame(width: 6, height: 6)
                    }
                    
                    Text(item.startDate, format: .dateTime.day().month().hour().minute())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // --- WYŚWIETLANIE MINIATURY ZDJĘCIA ---
                if let data = item.imageData, let uiImage = UIImage(data: data) {
                    Button(action: { isImagePreviewPresented = true }) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .cornerRadius(8)
                            .clipped()
                    }
                    .buttonStyle(.plain) // Ważne w liście
                    .padding(.top, 4)
                    // Modal z pełnym zdjęciem
                    .sheet(isPresented: $isImagePreviewPresented) {
                        VStack {
                            HStack {
                                Spacer()
                                Button("Zamknij") { isImagePreviewPresented = false }
                                .padding()
                            }
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                            Spacer()
                        }
                    }
                }
                // --------------------------------------
            }
        }
        .padding(.vertical, 4)
    }
}
