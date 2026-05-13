//
//  BottomNavBar.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

struct BottomNavBar: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: 0) {
            BottomNavItem(label: "Your Schedule", icon: "list.bullet.rectangle", tab: 0)
            BottomNavItem(label: "Calendars", icon: "calendar", tab: 1)
            BottomNavItem(label: "Settings", icon: "gearshape", tab: 2)
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Rectangle().fill(appState.currentTheme.gridColor.color).frame(height: 0.5), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

struct BottomNavItem: View {
    @EnvironmentObject var appState: AppState
    let label: String
    let icon: String
    let tab: Int

    var isActive: Bool { appState.activeTab == tab }

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                appState.activeTab = tab
                if tab == 1 && appState.viewMode == .schedule {
                    appState.viewMode = .month
                }
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: isActive ? icon + ".fill" : icon)
                    .font(.system(size: 20))
                Text(label)
                    .font(.system(size: 9, weight: .medium))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(isActive ? appState.currentTheme.accentColor.color : appState.currentTheme.textColor.color.opacity(0.45))
        }
        .buttonStyle(.plain)
    }
}
