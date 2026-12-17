import SwiftUI

enum SettingsPane: String, CaseIterable, Identifiable {
    case general, appearance, layout, media, alerts, calendar, tools, advanced

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var symbol: String {
        switch self {
        case .general: "gearshape"
        case .appearance: "paintbrush"
        case .layout: "square.grid.2x2"
        case .media: "music.note"
        case .alerts: "speaker.wave.2"
        case .calendar: "calendar"
        case .tools: "timer"
        case .advanced: "curlybraces"
        }
    }
}

struct SettingsView: View {
    let app: AppContext
    @Environment(SettingsStore.self) private var settings
    @State private var pane: SettingsPane? = .general

    var body: some View {
        @Bindable var settings = settings
        NavigationSplitView {
            List(SettingsPane.allCases, selection: $pane) { pane in
                Label(pane.title, systemImage: pane.symbol)
            }
            .navigationSplitViewColumnWidth(180)
        } detail: {
            Form {
                if let error = settings.loadError {
                    Label(error, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.red)
                }
                switch pane ?? .general {
                case .general: GeneralPane(general: $settings.current.general)
                case .appearance: AppearancePane(appearance: $settings.current.appearance, app: app)
                case .layout: LayoutPane(layout: $settings.current.layout)
                case .media: MediaPane(media: $settings.current.media)
                case .alerts: AlertsPane(hud: $settings.current.hud)
                case .calendar: CalendarPane(preferences: $settings.current.calendar)
                case .tools: ToolsPane(shelf: $settings.current.shelf, timer: $settings.current.timer)
                case .advanced: AdvancedPane()
                }
            }
            .formStyle(.grouped)
            .navigationTitle((pane ?? .general).title)
        }
    }
}
