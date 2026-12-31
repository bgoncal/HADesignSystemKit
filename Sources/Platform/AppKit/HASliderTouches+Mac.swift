#if os(macOS)
import SwiftUI

/// The drags of a slider, laid over its track, for a pointer: a page is scrolled with a wheel or two
/// fingers on a Mac, so a drag is the slider's whichever way it goes.
struct HASliderTouches: View {
    /// Whether the slider goes up and down.
    var vertical = false
    var isDisabled = false
    /// Where the pointer is, in the track's coordinates, as it moves.
    let onMove: (CGPoint) -> Void
    /// Where the pointer let go, or clicked.
    let onRelease: (CGPoint) -> Void
    /// The drag was taken away: the slider goes back to where it was.
    let onCancel: () -> Void

    @GestureState private var isDragging = false
    @State private var isReleased = true

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isDragging) { _, isDragging, _ in isDragging = true }
                    .onChanged { value in
                        isReleased = false
                        onMove(value.location)
                    }
                    .onEnded { value in
                        isReleased = true
                        onRelease(value.location)
                    },
                including: isDisabled ? .none : .all
            )
            .onChange(of: isDragging) { isDragging in
                // Ended without a release, which `onEnded` would have said.
                if !isDragging, !isReleased {
                    isReleased = true
                    onCancel()
                }
            }
    }
}

#Preview {
    Color.haPrimary
        .frame(height: 40)
        .overlay {
            HASliderTouches(onMove: { _ in }, onRelease: { _ in }, onCancel: {})
        }
        .padding()
}
#endif
