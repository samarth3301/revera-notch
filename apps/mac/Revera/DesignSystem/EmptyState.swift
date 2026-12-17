import SwiftUI

struct EmptyState<Action: View>: View {
    let symbol: String
    let message: String
    @ViewBuilder var action: Action

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .accessibilityHidden(true)
            Text(message)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
            action
        }
        .foregroundStyle(Color.notchSecondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension EmptyState where Action == EmptyView {
    init(symbol: String, message: String) {
        self.init(symbol: symbol, message: message) { EmptyView() }
    }
}
