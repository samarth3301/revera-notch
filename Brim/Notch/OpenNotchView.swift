import SwiftUI

struct OpenNotchView: View {
    @Bindable var model: NotchModel
    @Environment(SettingsStore.self) private var settings
    @Environment(BatteryMonitor.self) private var battery

    private var layout: AppSettings.Layout { settings.current.layout }

    var body: some View {
        VStack(spacing: 0) {
            header
            page
                .padding(.horizontal, 22)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .id(model.tab)
                .transition(.opacity)
        }
        .foregroundStyle(Color.notchPrimary)
        .animation(.easeOut(duration: 0.16), value: model.tab)
    }

    private var header: some View {
        HStack(spacing: 2) {
            if layout.tabs.count > 1 {
                ForEach(layout.tabs) { tab in
                    Button { model.tab = tab } label: {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(model.tab == tab ? Color.notchPrimary : Color.notchSecondary)
                    }
                    .buttonStyle(NotchButtonStyle(isSelected: model.tab == tab))
                    .accessibilityLabel(tab.title)
                    .accessibilityAddTraits(model.tab == tab ? .isSelected : [])
                    .help(tab.title)
                }
            }
            Spacer(minLength: model.metrics.size.width)
            if layout.showBattery, let state = battery.state {
                HStack(spacing: 4) {
                    Text("\(state.level)%").font(.system(size: 12, weight: .medium)).monospacedDigit()
                    Image(systemName: state.symbol).font(.system(size: 14))
                        .foregroundStyle(state.isPluggedIn ? Color.positive : Color.notchSecondary)
                }
                .foregroundStyle(Color.notchSecondary)
                .padding(.trailing, 6)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Battery \(state.level) percent\(state.isPluggedIn ? ", plugged in" : "")")
            }
            Button { model.app.showSettings() } label: {
                Image(systemName: "gearshape.fill").font(.system(size: 12)).foregroundStyle(Color.notchSecondary)
            }
            .buttonStyle(NotchButtonStyle())
            .accessibilityLabel("Settings")
            .help("Settings")
        }
        .padding(.horizontal, 14)
        .frame(height: model.metrics.size.height)
    }

    @ViewBuilder
    private var page: some View {
        switch model.tab {
        case .home: HomeView(isDropTargeted: model.isDropTargeted)
        case .shelf: ShelfView(isDropTargeted: model.isDropTargeted)
        case .timer: TimerView()
        case .mirror: MirrorView()
        }
    }
}

private struct HomeView: View {
    let isDropTargeted: Bool
    @Environment(SettingsStore.self) private var settings

    private var widgets: [HomeWidget] {
        settings.current.layout.homeWidgets.filter { $0 != .nowPlaying || settings.current.media.enabled }
    }

    var body: some View {
        if widgets.isEmpty {
            EmptyState(symbol: "square.grid.2x2", message: "Pick what goes here in Settings, under Layout")
        } else {
            HStack(spacing: 24) {
                ForEach(widgets) { widget in
                    content(of: widget).frame(minWidth: 0, maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }

    @ViewBuilder
    private func content(of widget: HomeWidget) -> some View {
        switch widget {
        case .nowPlaying: NowPlayingWidget()
        case .calendar: CalendarWidget()
        case .timer: TimerView()
        case .shelf: ShelfView(isDropTargeted: isDropTargeted)
        }
    }
}
