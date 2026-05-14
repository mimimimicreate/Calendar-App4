//
//  SettingsView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/14/26.
//

import SwiftUI
import PhotosUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingAddCalendar = false
    @State private var editingCalendar: CalendarCategory? = nil
    @State private var showingDeleteConfirm: UUID? = nil

    var body: some View {
        NavigationStack {
            List {
                // Account section
                Section("Account") {
                    if let user = appState.currentUser {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(appState.currentTheme.accentColor.color.opacity(0.2))
                                    .frame(width: 52, height: 52)
                                Text(user.name.prefix(1).uppercased())
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(appState.currentTheme.accentColor.color)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(user.name)
                                    .font(.system(size: 16, weight: .semibold))
                                Text(user.email)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Appearance section
                Section("Appearance") {
                    Button {
                        appState.showingThemeCustomizer = true
                    } label: {
                        HStack {
                            Label("Themes & Colors", systemImage: "paintpalette.fill")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(appState.currentTheme.name)
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack {
                        Label("Current Theme", systemImage: "circle.lefthalf.filled")
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(AppTheme.presets, id: \.name) { theme in
                                Button {
                                    withAnimation { appState.currentTheme = theme }
                                } label: {
                                    Circle()
                                        .fill(theme.accentColor.color)
                                        .frame(width: 22, height: 22)
                                        .overlay(
                                            Circle().stroke(.white, lineWidth: appState.currentTheme.name == theme.name ? 2.5 : 0)
                                        )
                                        .shadow(color: .black.opacity(0.15), radius: 2)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                // Calendars section
                Section {
                    ForEach($appState.calendars) { $cal in
                        CalendarSettingsRow(calendar: $cal)
                    }
                    .onDelete { offsets in
                        offsets.forEach { appState.deleteCalendar(appState.calendars[$0].id) }
                    }

                    Button {
                        showingAddCalendar = true
                    } label: {
                        Label("Add Calendar", systemImage: "plus.circle.fill")
                            .foregroundStyle(appState.currentTheme.accentColor.color)
                    }
                } header: {
                    Text("My Calendars")
                } footer: {
                    Text("Swipe left on a calendar to delete it.")
                }

                // Default view section
                Section("Default View") {
                    Picker("Open app with", selection: $appState.viewMode) {
                        ForEach(CalendarViewMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // About
                Section("About") {
                    HStack {
                        Text("App")
                        Spacer()
                        Text("Chronicle")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }

                // Sign out
                Section {
                    Button(role: .destructive) {
                        withAnimation { appState.isLoggedIn = false }
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .fontWeight(.medium)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingAddCalendar) {
            AddCalendarSheet()
        }
    }
}

struct CalendarSettingsRow: View {
    @EnvironmentObject var appState: AppState
    @Binding var calendar: CalendarCategory
    @State private var showingEdit = false

    let iconOptions = ["person.fill","briefcase.fill","graduationcap.fill","sportscourt.fill","star.fill","heart.fill","house.fill","car.fill","airplane","music.note","book.fill","gamecontroller.fill"]
    let colorOptions: [Color] = [.blue, .purple, .pink, .red, .orange, .yellow, .green, .teal, .indigo, .brown, .gray, .cyan]

    var body: some View {
        HStack(spacing: 12) {
            // Color + toggle
            Button {
                withAnimation { appState.toggleCalendar(calendar.id) }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(calendar.isEnabled ? calendar.color.color : Color.clear)
                        .frame(width: 24, height: 24)
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(calendar.color.color, lineWidth: 1.5)
                        .frame(width: 24, height: 24)
                    if calendar.isEnabled {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            Image(systemName: calendar.icon)
                .foregroundStyle(calendar.color.color)
                .frame(width: 18)

            Text(calendar.name)
                .font(.system(size: 15))

            Spacer()

            Button {
                showingEdit = true
            } label: {
                Image(systemName: "pencil.circle")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showingEdit) {
            EditCalendarSheet(calendar: $calendar)
        }
    }
}

struct AddCalendarSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var selectedColor: Color = .blue
    @State private var selectedIcon = "calendar"

    let icons = ["person.fill","briefcase.fill","graduationcap.fill","sportscourt.fill","star.fill","heart.fill","house.fill","car.fill","airplane","music.note","book.fill","gamecontroller.fill","leaf.fill","camera.fill","flag.fill"]
    let colors: [Color] = [.blue, .purple, .pink, .red, .orange, .yellow, .green, .teal, .indigo, .cyan]

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Calendar name", text: $name)
                }
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(colors, id: \.self) { color in
                            Button {
                                selectedColor = color
                            } label: {
                                Circle()
                                    .fill(color)
                                    .frame(width: 36, height: 36)
                                    .overlay(Circle().stroke(.white, lineWidth: selectedColor == color ? 3 : 0))
                                    .shadow(color: .black.opacity(0.15), radius: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(icons, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(selectedIcon == icon ? selectedColor.opacity(0.2) : Color(.systemGray5))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: icon)
                                        .foregroundStyle(selectedIcon == icon ? selectedColor : .gray)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("New Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !name.isEmpty else { return }
                        let cal = CalendarCategory(name: name, color: CodableColor(selectedColor), icon: selectedIcon)
                        appState.addCalendar(cal)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

struct EditCalendarSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @Binding var calendar: CalendarCategory
    @State private var name: String
    @State private var selectedColor: Color
    @State private var selectedIcon: String

    let icons = ["person.fill","briefcase.fill","graduationcap.fill","sportscourt.fill","star.fill","heart.fill","house.fill","car.fill","airplane","music.note","book.fill","gamecontroller.fill","leaf.fill","camera.fill","flag.fill"]
    let colors: [Color] = [.blue, .purple, .pink, .red, .orange, .yellow, .green, .teal, .indigo, .cyan]

    init(calendar: Binding<CalendarCategory>) {
        self._calendar = calendar
        _name = State(initialValue: calendar.wrappedValue.name)
        _selectedColor = State(initialValue: calendar.wrappedValue.color.color)
        _selectedIcon = State(initialValue: calendar.wrappedValue.icon)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Calendar name", text: $name)
                }
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(colors, id: \.self) { color in
                            Button {
                                selectedColor = color
                            } label: {
                                Circle()
                                    .fill(color)
                                    .frame(width: 36, height: 36)
                                    .overlay(Circle().stroke(.white, lineWidth: selectedColor == color ? 3 : 0))
                                    .shadow(color: .black.opacity(0.15), radius: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(icons, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(selectedIcon == icon ? selectedColor.opacity(0.2) : Color(.systemGray5))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: icon)
                                        .foregroundStyle(selectedIcon == icon ? selectedColor : .gray)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("Edit Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        calendar.name = name
                        calendar.color = CodableColor(selectedColor)
                        calendar.icon = selectedIcon
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
