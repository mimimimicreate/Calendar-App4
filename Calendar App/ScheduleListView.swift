//
//  ScheduleListView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

struct ScheduleListView: View {
    @EnvironmentObject var appState: AppState

    var groupedEvents: [(Date, [CalendarEvent])] {
        let sorted = appState.filteredEvents.sorted { $0.date < $1.date }
        var groups: [Date: [CalendarEvent]] = [:]
        let cal = Calendar.current
        for event in sorted {
            let day = cal.startOfDay(for: event.date)
            groups[day, default: []].append(event)
        }
        return groups.sorted { $0.key < $1.key }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    withAnimation(.spring(response: 0.35)) { appState.showSidebar = true }
                } label: {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 20))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }
                Spacer()
                Text("Your Schedule")
                    .font(.custom(appState.currentTheme.fontName, size: 22))
                    .fontWeight(.bold)
                    .foregroundStyle(appState.currentTheme.monthTextColor.color)
                Spacer()
                Button {
                    appState.showingAddEvent = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            CalendarFilterTabs()

            if groupedEvents.isEmpty {
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 48))
                        .foregroundStyle(appState.currentTheme.accentColor.color.opacity(0.4))
                    Text("No events scheduled")
                        .font(.system(size: 17))
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.5))
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                        ForEach(groupedEvents, id: \.0) { date, events in
                            Section {
                                ForEach(events) { event in
                                    ScheduleEventRow(event: event)
                                        .onTapGesture { appState.selectedEvent = event }
                                }
                            } header: {
                                ScheduleDateHeader(date: date)
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

struct ScheduleDateHeader: View {
    @EnvironmentObject var appState: AppState
    let date: Date

    var isToday: Bool { Calendar.current.isDateInToday(date) }

    var body: some View {
        HStack(spacing: 10) {
            if isToday {
                Text("TODAY")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(appState.currentTheme.accentColor.color))
            } else {
                Text(date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(0.3)
                    .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.5))
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(appState.currentTheme.backgroundStyle == .solidColor(appState.currentTheme.backgroundStyle.asColor ?? CodableColor(.white)) ? appState.currentTheme.backgroundStyle.asColor?.color.opacity(0.95) ?? Color(.systemBackground).opacity(0.95) : Color(.systemBackground).opacity(0.85))
    }
}

struct ScheduleEventRow: View {
    @EnvironmentObject var appState: AppState
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: 12) {
            // Color bar
            RoundedRectangle(cornerRadius: 2)
                .fill(appState.color(for: event.categoryID))
                .frame(width: 4)
                .frame(height: 54)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    if event.isTask {
                        Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14))
                            .foregroundStyle(event.isCompleted ? appState.color(for: event.categoryID) : appState.currentTheme.textColor.color.opacity(0.4))
                    }
                    Text(event.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(appState.currentTheme.textColor.color)
                        .strikethrough(event.isCompleted)
                }

                HStack(spacing: 6) {
                    Text(event.date.formatted(.dateTime.hour().minute()))
                        .font(.system(size: 12))
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.5))

                    if let cal = appState.calendar(for: event.categoryID) {
                        Text("•")
                            .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.3))
                        Text(cal.name)
                            .font(.system(size: 12))
                            .foregroundStyle(cal.color.color)
                    }
                }

                if !event.description.isEmpty {
                    Text(event.description)
                        .font(.system(size: 12))
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.45))
                        .lineLimit(1)
                }
            }

            Spacer()

            if !event.reminders.isEmpty {
                Image(systemName: "bell.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(appState.currentTheme.accentColor.color.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.clear)
        .contentShape(Rectangle())
    }
}

// Helper extension for BackgroundStyle
extension BackgroundStyle {
    var asColor: CodableColor? {
        if case .solidColor(let c) = self { return c }
        return nil
    }
}
