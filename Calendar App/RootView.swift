//
//  Rootview.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/12/26.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            if appState.isLoggedIn {
                MainAppView()
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: appState.isLoggedIn)
    }
}

struct MainAppView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Main content
            VStack(spacing: 0) {
                // Content area
                ZStack {
                    switch appState.activeTab {
                    case 0:
                        ScheduleListView()
                    case 1:
                        CalendarContentView()
                    case 2:
                        SettingsView()
                    default:
                        CalendarContentView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Bottom navigation
                BottomNavBar()
            }
            .background(themeBackground)
            
            // Sidebar overlay
            if appState.showSidebar {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation(.spring()) { appState.showSidebar = false } }
                
                SidebarView()
                    .frame(width: 280)
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: appState.showSidebar)
        .sheet(isPresented: $appState.showingAddEvent) {
            EventCreationView()
        }
        .sheet(isPresented: $appState.showingThemeCustomizer) {
            ThemeCustomizerView()
        }
        .sheet(item: $appState.selectedEvent) { event in
            EventDetailView(event: event)
        }
    }
    
    @ViewBuilder
    var themeBackground: some View {
        switch appState.currentTheme.backgroundStyle {
        case .solidColor(let c):
            c.color.ignoresSafeArea()
        case .imageData(let data):
            if let img = UIImage(data: data) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.15))
            } else {
                Color.white.ignoresSafeArea()
            }
        }
    }
}

// CalendarContentView switches between calendar views
struct CalendarContentView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        switch appState.viewMode {
        case .year:
            YearView()
        case .month:
            MonthView()
        case .week:
            WeekView()
        case .threeDay:
            ThreeDayView()
        case .day:
            DayPlannerView()
        case .schedule:
            ScheduleListView()
        }
    }
}
