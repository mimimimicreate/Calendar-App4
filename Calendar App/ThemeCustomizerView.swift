//
//  ThemeCustomizerView.swift
//  Calendar App
//
//  Created by Rachel Mekala on 5/14/26.
//

import SwiftUI
import PhotosUI

struct ThemeCustomizerView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var selectedPreset: AppTheme
    @State private var primaryColor: Color
    @State private var accentColor: Color
    @State private var gridColor: Color
    @State private var textColor: Color
    @State private var monthTextColor: Color
    @State private var yearTextColor: Color
    @State private var backgroundColorPick: Color
    @State private var selectedFont: String
    @State private var photosItem: PhotosPickerItem? = nil
    @State private var bgImageData: Data? = nil
    @State private var useImage = false

    let fonts = ["Georgia", "Georgia-Italic", "Georgia-Bold", "Georgia-BoldItalic", "AvenirNext-Regular", "Helvetica Neue", "System"]

    init() {
        let t = AppState.shared?.currentTheme ?? .light
        _selectedPreset   = State(initialValue: t)
        _primaryColor     = State(initialValue: t.primaryColor.color)
        _accentColor      = State(initialValue: t.accentColor.color)
        _gridColor        = State(initialValue: t.gridColor.color)
        _textColor        = State(initialValue: t.textColor.color)
        _monthTextColor   = State(initialValue: t.monthTextColor.color)
        _yearTextColor    = State(initialValue: t.yearTextColor.color)
        _selectedFont     = State(initialValue: t.fontName)
        if case .solidColor(let c) = t.backgroundStyle {
            _backgroundColorPick = State(initialValue: c.color)
            _useImage = State(initialValue: false)
        } else {
            _backgroundColorPick = State(initialValue: .white)
            _useImage = State(initialValue: true)
        }
    }

    var previewTheme: AppTheme {
        AppTheme(
            name: "Custom",
            backgroundStyle: useImage && bgImageData != nil ? .imageData(bgImageData!) : .solidColor(CodableColor(backgroundColorPick)),
            primaryColor: CodableColor(primaryColor),
            accentColor: CodableColor(accentColor),
            gridColor: CodableColor(gridColor),
            textColor: CodableColor(textColor),
            monthTextColor: CodableColor(monthTextColor),
            yearTextColor: CodableColor(yearTextColor),
            fontName: selectedFont
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Live preview
                    ThemePreviewCard(theme: previewTheme)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Preset picker
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("Presets")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(AppTheme.presets, id: \.name) { preset in
                                    PresetThemeChip(preset: preset, isSelected: selectedPreset.name == preset.name) {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedPreset = preset
                                            applyPreset(preset)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }

                    // Background
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel("Background")
                        HStack(spacing: 12) {
                            Toggle("Use Photo", isOn: $useImage.animation())
                                .font(.system(size: 15))
                        }
                        .padding(.horizontal, 16)

                        if useImage {
                            PhotosPicker(selection: $photosItem, matching: .images) {
                                Label("Choose from Library", systemImage: "photo.on.rectangle")
                                    .font(.system(size: 15))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray5)))
                                    .foregroundStyle(.primary)
                            }
                            .padding(.horizontal, 16)
                            .onChange(of: photosItem) { _, item in
                                Task {
                                    if let data = try? await item?.loadTransferable(type: Data.self) {
                                        bgImageData = data
                                    }
                                }
                            }
                        } else {
                            ColorPickerRow(label: "Background Color", color: $backgroundColorPick)
                        }
                    }

                    // Colors
                    VStack(alignment: .leading, spacing: 4) {
                        SectionLabel("Colors")
                        VStack(spacing: 0) {
                            ColorPickerRow(label: "Accent / Buttons", color: $accentColor)
                            Divider().padding(.leading, 16)
                            ColorPickerRow(label: "Primary Highlights", color: $primaryColor)
                            Divider().padding(.leading, 16)
                            ColorPickerRow(label: "Month Title", color: $monthTextColor)
                            Divider().padding(.leading, 16)
                            ColorPickerRow(label: "Year / Subtitle", color: $yearTextColor)
                            Divider().padding(.leading, 16)
                            ColorPickerRow(label: "Body Text", color: $textColor)
                            Divider().padding(.leading, 16)
                            ColorPickerRow(label: "Grid Lines", color: $gridColor)
                        }
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground)))
                        .padding(.horizontal, 16)
                    }

                    // Font
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel("Font")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(fonts, id: \.self) { font in
                                    Button {
                                        selectedFont = font
                                    } label: {
                                        Text("Aa")
                                            .font(.custom(font == "System" ? "Georgia" : font, size: 18))
                                            .frame(width: 56, height: 44)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(selectedFont == font ? accentColor.opacity(0.15) : Color(.systemGray5))
                                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(selectedFont == font ? accentColor : Color.clear, lineWidth: 1.5))
                                            )
                                            .foregroundStyle(selectedFont == font ? accentColor : .primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        HStack {
                            Spacer()
                            Text("Selected: \(selectedFont)")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }

                    Spacer(minLength: 40)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Themes & Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.currentTheme = previewTheme
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    func applyPreset(_ preset: AppTheme) {
        primaryColor = preset.primaryColor.color
        accentColor = preset.accentColor.color
        gridColor = preset.gridColor.color
        textColor = preset.textColor.color
        monthTextColor = preset.monthTextColor.color
        yearTextColor = preset.yearTextColor.color
        selectedFont = preset.fontName
        if case .solidColor(let c) = preset.backgroundStyle {
            backgroundColorPick = c.color
            useImage = false
        }
    }
}

