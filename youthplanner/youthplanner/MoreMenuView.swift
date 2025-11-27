//
//  MoreMenuView.swift
//  youthplanner
//
//  Created by Rafał Krystek on 25/11/2025.
//
import SwiftUI
import SwiftData

struct MoreMenuView: View {
    @Query var items: [PlannerItem]
    
    var completedCount: Int { items.filter { $0.isCompleted }.count }
    
    var currentStreak: Int {
        let dates = items.filter { $0.isCompleted }.compactMap { $0.completedDate }
        let uniqueDays = Set(dates.map { Calendar.current.startOfDay(for: $0) })
        return uniqueDays.count
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // --- KAFEL 1: STATYSTYKI (OGIEŃ / POMARAŃCZ) ---
                    ZStack(alignment: .topTrailing) {
                        NavigationLink(destination: StatsView()) {
                            StatsCardContent(streak: currentStreak, count: completedCount)
                        }
                        
                        // Przycisk udostępniania
                        ShareLink(
                            item: generateShareImage(),
                            preview: SharePreview("Mój Streak", image: generateShareImage())
                        ) {
                            Image(systemName: "square.and.arrow.up.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.black.opacity(0.2))
                                .clipShape(Circle())
                                .padding(8)
                        }
                    }

                    // --- KAFEL 2: USTAWIENIA (TERAZ BARDZO WIDOCZNE - NIEBIESKI) ---
                    NavigationLink(destination: SettingsView()) {
                        HStack {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Konfiguracja", systemImage: "gearshape.fill")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .textCase(.uppercase)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Text("Ustawienia")
                                    .font(.system(size: 32, weight: .bold)) // Duży tekst
                                    .foregroundColor(.white)
                                
                                Text("Motyw, Dane, Powiadomienia")
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.8))
                                    .multilineTextAlignment(.leading)
                            }
                            
                            Spacer()
                            
                            // Duża ikona dekoracyjna
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 60))
                                .foregroundColor(.white.opacity(0.2))
                                .rotationEffect(.degrees(-10))
                        }
                        .padding(20)
                        // Zmieniliśmy tło na żywy gradient Niebieski -> Fioletowy
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color.blue, Color.indigo]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .cornerRadius(20)
                        // Dodaliśmy cień i obrys, żeby "wyskakiwał" z tła
                        .shadow(color: .blue.opacity(0.4), radius: 10, y: 5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Menu")
            .background(Color("AppBackground"))
        }
    }
    
    // --- GENERATOR OBRAZKA (Bez zmian) ---
    @MainActor
    private func generateShareImage() -> Image {
        let viewToShare = VStack(spacing: 20) {
            Image(systemName: "flame.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("\(currentStreak)")
                .font(.system(size: 120, weight: .heavy))
                .foregroundColor(.white)
            
            Text("DNI Z RZĘDU")
                .font(.title2)
                .fontWeight(.bold)
                .tracking(2)
                .foregroundColor(.white.opacity(0.9))
            
            Text("W APLIKACJI YOUTHPLANNER")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("YouthPlanner")
            }
            .padding()
            .background(Color.white.opacity(0.2))
            .cornerRadius(20)
            .padding(.top, 40)
        }
        .frame(width: 1080/3, height: 1920/3)
        .background(
            LinearGradient(gradient: Gradient(colors: [Color.orange, Color.red, Color.purple]), startPoint: .top, endPoint: .bottom)
        )
        
        let renderer = ImageRenderer(content: viewToShare)
        renderer.scale = 3.0
        
        if let uiImage = renderer.uiImage {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "photo")
    }
}

// Wygląd kafelka Statystyk (Bez zmian)
struct StatsCardContent: View {
    let streak: Int
    let count: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 10) {
                Label("Twoja aktywność", systemImage: "chart.xyaxis.line")
                    .font(.caption)
                    .fontWeight(.bold)
                    .textCase(.uppercase)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack(alignment: .bottom) {
                    Text("\(streak)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                    Text("dni z rzędu")
                        .padding(.bottom, 8)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Capsule()
                    .fill(Color.white.opacity(0.3))
                    .frame(height: 6)
                    .overlay(
                        GeometryReader { geo in
                            Capsule().fill(Color.white).frame(width: geo.size.width * 0.7)
                        }, alignment: .leading
                    )
                
                Text("Łącznie ukończono: \(count) zadań")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            Image(systemName: "flame.fill")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.2))
                .rotationEffect(.degrees(15))
        }
        .padding(20)
        .background(
            LinearGradient(gradient: Gradient(colors: [Color.orange, Color.red]), startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
        .shadow(color: .orange.opacity(0.4), radius: 10, y: 5)
    }
}
