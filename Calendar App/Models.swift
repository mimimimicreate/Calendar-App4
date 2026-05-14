//
//  Models.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//
import SwiftUI
import Foundation

// MARK: - Calendar Category
struct CalendarCategory: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var color: CodableColor
    var icon: String
    var isEnabled: Bool = true
    
    static let defaults: [CalendarCategory] = [
        CalendarCategory(name: "Personal", color: CodableColor(.blue), icon: "person.fill"),
        CalendarCategory(name: "Work", color: CodableColor(.orange), icon: "briefcase.fill"),
        CalendarCategory(name: "School", color: CodableColor(.purple), icon: "graduationcap.fill"),
        CalendarCategory(name: "Sports", color: CodableColor(.green), icon: "sportscourt.fill"),
        CalendarCategory(name: "Holidays", color: CodableColor(.red), icon: "star.fill")
    ]
}

// MARK: - Event
struct CalendarEvent: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var date: Date
    var endDate: Date?
    var isAllDay: Bool = false
    var categoryID: UUID
    var description: String = ""
    var location: String = ""
    var reminders: [ReminderOption] = []
    var checklist: [ChecklistItem] = []
    var notes: String = ""
    var isTask: Bool = false
    var isCompleted: Bool = false
    var linkedEventID: UUID? = nil
    var startDate: Date { isAllDay ? date.addingTimeInterval(-1.0) : date }
}

// MARK: - Checklist Item
struct ChecklistItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
}

// MARK: - Reminder Option
enum ReminderOption: String, Codable, CaseIterable, Identifiable {
    case atTime = "At time of event"
    case fiveMins = "5 minutes before"
    case tenMins = "10 minutes before"
    case thirtyMins = "30 minutes before"
    case oneHour = "1 hour before"
    case oneDay = "1 day before"
    case oneWeek = "1 week before"
    
    var id: String { rawValue }
}

// MARK: - App Theme
struct AppTheme: Codable, Equatable {
    var name: String
    var backgroundStyle: BackgroundStyle
    var primaryColor: CodableColor
    var accentColor: CodableColor
    var gridColor: CodableColor
    var textColor: CodableColor
    var monthTextColor: CodableColor
    var yearTextColor: CodableColor
    var fontName: String
    
    static let light = AppTheme(
        name: "Light",
        backgroundStyle: .solidColor(CodableColor(.white)),
        primaryColor: CodableColor(Color(red: 0.4, green: 0.7, blue: 1.0)),
        accentColor: CodableColor(Color(red: 0.2, green: 0.5, blue: 0.9)),
        gridColor: CodableColor(Color(.systemGray5)),
        textColor: CodableColor(.black),
        monthTextColor: CodableColor(.black),
        yearTextColor: CodableColor(Color(red: 0.3, green: 0.3, blue: 0.3)),
        fontName: "Georgia"
    )
    
    static let cute = AppTheme(
        name: "Cute",
        backgroundStyle: .solidColor(CodableColor(Color(red: 1.0, green: 0.95, blue: 0.97))),
        primaryColor: CodableColor(Color(red: 1.0, green: 0.7, blue: 0.8)),
        accentColor: CodableColor(Color(red: 0.95, green: 0.5, blue: 0.65)),
        gridColor: CodableColor(Color(red: 0.95, green: 0.85, blue: 0.9)),
        textColor: CodableColor(Color(red: 0.4, green: 0.2, blue: 0.3)),
        monthTextColor: CodableColor(Color(red: 0.9, green: 0.4, blue: 0.6)),
        yearTextColor: CodableColor(Color(red: 0.7, green: 0.4, blue: 0.55)),
        fontName: "Georgia-Italic"
    )
    
    static let calm = AppTheme(
        name: "Calm",
        backgroundStyle: .solidColor(CodableColor(Color(red: 0.93, green: 0.96, blue: 1.0))),
        primaryColor: CodableColor(Color(red: 0.55, green: 0.75, blue: 0.95)),
        accentColor: CodableColor(Color(red: 0.3, green: 0.6, blue: 0.9)),
        gridColor: CodableColor(Color(red: 0.85, green: 0.9, blue: 0.97)),
        textColor: CodableColor(Color(red: 0.2, green: 0.3, blue: 0.45)),
        monthTextColor: CodableColor(Color(red: 0.3, green: 0.55, blue: 0.8)),
        yearTextColor: CodableColor(Color(red: 0.4, green: 0.55, blue: 0.7)),
        fontName: "Georgia"
    )
    
    static let energetic = AppTheme(
        name: "Energetic",
        backgroundStyle: .solidColor(CodableColor(Color(red: 0.05, green: 0.05, blue: 0.1))),
        primaryColor: CodableColor(Color(red: 1.0, green: 0.3, blue: 0.1)),
        accentColor: CodableColor(Color(red: 1.0, green: 0.8, blue: 0.0)),
        gridColor: CodableColor(Color(red: 0.2, green: 0.2, blue: 0.25)),
        textColor: CodableColor(.white),
        monthTextColor: CodableColor(Color(red: 1.0, green: 0.4, blue: 0.1)),
        yearTextColor: CodableColor(Color(red: 1.0, green: 0.8, blue: 0.0)),
        fontName: "Georgia-BoldItalic"
    )
    
    static let dark = AppTheme(
        name: "Dark",
        backgroundStyle: .solidColor(CodableColor(Color(red: 0.1, green: 0.1, blue: 0.15))),
        primaryColor: CodableColor(Color(red: 0.4, green: 0.6, blue: 1.0)),
        accentColor: CodableColor(Color(red: 0.5, green: 0.7, blue: 1.0)),
        gridColor: CodableColor(Color(red: 0.2, green: 0.22, blue: 0.28)),
        textColor: CodableColor(.white),
        monthTextColor: CodableColor(.white),
        yearTextColor: CodableColor(Color(red: 0.7, green: 0.7, blue: 0.8)),
        fontName: "Georgia"
    )
    
    static let presets: [AppTheme] = [.light, .cute, .calm, .energetic, .dark]
}

enum BackgroundStyle: Codable, Equatable {
    case solidColor(CodableColor)
    case imageData(Data)
    
    enum CodingKeys: String, CodingKey {
        case type, color, imageData
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        if type == "color" {
            let color = try container.decode(CodableColor.self, forKey: .color)
            self = .solidColor(color)
        } else {
            let data = try container.decode(Data.self, forKey: .imageData)
            self = .imageData(data)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .solidColor(let color):
            try container.encode("color", forKey: .type)
            try container.encode(color, forKey: .color)
        case .imageData(let data):
            try container.encode("image", forKey: .type)
            try container.encode(data, forKey: .imageData)
        }
    }
}

// MARK: - CodableColor wrapper
struct CodableColor: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double
    
    init(_ color: Color) {
        let uiColor = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        red = Double(r); green = Double(g); blue = Double(b); alpha = Double(a)
    }
    
    var color: Color { Color(red: red, green: green, blue: blue, opacity: alpha) }
}

// MARK: - Calendar View Mode
enum CalendarViewMode: String, CaseIterable {
    case year = "Year"
    case month = "Month"
    case week = "Week"
    case threeDay = "3 Day"
    case day = "Day"
    case schedule = "Schedule"
}

// MARK: - User Account
struct UserAccount: Codable {
    var id = UUID()
    var name: String
    var email: String
    var avatarData: Data?
}
