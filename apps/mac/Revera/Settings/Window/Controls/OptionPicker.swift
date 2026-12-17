import SwiftUI

struct OptionPicker<Option: SettingOption>: View where Option.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selection: Option

    init(_ title: String, selection: Binding<Option>) {
        self.title = title
        _selection = selection
    }

    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(Option.allCases) { Text($0.title).tag($0) }
        }
    }
}
