import SwiftUI

struct AppearancePane: View {
    @Binding var appearance: AppSettings.Appearance
    let app: AppContext
    @State private var isPinned = false

    private typealias Limits = AppSettings.Limits

    var body: some View {
        Section {
            Toggle("Keep the notch open while I adjust", isOn: $isPinned)
                .onChange(of: isPinned) { _, isOn in app.notch.setPinned(isOn) }
        }
        .onDisappear { app.notch.setPinned(false) }
        Section("Color") {
            OptionPicker("Tint from", selection: $appearance.tint)
            ColorPicker("Accent color", selection: accent, supportsOpacity: false)
            OptionPicker("Background", selection: $appearance.backdrop)
        }
        Section {
            Toggle("Show the edge gauge", isOn: $appearance.edgeEnabled)
            if appearance.edgeEnabled {
                ValueSlider("Thickness", value: $appearance.edgeThickness, in: Limits.edgeThickness, step: 0.5, label: ValueSlider.points)
                Toggle("Glow", isOn: $appearance.edgeGlow)
            }
        } header: {
            Text("Edge gauge")
        } footer: {
            Text("The line along the bottom edge. It shows track progress, volume, brightness, battery and timers.")
        }
        Section("Shape") {
            ValueSlider("Open width", value: $appearance.openWidth, in: Limits.openWidth, step: 10, label: ValueSlider.points)
            ValueSlider("Open height", value: $appearance.openHeight, in: Limits.openHeight, step: 5, label: ValueSlider.points)
            ValueSlider("Open corners", value: $appearance.openCornerRadius, in: Limits.openCornerRadius, step: 1, label: ValueSlider.points)
            ValueSlider("Closed corners", value: $appearance.closedCornerRadius, in: Limits.closedCornerRadius, step: 1, label: ValueSlider.points)
            ValueSlider("Width on displays without a notch", value: $appearance.simulatedNotchWidth, in: Limits.simulatedNotchWidth, step: 5, label: ValueSlider.points)
        }
        Section("Feel") {
            OptionPicker("Font", selection: $appearance.fontDesign)
            OptionPicker("Motion", selection: $appearance.motion)
        }
    }

    private var accent: Binding<Color> {
        Binding(get: { Color(hex: appearance.accentHex) ?? .white }, set: { appearance.accentHex = $0.hex })
    }
}
