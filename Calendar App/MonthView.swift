//
//  MonthView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//
import SwiftUI

struct MonthView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentMonth: Date = Date()
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            MonthTopBar(currentMonth: $currentMonth)
            
            // Calendar filter tabs
            CalendarFilterTabs()
            
            // Month grid
            MonthGridView(currentMonth: currentMonth)
            
            Spacer(minLength: 0)
        }
    }
}

struct MonthTopBar: View {
    @EnvironmentObject var appState: AppState
    @Binding var currentMonth: Date
    
    var body: some View {
        HStack(alignment: .center) {
            // Menu / sidebar toggle
            Button {
                withAnimation(.spring(response: 0.35)) {
                    appState.showSidebar = true
                }
            } label: {
                Image(systemName: "sidebar.left")
                    .font(.system(size: 20))
                    .foregroundStyle(appState.currentTheme.accentColor.color)
            }
            
            Spacer()
            
            // Month + year title
            VStack(spacing: 1) {
                Text(currentMonth.formatted(.dateTime.month(.wide)))
                    .font(.custom(appState.currentTheme.fontName, size: 26))
                    .fontWeight(.bold)
                    .foregroundStyle(appState.currentTheme.monthTextColor.color)
                Text(currentMonth.formatted(.dateTime.year()))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(appState.currentTheme.yearTextColor.color)
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                // Search
                Button {
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }
                
                // Add event
                Button {
                    appState.showingAddEvent = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        
        // Month navigation arrows
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(appState.currentTheme.accentColor.color)
            }
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    currentMonth = Date()
                    appState.selectedDate = Date()
                }
            } label: {
                Text("Today")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(appState.currentTheme.accentColor.color)
            }
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(appState.currentTheme.accentColor.color)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

struct CalendarFilterTabs: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterTab(title: "ALL", id: nil)
                ForEach(appState.enabledCalendars) { cal in
                    FilterTab(title: cal.name.uppercased(), id: cal.id, color: cal.color.color)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}

struct FilterTab: View {
    @EnvironmentObject var appState: AppState
    let title: String
    let id: UUID?
    var color: Color = Color(red: 0.4, green: 0.65, blue: 0.95)
    
    var isActive: Bool { appState.activeFilter == id }
    
    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                appState.activeFilter = isActive ? nil : id
            }
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .tracking(0.5)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isActive ? (id == nil ? appState.currentTheme.accentColor.color : color) : Color(.systemGray5))
                )
                .foregroundStyle(isActive ? .white : appState.currentTheme.textColor.color.opacity(0.7))
        }
    }
}

struct MonthGridView: View {
    @EnvironmentObject var appState: AppState
    let currentMonth: Date
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Day headers
            HStack(spacing: 0) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.5))
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
            
            // Divider
            Rectangle()
                .fill(appState.currentTheme.gridColor.color)
                .frame(height: 0.5)
            
            // Grid
            let dates = monthDates()
            let weeks = stride(from: 0, to: dates.count, by: 7).map { Array(dates[$0..<min($0+7, dates.count)]) }
            
            VStack(spacing: 0) {
                ForEach(weeks.indices, id: \.self) { wi in
                    HStack(spacing: 0) {
                        ForEach(weeks[wi], id: \.self) { date in
                            DayCell(date: date, isCurrentMonth: calendar.isDate(date, equalTo: currentMonth, toGranularity: .month))
                        }
                    }
                    if wi < weeks.count - 1 {
                        Rectangle()
                            .fill(appState.currentTheme.gridColor.color)
                            .frame(height: 0.5)
                            .padding(.horizontal, 8)
                    }
                }
            }
            .padding(.horizontal, 8)
        }
    }
    
    func monthDates() -> [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else { return [] }
        let firstDay = monthInterval.start
        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1 // 0=Sun
        
        var dates: [Date] = []
        // Pre-fill
        for i in (1...max(1, firstWeekday)).reversed() {
            if let d = calendar.date(byAdding: .day, value: -i, to: firstDay) {
                dates.append(d)
            }
        }
        // Month days
        var current = firstDay
        while calendar.isDate(current, equalTo: currentMonth, toGranularity: .month) {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        // Post-fill to complete grid (6 rows = 42 cells)
        while dates.count < 42 {
            if let last = dates.last, let next = calendar.date(byAdding: .day, value: 1, to: last) {
                dates.append(next)
            } else { break }
        }
        return dates
    }
}

struct DayCell: View {
    @EnvironmentObject var appState: AppState
    let date: Date
    let isCurrentMonth: Bool
    
    private let calendar = Calendar.current
    
    var isToday: Bool { calendar.isDateInToday(date) }
    var isSelected: Bool { calendar.isDate(date, inSameDayAs: appState.selectedDate) }
    var dayEvents: [CalendarEvent] {
        appState.events.filter { event in
            calendar.isDate(event.startDate, inSameDayAs: date)
        }
    }
    
    var body: some View {
        Button {
            appState.selectedDate = date
            appState.viewMode = .day
        } label: {
            VStack(spacing: 2) {
                // Day number
                ZStack {
                    if isToday {
                        Circle()
                            .fill(appState.currentTheme.accentColor.color)
                            .frame(width: 30, height: 30)
                    } else if isSelected {
                        Circle()
                            .fill(appState.currentTheme.primaryColor.color.opacity(0.3))
                            .frame(width: 30, height: 30)
                    }
                    Text("\(calendar.component(.day, from: date))")
                        .font(.system(size: 15, weight: isToday ? .bold : .regular))
                        .foregroundStyle(
                            isToday ? .white :
                            isCurrentMonth ? appState.currentTheme.textColor.color :
                            appState.currentTheme.textColor.color.opacity(0.3)
                        )
                }
                
                // Event dots
                HStack(spacing: 2) {
                    ForEach(dayEvents.prefix(3)) { event in
                        Circle()
                            .fill(appState.color(for: event.categoryID))
                            .frame(width: 5, height: 5)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                appState.selectedDate = date
                appState.showingAddEvent = true
            } label: {
                Label("Add Event", systemImage: "plus")
            }
            Button {
                appState.selectedDate = date
                appState.viewMode = .day
            } label: {
                Label("View Day", systemImage: "calendar.day.timeline.left")
            }
        }
    }
}

