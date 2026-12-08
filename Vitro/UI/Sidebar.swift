import SwiftUI

/// Glass sidebar with the URL field and the list of tabs.
/// It edits state owned by ContentView, so it receives bindings instead of copies.
struct Sidebar: View {
    @Binding var tabList: TabList
    @Binding var urlText: String

    // macOS focuses the first text field on launch; we want ⌘T to be the way in.
    @FocusState private var isURLFieldFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            // Drag area where the hidden title bar used to be.
            Color.clear
                .frame(height: 28)
                .contentShape(Rectangle())
                .gesture(WindowDragGesture())
            TextField("Search or enter URL", text: $urlText)
                .focused($isURLFieldFocused)
                .onSubmit {
                    if let url = URLResolver.resolve(urlText) {
                        tabList.navigateActiveTab(to: url)
                    }
                }
                .padding(.bottom, 12)
            Divider()
                .padding(.bottom, 8)
            ForEach(tabList.tabs) { tab in
                TabRow(
                    tab: tab, isActive: tabList.activeTabID == tab.id,
                    onClose: { tabList.closeTab(id: tab.id) }
                )
                .onTapGesture {
                    tabList.activateTab(id: tab.id)
                }
            }
            Spacer()
        }
        .padding()
        .frame(width: 260)
        .glassEffect(in: .rect(cornerRadius: 16))
        .task {
            // AppKit hands out the initial focus after the view appears,
            // so give it up on the next run loop turn.
            isURLFieldFocused = false
        }
    }
}

/// One tab in the sidebar list. Purely presentational: it only shows what it is given.
private struct TabRow: View {
    let tab: Tab
    let isActive: Bool
    let onClose: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack {
            Image(systemName: "globe")
            Text(tab.title)
            Spacer()
            if isHovering {
                Button {
                    onClose()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isActive ? Color.primary.opacity(0.1) : Color.clear)
        )
        .contentShape(Rectangle())
        .onHover { hovering in
            isHovering = hovering
        }
    }
}
