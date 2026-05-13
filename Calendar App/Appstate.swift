//
//  Appstate.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//
import SwiftUI
import Combine

class AppState: ObservableObject {
    // MARK: - Auth
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: UserAccount? = nil
    
    // MARK: - Navigation
    @Published var viewMode: CalendarViewMode = .month
    @Published var selectedDate: Date = Date()
    @Published var showSidebar: Bool = false
    @Published var activeTab: Int = 1  // 0=Schedule, 1=Calendars, 2=Settings
    
    // MARK: - Calendars
    @Published var calendars: [CalendarCategory] = CalendarCategory.defaults
    @Published var activeFilter: UUID? = nil  // nil = ALL
    
    // MARK: - Events
    @Published var events: [CalendarEvent] = CalendarEvent.samples
    
    // MARK: - Theme
    @Published var currentTheme: AppTheme = .light
    
    // MARK: - Sheets
    @Published var showingAddEvent: Bool = false
    @Published var showingAddCalendar: Bool = false
    @Published var selectedEvent: CalendarEvent? = nil
    @Published var showingThemeCustomizer: Bool = false
    
    // MARK: - Computed
    var enabledCalendars: [CalendarCategory] {
        calendars.filter { $0.isEnabled }
    }
    
    func events(for date: Date) -> [CalendarEvent] {
        let cal = Calendar.current
        return filteredEvents.filter { cal.isDate($0.date, inSameDayAs: date) }
    }
    
    func events(for month: Date) -> [CalendarEvent] {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: month)
        return filteredEvents.filter {
            let ec = cal.dateComponents([.year, .month], from: $0.date)
            return ec.year == comps.year && ec.month == comps.month
        }
    }
    
    var filteredEvents: [CalendarEvent] {
        let enabledIDs = Set(enabledCalendars.map { $0.id })
        var evts = events.filter { enabledIDs.contains($0.categoryID) }
        if let filter = activeFilter {
            evts = evts.filter { $0.categoryID == filter }
        }
        return evts
    }
    
    func color(for categoryID: UUID) -> Color {
        calendars.first(where: { $0.id == categoryID })?.color.color ?? .blue
    }
    
    func calendar(for id: UUID) -> CalendarCategory? {
        calendars.first(where: { $0.id == id })
    }
    
    func addEvent(_ event: CalendarEvent) {
        events.append(event)
    }
    
    func updateEvent(_ event: CalendarEvent) {
        if let idx = events.firstIndex(where: { $0.id == event.id }) {
            events[idx] = event
        }
    }
    
    func deleteEvent(_ event: CalendarEvent) {
        events.removeAll { $0.id == event.id }
    }
    
    func toggleCalendar(_ id: UUID) {
        if let idx = calendars.firstIndex(where: { $0.id == id }) {
            calendars[idx].isEnabled.toggle()
        }
    }
    
    func addCalendar(_ cal: CalendarCategory) {
        calendars.append(cal)
    }
    
    func deleteCalendar(_ id: UUID) {
        calendars.removeAll { $0.id == id }
        events.removeAll { $0.categoryID == id }
    }
}

// MARK: - Sample Data
extension CalendarEvent {
    static var samples: [CalendarEvent] {
        let cal = Calendar.current
        let now = Date()
        
        func date(_ daysOffset: Int, _ hour: Int = 9) -> Date {
            let d = cal.date(byAdding: .day, value: daysOffset, to: now) ?? now
            return cal.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
        }
        
        let categories = CalendarCategory.defaults
        
        return [
            CalendarEvent(title: "Team Standup", date: date(0, 9), endDate: date(0, 10), categoryID: categories[1].id, description: "Daily sync", reminders: [.fiveMins]),
            CalendarEvent(title: "Design Review", date: date(1, 14), endDate: date(1, 15), categoryID: categories[1].id),
            CalendarEvent(title: "Gym", date: date(0, 7), endDate: date(0, 8), categoryID: categories[3].id),
            CalendarEvent(title: "CS101 Lecture", date: date(1, 10), endDate: date(1, 11, 30), categoryID: categories[2].id),
            CalendarEvent(title: "Dinner with family", date: date(2, 19), endDate: date(2, 21), categoryID: categories[0].id),
            CalendarEvent(title: "Submit Assignment", date: date(3, 23), isTask: true, categoryID: categories[2].id, reminders: [.oneDay]),
            CalendarEvent(title: "Doctor Appointment", date: date(5, 10), categoryID: categories[0].id),
            CalendarEvent(title: "Sprint Planning", date: date(7, 10), endDate: date(7, 12), categoryID: categories[1].id),
            CalendarEvent(title: "Soccer Practice", date: date(-1, 17), categoryID: categories[3].id),
            CalendarEvent(title: "Exam Prep", date: date(4, 18), isTask: true, categoryID: categories[2].id,
                         checklist: [
                             ChecklistItem(title: "Review Chapter 5"),
                             ChecklistItem(title: "Practice problems"),
                             ChecklistItem(title: "Make flashcards")
                         ]),
        ]
    }
}
