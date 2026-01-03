//
//  MainCalendarView.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import SwiftUI

struct MainCalendarView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var calendarViewModel = CalendarViewModel()
    @StateObject private var groupViewModel = GroupViewModel()
    @State private var selectedDate = Date()
    @State private var showGroupManagement = false
    @State private var showImportCalendar = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // En-tête avec calendrier
                calendarHeader
                
                // Liste des événements
                eventsList
            }
            .navigationTitle("Brolendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button(action: {
                            showImportCalendar = true
                        }) {
                            Label("Importer un calendrier", systemImage: "calendar.badge.plus")
                        }
                        
                        Button(action: {
                            showGroupManagement = true
                        }) {
                            Label("Gérer les groupes", systemImage: "person.2")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: {
                            authViewModel.signOut()
                        }) {
                            Label("Déconnexion", systemImage: "arrow.right.square")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showGroupManagement) {
                GroupManagementView(viewModel: groupViewModel)
            }
            .sheet(isPresented: $showImportCalendar) {
                ImportCalendarView(calendarViewModel: calendarViewModel)
            }
        }
    }
    
    private var calendarHeader: some View {
        VStack(spacing: 16) {
            // Sélecteur de date
            DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
            
            // Sources de calendrier actives
            if !calendarViewModel.calendarSources.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(calendarViewModel.calendarSources) { source in
                            CalendarSourceBadge(source: source)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
    }
    
    private var eventsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                let eventsForSelectedDate = calendarViewModel.eventsForDate(selectedDate)
                
                if eventsForSelectedDate.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("Aucun événement ce jour")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    ForEach(eventsForSelectedDate) { event in
                        EventRow(event: event, color: calendarViewModel.getColorForUser(event.userId))
                    }
                }
            }
            .padding()
        }
    }
}

struct CalendarSourceBadge: View {
    let source: CalendarSource
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color(hex: source.color))
                .frame(width: 8, height: 8)
            Text(source.name)
                .font(.caption)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct EventRow: View {
    let event: CalendarEvent
    let color: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Barre de couleur
            Rectangle()
                .fill(Color(hex: color))
                .frame(width: 4)
                .cornerRadius(2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                
                HStack {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatTime(event.startDate))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if event.endDate != event.startDate {
                        Text(" - \(formatTime(event.endDate))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let location = event.location {
                    HStack {
                        Image(systemName: "mappin")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(location)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    MainCalendarView()
}

