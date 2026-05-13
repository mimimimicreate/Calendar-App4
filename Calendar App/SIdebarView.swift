//
//  SIdebarView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Chronicle")
                    .font(.custom("Georgia-Italic", size: 26))
                    .foregroundStyle(appState.currentTheme.accentColor.color)
                if let user = appState.currentUser {
                    Text(user.name)
                        .font(.system(size: 14))
                        .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.6))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 20)

            Divider().padding(.horizontal, 16)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // Views section
                    SidebarSectionHeader("Views")

                    ForEach(CalendarViewMode.allCases, id: \.self) { mode in
                        SidebarViewRow(mode: mode)
                    }

                    Divider().padding(.horizontal, 16).padding(.vertical, 8)

                    // Calendars section
                    HStack {
                        SidebarSectionHeader("My Calendars")
                        Spacer()
                        Button {
                            appState.showingAddCalendar = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(appState.currentTheme.accentColor.color)
                        }
                        .padding(.trailing, 20)
                    }

                    ForEach($appState.calendars) { $cal in
                        SidebarCalendarRow(calendar: $cal)
                    }

                    Divider().padding(.horizontal, 16).padding(.vertical, 8)

                    // Theme
                    Button {
                        appState.showingThemeCustomizer = true
                        withAnimation { appState.showSidebar = false }
                    } label: {
                        Label("Themes & Appearance", systemImage: "paintpalette")
                            .font(.system(size: 15))
                            .foregroundStyle(appState.currentTheme.textColor.color)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }

                    // Sign out
                    Button {
                        withAnimation { appState.isLoggedIn = false }
                    } label: {
                        Label("Sign Out", systemImage: "arrow.right.square")
                            .font(.system(size: 15))
                            .foregroundStyle(.red.opacity(0.8))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }

                    Spacer(minLength: 40)
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        )
    }
}

struct SidebarSectionHeader: View {
    @EnvironmentObject var appState: AppState
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold))
            .tracking(1)
            .foregroundStyle(appState.currentTheme.textColor.color.opacity(0.4))
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
    }
}

struct SidebarViewRow: View {
    @EnvironmentObject var appState: AppState
    let mode: CalendarViewMode

    var icon: String {
        switch mode {
        case .year: return "calendar"
        case .month: return "calendar.badge.clock"
        case .week: return "7.square"
        case .threeDay: return "3.square"
        case .day: return "sun.max"
        case .schedule: return "list.bullet"
        }
    }

    var isActive: Bool { appState.viewMode == mode && appState.activeTab == 1 }

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.35)) {
                appState.viewMode = mode
                appState.activeTab = 1
                appState.showSidebar = false
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .frame(width: 22)
                    .foregroundStyle(isActive ? appState.currentTheme.accentColor.color : appState.currentTheme.textColor.color.opacity(0.6))
                Text(mode.rawValue)
                    .font(.system(size: 15, weight: isActive ? .semibold : .regular))
                    .foregroundStyle(appState.currentTheme.textColor.color)
                Spacer()
                if isActive {
                    Circle()
                        .fill(appState.currentTheme.accentColor.color)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                isActive ? appState.currentTheme.accentColor.color.opacity(0.08) : Color.clear
            )
        }
        .buttonStyle(.plain)
    }
}

struct SidebarCalendarRow: View {
    @EnvironmentObject var appState: AppState
    @Binding var calendar: CalendarCategory

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation { appState.toggleCalendar(calendar.id) }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(calendar.isEnabled ? calendar.color.color : Color.clear)
                        .frame(width: 20, height: 20)
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(calendar.color.color, lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                    if calendar.isEnabled {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }

            Image(systemName: calendar.icon)
                .font(.system(size: 13))
                .foregroundStyle(calendar.color.color)

            Text(calendar.name)
                .font(.system(size: 15))
                .foregroundStyle(appState.currentTheme.textColor.color)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 9)
    }
}
