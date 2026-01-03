//
//  CalendarViewModel.swift
//  Brolendar
//
//  Created by Kentin Even on 1/1/26.
//

import Foundation
import Combine

@MainActor
class CalendarViewModel: ObservableObject {
    @Published var events: [CalendarEvent] = []
    @Published var calendarSources: [CalendarSource] = []
    @Published var selectedDate = Date()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let calendarService: CalendarService
    private let groupService: GroupService
    
    init(calendarService: CalendarService = .shared, groupService: GroupService = .shared) {
        self.calendarService = calendarService
        self.groupService = groupService
    }
    
    init() {
        Task {
            await loadData()
        }
    }
    
    func loadData() async {
        isLoading = true
        
        // Charger les événements du calendrier natif
        do {
            try await calendarService.importNativeCalendarEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        // Charger les groupes et leurs événements
        do {
            try await groupService.loadUserGroups(userId: "current_user") // TODO: Remplacer par l'ID réel
            for group in groupService.groups {
                let members = try await groupService.getGroupMembers(groupId: group.id)
                try await calendarService.loadGroupEvents(groupId: group.id, members: members)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        events = calendarService.events
        calendarSources = calendarService.calendarSources
        isLoading = false
    }
    
    func importGoogleCalendar() async {
        do {
            try await calendarService.importGoogleCalendarEvents()
            events = calendarService.events
            calendarSources = calendarService.calendarSources
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func eventsForDate(_ date: Date) -> [CalendarEvent] {
        let calendar = Calendar.current
        return events.filter { event in
            calendar.isDate(event.startDate, inSameDayAs: date)
        }
    }
    
    func eventsForUser(_ userId: String) -> [CalendarEvent] {
        return events.filter { $0.userId == userId }
    }
    
    func getColorForUser(_ userId: String) -> String {
        return calendarService.getColorForUser(userId)
    }
}

