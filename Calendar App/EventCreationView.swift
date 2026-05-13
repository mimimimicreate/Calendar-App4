//
//  EventCreationView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/13/26.
//

import SwiftUI

struct EventCreationView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var isTask = false
    @State private var selectedDate: Date
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var isAllDay = false
    @State private var selectedCategoryID: UUID
    @State private var description = ""
    @State private var location = ""
    @State private var selectedReminders: [ReminderOption] = []
    @State private var checklist: [ChecklistItem] = []
    @State private var notes = ""
    @State private var newChecklistItem = ""
    @State private var showChecklist = false

    init() {
        let now = Date()
        _selectedDate = State(initialValue: AppState.sharedSelectedDate ?? now)
        _startTime = State(initialValue: now)
        _endTime = State(initialValue: Calendar.current.date(byAdding: .hour, value: 1, to: now) ?? now)
        _selectedCategoryID = State(initialValue: CalendarCategory.defaults.first?.id ?? UUID())
    }

    var body: some View {
        NavigationStack {
            Form {
                // Type toggle
                Section {
                    Picker("Type", selection: $isTask) {
                        Text("Event").tag(false)
                        Text("Task").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                // Title
                Section {
                    TextField(isTask ? "Task name" : "Event title", text: $title)
                        .font(.system(size: 17, weight: .medium))
                }

                // Date & Time
                Section("Date & Time") {
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                    Toggle("All Day", isOn: $isAllDay)
                    if !isAllDay {
                        DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                        DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                    }
                }

                // Calendar category
                Section("Calendar") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(appState.calendars) { cal in
                                Button {
                                    selectedCategoryID = cal.id
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: cal.icon)
                                            .font(.system(size: 12))
                                        Text(cal.name)
                                            .font(.system(size: 13, weight: .medium))
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(selectedCategoryID == cal.id ? cal.color.color : cal.color.color.opacity(0.12))
                                    )
                                    .foregroundStyle(selectedCategoryID == cal.id ? .white : cal.color.color)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Reminders
                Section("Reminders") {
                    ForEach(ReminderOption.allCases) { option in
                        Button {
                            if selectedReminders.contains(option) {
                                selectedReminders.removeAll { $0 == option }
                            } else {
                                selectedReminders.append(option)
                            }
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if selectedReminders.contains(option) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }

                // Description & Location
                Section("Details") {
                    TextField("Location", text: $location)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                // Notes
                Section("Notes") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }

                // Checklist
                Section {
                    Button {
                        withAnimation { showChecklist.toggle() }
                    } label: {
                        Label(showChecklist ? "Hide Checklist" : "Add Checklist", systemImage: "checklist")
                    }

                    if showChecklist {
                        ForEach($checklist) { $item in
                            HStack {
                                Button {
                                    item.isCompleted.toggle()
                                } label: {
                                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(item.isCompleted ? .blue : .gray)
                                }
                                TextField("Item", text: $item.title)
                                    .strikethrough(item.isCompleted)
                            }
                        }
                        .onDelete { checklist.remove(atOffsets: $0) }

                        HStack {
                            TextField("New item...", text: $newChecklistItem)
                            Button {
                                guard !newChecklistItem.isEmpty else { return }
                                checklist.append(ChecklistItem(title: newChecklistItem))
                                newChecklistItem = ""
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                } header: {
                    Text("Checklist")
                }
            }
            .navigationTitle(isTask ? "New Task" : "New Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEvent()
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    func saveEvent() {
        var date = selectedDate
        if !isAllDay {
            let cal = Calendar.current
            let timeComps = cal.dateComponents([.hour, .minute], from: startTime)
            date = cal.date(bySettingHour: timeComps.hour ?? 9, minute: timeComps.minute ?? 0, second: 0, of: selectedDate) ?? selectedDate
        }
        let event = CalendarEvent(
            title: title,
            date: date,
            endDate: isAllDay ? nil : endTime,
            isAllDay: isAllDay,
            categoryID: selectedCategoryID,
            description: description,
            location: location,
            reminders: selectedReminders,
            checklist: checklist,
            notes: notes,
            isTask: isTask
        )
        appState.addEvent(event)
    }
}

// Static helper to pass selectedDate into the init
extension AppState {
    static var sharedSelectedDate: Date? = nil
}
