//
//  StatsView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 25/11/2025.
//

import SwiftUI
import SwiftData
import Charts // Framework do wykresów (iOS 16+)

struct StatsView: View {
    @Query var items: [PlannerItem]
    
    // --- 1. Logika Streaks (Dni z rzędu) ---
    var currentStreak: Int {
        // Uproszczona logika: Ile dni z rzędu w przeszłości ma ukończone zadanie
        // (W prawdziwej aplikacji wymagałoby to bardziej zaawansowanego algorytmu)
        var streak = 0
        let completedDates = items
            .filter { $0.isCompleted && $0.completedDate != nil }
            .map { Calendar.current.startOfDay(for: $0.completedDate!) }
            .sorted(by: >)
        
        let uniqueDates = Set(completedDates)
        // Jeśli zrobiono coś dzisiaj lub wczoraj, streak trwa
        let today = Calendar.current.startOfDay(for: Date())
        
        if uniqueDates.contains(today) { streak += 1 }
        
        // Sprawdzamy wstecz... (uproszczone dla demo)
        return uniqueDates.count // Na razie pokazujemy liczbę dni aktywności ogółem
    }
    
    // --- 2. Dane do Wykresu ---
    var dataByCategory: [(category: String, count: Int)] {
        let grouped = Dictionary(grouping: items) { $0.category }
        return grouped.map { (key, value) in
            (category: key.rawValue, count: value.count)
        }.sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Karta "Dni z rzędu" (Streak)
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Dni aktywności")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(currentStreak) 🔥")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.orange)
                        }
                        Spacer()
                        Image(systemName: "flame.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange.opacity(0.3))
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.2)))
                    
                    // Wykres: Zadania wg Kategorii
                    VStack(alignment: .leading) {
                        Text("Zadania wg kategorii")
                            .font(.headline)
                        
                        if #available(iOS 16.0, *) {
                            Chart(dataByCategory, id: \.category) { item in
                                BarMark(
                                    x: .value("Kategoria", item.category),
                                    y: .value("Ilość", item.count)
                                )
                                .foregroundStyle(by: .value("Kategoria", item.category))
                            }
                            .frame(height: 200)
                        } else {
                            Text("Wykresy wymagają iOS 16")
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    
                    // Odznaki (Demo)
                    VStack(alignment: .leading) {
                        Text("Twoje Odznaki")
                            .font(.headline)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
                            BadgeView(icon: "star.fill", color: .yellow, text: "Start", unlocked: true)
                            BadgeView(icon: "checkmark.seal.fill", color: .blue, text: "10 Zadań", unlocked: items.filter{$0.isCompleted}.count >= 10)
                            BadgeView(icon: "flame.fill", color: .red, text: "3 Dni", unlocked: currentStreak >= 3)
                            BadgeView(icon: "crown.fill", color: .purple, text: "Mistrz", unlocked: false)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                }
                .padding()
            }
            .navigationTitle("Statystyki")
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
        }
    }
}

struct BadgeView: View {
    let icon: String
    let color: Color
    let text: String
    let unlocked: Bool
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(unlocked ? color : .gray)
                .padding()
                .background(unlocked ? color.opacity(0.2) : Color.black.opacity(0.1))
                .clipShape(Circle())
            
            Text(text)
                .font(.caption)
                .foregroundColor(unlocked ? .primary : .gray)
        }
        .opacity(unlocked ? 1.0 : 0.5)
        .saturation(unlocked ? 1.0 : 0.0)
    }
}