// MARK: - Theme Preview Card
struct ThemePreviewCard: View {
    let theme: AppTheme

    var body: some View {
        ZStack {
            // Background
            switch theme.backgroundStyle {
            case .solidColor(let c):
                RoundedRectangle(cornerRadius: 16).fill(c.color)
            case .imageData(let d):
                if let img = UIImage(data: d) {
                    Image(uiImage: img).resizable().scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }

            VStack(spacing: 6) {
                Text("May")
                    .font(.custom(theme.fontName, size: 22))
                    .fontWeight(.bold)
                    .foregroundStyle(theme.monthTextColor.color)
                Text("2026")
                    .font(.system(size: 12))
                    .foregroundStyle(theme.yearTextColor.color)

                // Mini grid preview
                HStack(spacing: 0) {
                    ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                        Text(d)
                            .font(.system(size: 8))
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(theme.textColor.color.opacity(0.5))
                    }
                }
                .padding(.horizontal, 12)

                HStack(spacing: 0) {
                    ForEach(Array(1...7), id: \.self) { d in
                        ZStack {
                            if d == 3 {
                                Circle().fill(theme.accentColor.color).frame(width: 22, height: 22)
                            }
                            Text("\(d)")
                                .font(.system(size: 10, weight: d == 3 ? .bold : .regular))
                                .foregroundStyle(d == 3 ? .white : theme.textColor.color)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 12)

                // Accent bar
                RoundedRectangle(cornerRadius: 4)
                    .fill(theme.accentColor.color)
                    .frame(height: 4)
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
            }
            .padding(.vertical, 16)
        }
        .frame(height: 160)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
    }
}

struct PresetThemeChip: View {
    let preset: AppTheme
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                HStack(spacing: 3) {
                    Circle().fill(preset.accentColor.color).frame(width: 14, height: 14)
                    Circle().fill(preset.primaryColor.color).frame(width: 14, height: 14)
                    Circle().fill(preset.monthTextColor.color).frame(width: 14, height: 14)
                }
                Text(preset.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isSelected ? preset.accentColor.color : .primary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? preset.accentColor.color.opacity(0.1) : Color(.systemGray5))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? preset.accentColor.color : Color.clear, lineWidth: 1.5))
            )
        }
        .buttonStyle(.plain)
    }
}

struct ColorPickerRow: View {
    let label: String
    @Binding var color: Color

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
            Spacer()
            ColorPicker("", selection: $color, supportsOpacity: false)
                .labelsHidden()
                .frame(width: 32, height: 32)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
    }
}

// MARK: - AppState shared reference for ThemeCustomizerView init
extension AppState {
    static weak var shared: AppState? = nil
}
