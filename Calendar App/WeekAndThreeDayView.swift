//
//  WeekAndThreeDayView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

// MARK: - Week View
struct WeekView: View {
    @EnvironmentObject var appState: AppState
    private let cal = Calendar.current
    private let hours = Array(0...23)

    var weekDates: [Date] {
        let start = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: appState.selectedDate)) ?? appState.selectedDate
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        VStack(spacing: 0) {
            MultiDayHeader(dates: weekDates, title: "Week View")
            MultiDayGrid(dates: weekDates)
        }
    }
}

// MARK: - 3-Day View
struct ThreeDayView: View {
    @EnvironmentObject var appState: AppState
    private let cal = Calendar.current

    var threeDates: [Date] {
        (-1...1).compactMap { cal.date(byAdding: .day, value: $0, to: appState.selectedDate) }
    }

    var body: some View {
        VStack(spacing: 0) {
            MultiDayHeader(dates: threeDates, title: "3-Day View")
            MultiDayGrid(dates: threeDates)
        }
    }
}

// MARK: - Shared Multi-Day Header
struct MultiDayHeader: View {
    @EnvironmentObject var appState: AppState
    let dates: [Date]
    let title: String
    private let cal = Calendar.current

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    withAnimation(.spring(response: 0.35)) { appState.showSidebar = true }
                } label: {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 20))
                        .foregroundStyle(appState.currentTheme.accentColor.color)
                }
                Spacer()
                Text(headerTitle)
                    .font(.custom(appState.currentTheme.fontName, size: 20))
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
            .padding(.vertical, 12)

            // Day columns header
            HStack(spacing: 0) {
                Spacer().frame(width: 44) // time gutter
                ForEach(dates, id: \.self) { date in
                    let isToday = cal.isDateInToday(date)
                    let isSelected = cal.isDate(date, inSameDayAs: appState.selectedDate)

                    Button {
                        appState.selectedDate = date
                    } label: {
                        VStack(spacing: 3) {
                            Text(date.formatted(.dateTime.weekday(.abbreviated)))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.45))
                            ZStack {
                                if isToday || isSelected {
                                    Circle()
                                        .fill(isSelected ? appState.currentTheme.accentColor.color : appState.currentTheme.accentColor.color.opacity(0.2))
                                        .frame(width: 28, height: 28)
                                }
                                Text("\(cal.component(.day, from: date))")
                                    .font(.system(size: 14, weight: isToday || isSelected ? .bold : .regular))
                                    .foregroundStyle(isSelected ? .white : appState.currentTheme.textColor.color)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 6)

            Divider()
        }
    }

    var headerTitle: String {
        guard let first = dates.first, let last = dates.last else { return title }
        if cal.isDate(first, equalTo: last, toGranularity: .month) {
            return first.formatted(.dateTime.month(.wide).year())
        }
        return "\(first.formatted(.dateTime.month(.abbreviated))) – \(last.formatted(.dateTime.month(.abbreviated).year()))"
    }
}

// MARK: - Multi-Day Grid
struct MultiDayGrid: View {
    @EnvironmentObject var appState: AppState
    let dates: [Date]
    private let hours = Array(0...23)
    private let cal = Calendar.current

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                    // Time gutter
                    VStack(spacing: 0) {
                        ForEach(hours, id: \.self) { h in
                            Text(hourLabel(h))
                                .font(.system(size: 10))
                                .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.35))
                                .frame(width: 44, height: 60, alignment: .topTrailing)
                                .padding(.trailing, 4)
                                .offset(y: -7)
                                .id(h)
                        }
                    }

                    // Day columns
                    ForEach(dates, id: \.self) { date in
                        ZStack(alignment: .topLeading) {
                            // Hour lines
                            VStack(spacing: 0) {
                                ForEach(hours, id: \.self) { _ in
                                    Rectangle()
                                        .fill(appState.currentTheme.gridColor.color)
                                        .frame(height: 0.5)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 60, alignment: .top)
                                }
                            }

                            // Events
                            ForEach(appState.events.filter { cal.isDate($0.date, inSameDayAs: date) }) { event in
                                MultiDayEventChip(event: event)
                                    .onTapGesture { appState.selectedEvent = event }
                            }
                        }
                        .frame(maxWidth: .infinity)

                        if date != dates.last {
                            Rectangle()
                                .fill(appState.currentTheme.gridColor.color)
                                .frame(width: 0.5)
                        }
                    }
                }
                .padding(.bottom, 20)
            }
            .onAppear {
                let h = cal.component(.hour, from: Date())
                proxy.scrollTo(max(0, h - 1), anchor: .top)
            }
        }
    }

    func hourLabel(_ h: Int) -> String {
        guard h > 0 else { return "" }
        let hh = h % 12 == 0 ? 12 : h % 12
        return "\(hh)\(h < 12 ? "a" : "p")"
    }
}

struct MultiDayEventChip: View {
    @EnvironmentObject var appState: AppState
    let event: CalendarEvent
    private let cal = Calendar.current

    var topOffset: CGFloat {
        let h = cal.component(.hour, from: event.date)
        let m = cal.component(.minute, from: event.date)
        return CGFloat(h) * 60 + CGFloat(m)
    }

    var height: CGFloat {
        guard let end = event.endDate else { return 44 }
        let mins = end.timeIntervalSince(event.date) / 60
        return max(28, CGFloat(mins))
    }

    var body: some View {
        Text(event.title)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.white)
            .lineLimit(2)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(appState.color(for: event.categoryID).opacity(0.85))
            )
            .padding(.horizontal, 2)
            .offset(y: topOffset)
    }
}
