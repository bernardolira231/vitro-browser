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

    var body: some View {
        ZStack(alignment: .leading) {
            // One WebView per tab, all alive at once. Inactive ones are hidden,
            // not removed, so switching tabs never reloads the page.
            ForEach(tabList.tabs) { tab in
                WebView(
                    url: Binding(
                        get: { tab.url },
                        set: { newURL in tabList.navigateTab(id: tab.id, to: newURL) }
                    )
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

            if isSidebarVisible {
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
                setTrafficLightsHidden(!isSidebarVisible)
            }
        )
        .animation(.easeInOut(duration: 0.2), value: isSidebarVisible)
        .onChange(of: isSidebarVisible) {
            setTrafficLightsHidden(!isSidebarVisible)
        }
        .onChange(of: tabList.activeTab?.url) {
            if let activeTab = tabList.activeTab {
                urlText = activeTab.url.absoluteString
            }
        }
        .onAppear {
            tabList.openTab(url: URL(string: "https://youtube.com")!)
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
            if hidden && !isSidebarVisible {
                buttons.forEach { $0.isHidden = true }
            }
        }
    }
}

#Preview {
    ContentView()
}
