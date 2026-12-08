//
//  ContentView.swift
//  Vitro
//
//  Created by Bernardo Lira on 19/11/26.
//

import SwiftUI

struct ContentView: View {
    @State private var urlText = ""
    @State private var isSidebarVisible = false
    @State private var window: NSWindow?
    @State private var tabList = TabList()
    @State private var isCommandBarVisible = false

    /// The sidebar shows on hover, and stays put while there are no tabs to show.
    private var showsSidebar: Bool { isSidebarVisible || tabList.tabs.isEmpty }

    var body: some View {
        ZStack(alignment: .leading) {
            if tabList.tabs.isEmpty {
                BlurBackground()
            }
            // One WebView per tab, all alive at once. Inactive ones are hidden,
            // not removed, so switching tabs never reloads the page.
            ForEach(tabList.tabs) { tab in
                WebView(
                    url: Binding(
                        get: { tab.url },
                        set: { newURL in tabList.navigateTab(id: tab.id, to: newURL) }
                    ),
                    onTitleChange: { title in tabList.renameTab(id: tab.id, to: title) }
                )
                .opacity(tabList.activeTabID == tab.id ? 1 : 0)
                .allowsHitTesting(tabList.activeTabID == tab.id)
            }
            Color.clear
                .frame(width: 8)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .onHover { hovering in
                    if hovering {
                        isSidebarVisible = true
                    }
                }

            if showsSidebar {
                Sidebar(tabList: $tabList, urlText: $urlText)
                    .onHover { hovering in
                        if !hovering {
                            isSidebarVisible = false
                        }
                    }
                    .transition(.move(edge: .leading))
            }
            if isCommandBarVisible {
                CommandBar(
                    onOpen: { url in
                        tabList.openTab(url: url)
                        isCommandBarVisible = false
                    },
                    onDismiss: {
                        isCommandBarVisible = false
                    }
                )
            }
        }
        .ignoresSafeArea()
        .background(
            WindowAccessor { window in
                self.window = window
                setTrafficLightsHidden(!showsSidebar)
            }
        )
        .animation(.easeInOut(duration: 0.2), value: showsSidebar)
        .onChange(of: showsSidebar) {
            setTrafficLightsHidden(!showsSidebar)
        }
        .onChange(of: tabList.activeTab?.url) {
            if let activeTab = tabList.activeTab {
                urlText = activeTab.url.absoluteString
            }
        }
        .background {
            Button("New Tab") {
                isCommandBarVisible = true
            }
            .keyboardShortcut("t", modifiers: [.command])
            .opacity(0)
        }
    }

    private func setTrafficLightsHidden(_ hidden: Bool) {
        let types: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
        let buttons = types.compactMap { window?.standardWindowButton($0) }

        // Unhide before fading in, so the fade is visible.
        if !hidden {
            buttons.forEach { $0.isHidden = false }
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
            buttons.forEach { $0.animator().alphaValue = hidden ? 0 : 1 }
        } completionHandler: {
            // Transparent buttons are still clickable, so hide them for real
            // once faded out, unless the sidebar came back in the meantime.
            if hidden && !showsSidebar {
                buttons.forEach { $0.isHidden = true }
            }
        }
    }
}

#Preview {
    ContentView()
}
