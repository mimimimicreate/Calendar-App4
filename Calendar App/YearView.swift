//
//  YearView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//

import SwiftUI

struct YearView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentYear: Int = Calendar.current.component(.year, from: Date())
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
    
    var months: [Date] {
        (0..<12).compactMap { m in
            Calendar.current.date(from: DateComponents(year: currentYear, month: m + 1, day: 1))
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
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
                
                HStack(spacing: 20) {
                    Button {
                        withAnimation { currentYear -= 1 }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(appState.currentTheme.accentColor.color)
                    }
                    
                    Text("\(currentYear)")
                        .font(.custom(appState.currentTheme.fontName, size: 32))
                        .fontWeight(.bold)
                        .foregroundStyle(appState.currentTheme.yearTextColor.color)
                    
                    Button {
                        withAnimation { currentYear += 1 }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(appState.currentTheme.accentColor.color)
                    }
                }
                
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
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(months, id: \.self) { month in
                        MiniMonthView(month: month)
                            .onTapGesture {
                                appState.viewMode = .month
                                appState.selectedDate = month
                            }
                    }
                }
                .padding(16)
            }
        }
    }
}

struct MiniMonthView: View {
    @EnvironmentObject var appState: AppState
    let month: Date
    
    private let cal = Calendar.current
    private let dayLabels = ["S","M","T","W","T","F","S"]
    
    var dates: [Date] {
        guard let interval = cal.dateInterval(of: .month, for: month) else { return [] }
        let first = interval.start
        let weekday = cal.component(.weekday, from: first) - 1
        var result: [Date] = []
        for i in (1...max(1,weekday)).reversed() {
            if let d = cal.date(byAdding: .day, value: -i, to: first) { result.append(d) }
        }
        var cur = first
        while cal.isDate(cur, equalTo: month, toGranularity: .month) {
            result.append(cur)
            guard let n = cal.date(byAdding: .day, value: 1, to: cur) else { break }
            cur = n
        }
        while result.count < 35 {
            if let last = result.last, let n = cal.date(byAdding: .day, value: 1, to: last) {
                result.append(n)
            } else { break }
        }
        return Array(result.prefix(35))
    }
    
    var body: some View {
        VStack(spacing: 4) {
            // Month name
            Text(month.formatted(.dateTime.month(.abbreviated)))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(appState.currentTheme.monthTextColor.color)
            
            // Day headers
            HStack(spacing: 0) {
                ForEach(dayLabels, id: \.self) { d in
                    Text(d)
                        .font(.system(size: 7))
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.4))
                }
            }
            
            // Dates grid
            let weeks = stride(from: 0, to: dates.count, by: 7).map { Array(dates[$0..<min($0+7,dates.count)]) }
            ForEach(weeks.indices, id: \.self) { wi in
                HStack(spacing: 0) {
                    ForEach(weeks[wi], id: \.self) { date in
                        let inMonth = cal.isDate(date, equalTo: month, toGranularity: .month)
                        let isToday = cal.isDateInToday(date)
                        let hasEvents = appState.events.contains { event in
                            cal.isDate(event.date, inSameDayAs: date)
                        }
                        
                        ZStack {
                            if isToday {
                                Circle()
                                    .fill(appState.currentTheme.accentColor.color)
                                    .frame(width: 18, height: 18)
                            }
                            VStack(spacing: 1) {
                                Text("\(cal.component(.day, from: date))")
                                    .font(.system(size: 8, weight: isToday ? .bold : .regular))
                                    .foregroundStyle(
                                        isToday ? .white :
                                        inMonth ? appState.currentTheme.textColor.color :
                                        appState.currentTheme.textColor.color.opacity(0.2)
                                    )
                                if hasEvents && inMonth {
                                    Circle()
                                        .fill(appState.currentTheme.accentColor.color)
                                        .frame(width: 3, height: 3)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 18)
                    }
                }
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(appState.currentTheme.gridColor.color, lineWidth: 0.5)
                )
        )
    }
}

