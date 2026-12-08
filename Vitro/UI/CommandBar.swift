import SwiftUI

/// Arc-style floating bar to open a new tab. Owns its own text and focus;
/// the parent only learns about the result through the closures.
struct CommandBar: View {
    let onOpen: (URL) -> Void
    let onDismiss: () -> Void

    @State private var commandText = ""
    @FocusState private var isCommandBarFocused: Bool

    var body: some View {
        ZStack {
            // Dims the page behind and closes the bar when clicked, like a modal.
            Color.black.opacity(0.2)
                .contentShape(Rectangle())
                .onTapGesture { onDismiss() }

            HStack(spacing: 14) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)
                TextField("Search or enter address", text: $commandText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 22))
                    .focused($isCommandBarFocused)
                    .onSubmit {
                        if let url = URLResolver.resolve(commandText) {
                            onOpen(url)
                        }
                    }
                    .onExitCommand { onDismiss() }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .frame(width: 640)
            .glassEffect(in: .rect(cornerRadius: 20))
            .shadow(color: .black.opacity(0.3), radius: 30, y: 12)
            // Sit a bit above the center, where the eye lands first.
            .offset(y: -80)
        }
        .onAppear { isCommandBarFocused = true }
    }
}
