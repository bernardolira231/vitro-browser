import SwiftUI

struct CommandBar: View {
    let onOpen: (URL) -> Void
    let onDismiss: () -> Void

    @State private var commandText = ""
    @FocusState private var isCommandBarFocused: Bool

    var body: some View {
        TextField("Search or enter address", text: $commandText)
            .textFieldStyle(.plain)
            .font(.title3)
            .focused($isCommandBarFocused)
            .onSubmit {
                if let url = URLResolver.resolve(commandText) {
                    onOpen(url)
                }
            }
            .onExitCommand {
                onDismiss()
            }
            .padding()
            .frame(width: 600)
            .glassEffect(in: .rect(cornerRadius: 16))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                isCommandBarFocused = true
            }
    }
}
