#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// The end of a repair, and of a set up that stopped.
struct OutcomeHeaderSample: View {
    let outcome: HAOutcome

    var body: some View {
        switch outcome {
        case .success:
            HAOutcomeHeader("The issue is repaired!") {
                MaterialDesignIconsImage(icon: .toolsIcon, size: 60)
            } detail: {
                Text(verbatim: "Command Line")
            }
        case .stopped:
            HAOutcomeHeader("Aborted", outcome: .stopped) {
                MaterialDesignIconsImage(icon: .lightbulbIcon, size: 60)
            } detail: {
                Text(verbatim: "The bridge is already configured, and can only be set up once.")
            }
        }
    }
}

#Preview {
    OutcomeHeaderSample(outcome: .success)
}
#endif
