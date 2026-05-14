//
//  DayPlannerView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

struct DayPlannerView: View {
    @EnvironmentObject var appState: AppState
    private let hours = Array(0...23)
    private let cal = Calendar.current

    var dayEvents: [CalendarEvent] {
        let events = appState.events // assume this is an array of CalendarEvent
        return events
            .filter { Calendar.current.isDate($0.date, inSameDayAs: appState.selectedDate) }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    withAnimation { appState.viewMode = .month }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }

                Spacer()

                VStack(spacing: 2) {
                    Text(appState.selectedDate.formatted(.dateTime.weekday(.wide)))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.5))
                    Text(appState.selectedDate.formatted(.dateTime.month(.wide).day().year()))
                        .font(.custom(appState.currentTheme.fontName, size: 20))
                        .fontWeight(.bold)
                        .foregroundStyle(appState.currentTheme.monthTextColor.color)
                }

                Spacer()

                HStack(spacing: 16) {
                    Button {
                        appState.showingAddEvent = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(appState.currentTheme.accentColor.color)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // Day nav strip
            DayNavStrip()

            Divider()

            // Timeline
            ScrollViewReader { proxy in
                ScrollView {
                    ZStack(alignment: .topLeading) {
                        // Hour rows
                        VStack(spacing: 0) {
                            ForEach(hours, id: \.self) { hour in
                                HourRow(hour: hour)
                            }
                        }

                        // Event blocks
                        ForEach(dayEvents) { event in
                            DayEventBlock(event: event)
                                .onTapGesture { appState.selectedEvent = event }
                        }
                    }
                    .id("timeline")
                }
                .onAppear {
                    let currentHour = cal.component(.hour, from: Date())
                    proxy.scrollTo(max(0, currentHour - 1), anchor: .top)
                }
            }
        }
    }
}

struct DayNavStrip: View {
    @EnvironmentObject var appState: AppState
    private let cal = Calendar.current

    var weekDates: [Date] {
        let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: appState.selectedDate)) ?? appState.selectedDate
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: startOfWeek) }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(weekDates, id: \.self) { date in
                let isSelected = cal.isDate(date, inSameDayAs: appState.selectedDate)
                let isToday = cal.isDateInToday(date)

                Button {
                    withAnimation { appState.selectedDate = date }
                } label: {
                    VStack(spacing: 4) {
                        Text(date.formatted(.dateTime.weekday(.narrow)))
                            .font(.system(size: 11))
                            .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.4))
                        ZStack {
                            if isSelected {
                                Circle().fill(appState.currentTheme.accentColor.color).frame(width: 30, height: 30)
                            } else if isToday {
                                Circle().fill(appState.currentTheme.accentColor.color.opacity(0.2)).frame(width: 30, height: 30)
                            }
                            Text("\(cal.component(.day, from: date))")
                                .font(.system(size: 15, weight: isSelected || isToday ? .bold : .regular))
                                .foregroundStyle(isSelected ? .white : appState.currentTheme.textColor.color)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
    }
}

struct HourRow: View {
    @EnvironmentObject var appState: AppState
    let hour: Int

    var label: String {
        let h = hour % 12 == 0 ? 12 : hour % 12
        let suffix = hour < 12 ? "AM" : "PM"
        return hour == 0 ? "" : "\(h) \(suffix)"
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.35))
                .frame(width: 44, alignment: .trailing)
                .offset(y: -7)

            Rectangle()
                .fill(appState.currentTheme.gridColor.color)
                .frame(height: 0.5)
                .padding(.trailing, 8)
        }
        .frame(height: 60)
        .id(hour)
    }
}

struct DayEventBlock: View {
    @EnvironmentObject var appState: AppState
    let event: CalendarEvent
    private let cal = Calendar.current

    var topOffset: CGFloat {
        let hour = cal.component(.hour, from: event.date)
        let minute = cal.component(.minute, from: event.date)
        return CGFloat(hour) * 60 + CGFloat(minute)
    }

    var height: CGFloat {
        guard let end = event.endDate else { return 50 }
        let duration = end.timeIntervalSince(event.date) / 60
        return max(40, CGFloat(duration))
    }

    var body: some View {
        HStack(spacing: 0) {
            Spacer().frame(width: 56)
            RoundedRectangle(cornerRadius: 8)
                .fill(appState.color(for: event.categoryID).opacity(0.85))
                .overlay(
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                            if height > 36 {
                                Text(event.date.formatted(.dateTime.hour().minute()))
                                    .font(.system(size: 10))
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                        .padding(6)
                        Spacer()
                    }
                )
                .frame(height: height)
                .padding(.trailing, 12)
        }
        .offset(y: topOffset)
    }
}
