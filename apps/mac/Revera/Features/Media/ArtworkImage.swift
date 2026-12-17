import SwiftUI

struct ArtworkImage: View {
    let image: NSImage?

    var body: some View {
        Color.notchFill
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image {
                    Image(nsImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "music.note").foregroundStyle(Color.notchSecondary)
                }
            }
            .clipped()
    }
}
