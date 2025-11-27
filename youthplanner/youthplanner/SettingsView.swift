//
//  SettingsView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 12/11/2025.
//
import SwiftUI
import SwiftData
import UserNotifications

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    
    // Klucz musi być DOKŁADNIE taki sam jak w PlannerApp.swift
    // Zapisuje i odczytuje wybór motywu z pamięci urządzenia
    @AppStorage("colorScheme") private var selectedScheme = 0
    
    @State private var showingClearAlert = false

    var body: some View {
        NavigationView {
            Form {
                // Sekcja odpowiedzialna za zmianę motywu
                Section(header: Text("Wygląd")) {
                    Picker("Motyw", selection: $selectedScheme) {
                        Text("Systemowy").tag(0)
                        Text("Jasny").tag(1)
                        Text("Ciemny").tag(2)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Powiadomienia")) {
                    Button("Poproś o pozwolenie na powiadomienia") {
                        requestNotificationPermission()
                    }
                    
                    Button("Otwórz Ustawienia powiadomień") {
                        if let url = URL(string: UIApplication.openSettingsURLString),
                           UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url)
                        }
                    }
                }

                Section(header: Text("Zarządzanie Danymi")) {
                    Button("Wyczyść wszystkie dane", role: .destructive) {
                        showingClearAlert = true
                    }
                }
            }
            .navigationTitle("Ustawienia")
            // Zastosowanie niestandardowego tła
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .alert("Czy na pewno?", isPresented: $showingClearAlert) {
                Button("Anuluj", role: .cancel) { }
                Button("Usuń Wszystko", role: .destructive) {
                    clearDatabase()
                }
            } message: {
                Text("Wszystkie zadania i wydarzenia zostaną trwale usunięte. Tej operacji nie można cofnąć.")
            }
        }
    }
    
    /// Logika: Czyszczenie bazy danych SwiftData
    func clearDatabase() {
        do {
            try modelContext.delete(model: PlannerItem.self)
        } catch {
            print("Błąd podczas czyszczenia bazy danych: \(error.localizedDescription)")
        }
    }
    
    /// Logika: Prośba o pozwolenie na powiadomienia
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Pozwolenie na powiadomienia uzyskane.")
            } else if let error {
                print("Błąd przy uzyskiwaniu pozwolenia: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: PlannerItem.self, inMemory: true)
}
