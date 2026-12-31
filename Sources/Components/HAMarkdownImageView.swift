#if !os(watchOS)
import HAIconicKit
import SFSafeSymbols
import SwiftUI

/// A picture in Markdown: the frontend's `ha-markdown img`. It is as large as it is and no wider
/// than the text (`max-width: 100%`), and its alternative text while there is no picture to show.
struct HAMarkdownImageView: View {
    private enum Constants {
        static let backgroundVariable = "markdown-image-background-color"
        static let radiusVariable = "markdown-image-border-radius"
    }

    let image: HAMarkdownImage

    @Environment(\.haMarkdownImageLoader) private var loader
    @Environment(\.haRadii) private var radii
    @Environment(\.openURL) private var openURL
    /// What was fetched, with the address it was fetched from.
    @State private var loaded: (source: String, picture: UIImage?)?

    var body: some View {
        Group {
            if let picture {
                if let link = image.link.flatMap(URL.init(string:)) {
                    Button {
                        openURL(link)
                    } label: {
                        self.picture(picture)
                    }
                    .buttonStyle(.plain)
                } else {
                    self.picture(picture)
                }
            } else if loader != nil, loaded?.source != image.source {
                ProgressView()
            } else if !image.alt.isEmpty {
                Text(image.alt)
                    .haFont(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .task(id: image.source) {
            guard let loader, loader.cachedImage(at: image.source) == nil else {
                return
            }
            let picture = await loader.image(at: image.source)
            if !Task.isCancelled {
                loaded = (image.source, picture)
            }
        }
    }

    private var picture: UIImage? {
        if let loaded, loaded.source == image.source, let picture = loaded.picture {
            return picture
        }
        return loader?.cachedImage(at: image.source)
    }

    private func picture(_ picture: UIImage) -> some View {
        Image(uiImage: picture)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: picture.size.width)
            // Its height is its width's to say: with little room it is not squeezed flat.
            .fixedSize(horizontal: false, vertical: true)
            .background(Color(UIColor.haThemed(Constants.backgroundVariable, fallback: .clear)))
            .clipShape(RoundedRectangle(cornerRadius: radii(.zero, for: Constants.radiusVariable)))
            .accessibilityLabel(image.alt)
            .accessibilityHidden(image.alt.isEmpty)
    }
}

#Preview {
    VStack(alignment: .leading) {
        HAMarkdownImageView(image: HAMarkdownImage(source: "/local/house.png", alt: "The house"))
            .environment(\.haMarkdownImageLoader, HAMarkdownImageLoader { _ in
                UIImage(systemSymbol: .houseFill)
            })
        HAMarkdownImageView(image: HAMarkdownImage(source: "/local/house.png", alt: "No picture: its text"))
    }
    .padding()
}
#endif
