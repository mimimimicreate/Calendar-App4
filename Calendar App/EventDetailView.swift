//
//  EventDetailView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/14/26.
//

import SwiftUI

struct EventDetailView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State var event: CalendarEvent
    @State private var isEditing = false
    @State private var showDeleteConfirm = false

    var categoryColor: Color { appState.color(for: event.categoryID) }
    var categoryName: String { appState.calendar(for: event.categoryID)?.name ?? "Calendar" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // Color header banner
                    ZStack(alignment: .bottomLeading) {
                        categoryColor.opacity(0.15)
                            .frame(height: 100)

                        VStack(alignment: .leading, spacing: 4) {
                            if event.isTask {
                                Label("Task", systemImage: "checkmark.circle")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(categoryColor)
                            }
                            Text(event.title)
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(.primary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    }

                    VStack(alignment: .leading, spacing: 0) {

                        // Date & Time
                        DetailRow(icon: "calendar", color: categoryColor) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                                    .font(.system(size: 15))
                                if !event.isAllDay, let end = event.endDate {
                                    Text("\(event.date.formatted(.dateTime.hour().minute())) – \(end.formatted(.dateTime.hour().minute()))")
                                        .font(.system(size: 13))
                                        .foregroundStyle(.secondary)
                                } else if event.isAllDay {
                                    Text("All Day")
                                        .font(.system(size: 13))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        Divider().padding(.leading, 56)

                        // Calendar
                        DetailRow(icon: appState.calendar(for: event.categoryID)?.icon ?? "calendar", color: categoryColor) {
                            Text(categoryName)
                                .font(.system(size: 15))
                        }

                        // Location
                        if !event.location.isEmpty {
                            Divider().padding(.leading, 56)
                            DetailRow(icon: "mappin.circle", color: categoryColor) {
                                Text(event.location)
                                    .font(.system(size: 15))
                            }
                        }

                        // Reminders
                        if !event.reminders.isEmpty {
                            Divider().padding(.leading, 56)
                            DetailRow(icon: "bell", color: categoryColor) {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(event.reminders) { reminder in
                                        Text(reminder.rawValue)
                                            .font(.system(size: 14))
                                    }
                                }
                            }
                        }

                        // Description
                        if !event.description.isEmpty {
                            Divider().padding(.leading, 56)
                            DetailRow(icon: "text.alignleft", color: categoryColor) {
                                Text(event.description)
                                    .font(.system(size: 15))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        // Notes
                        if !event.notes.isEmpty {
                            Divider().padding(.leading, 56)
                            DetailRow(icon: "note.text", color: categoryColor) {
                                Text(event.notes)
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        // Checklist
                        if !event.checklist.isEmpty {
                            Divider().padding(.leading, 56)
                            DetailRow(icon: "checklist", color: categoryColor) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Checklist")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                    ForEach($event.checklist) { $item in
                                        HStack(spacing: 10) {
                                            Button {
                                                item.isCompleted.toggle()
                                                appState.updateEvent(event)
                                            } label: {
                                                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                                    .font(.system(size: 18))
                                                    .foregroundStyle(item.isCompleted ? categoryColor : Color(.systemGray3))
                                            }
                                            Text(item.title)
                                                .font(.system(size: 15))
                                                .strikethrough(item.isCompleted)
                                                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                                        }
                                    }

                                    // Progress bar
                                    let completed = event.checklist.filter { $0.isCompleted }.count
                                    let total = event.checklist.count
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("\(completed) of \(total) completed")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                        GeometryReader { geo in
                                            ZStack(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 3).fill(Color(.systemGray5)).frame(height: 6)
                                                RoundedRectangle(cornerRadius: 3).fill(categoryColor)
                                                    .frame(width: total > 0 ? geo.size.width * CGFloat(completed) / CGFloat(total) : 0, height: 6)
                                            }
                                        }
                                        .frame(height: 6)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }

                        // Complete toggle for tasks
                        if event.isTask {
                            Divider().padding(.leading, 56)
                            Button {
                                event.isCompleted.toggle()
                                appState.updateEvent(event)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 22))
                                        .foregroundStyle(event.isCompleted ? categoryColor : Color(.systemGray3))
                                    Text(event.isCompleted ? "Mark as Incomplete" : "Mark as Complete")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(event.isCompleted ? categoryColor : .primary)
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                    // Delete button
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        HStack {
                            Spacer()
                            Label("Delete Event", systemImage: "trash")
                                .font(.system(size: 15, weight: .medium))
                            Spacer()
                        }
                        .frame(height: 50)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.red.opacity(0.08)))
                        .foregroundStyle(.red)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { isEditing = true }
                }
            }
            .confirmationDialog("Delete this event?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    appState.deleteEvent(event)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

struct DetailRow<Content: View>: View {
    let icon: String
    let color: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(color)
            }
            .padding(.leading, 20)

            content()
                .padding(.vertical, 10)
                .padding(.trailing, 20)

            Spacer()
        }
        .padding(.vertical, 4)
    }
}
