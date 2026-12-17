import SwiftUI

struct OverviewView: View {
    @EnvironmentObject var store: AccountStore
    @State private var sheet: SheetMode?
    @State private var tab: Tab = .limits

    enum Tab: String, CaseIterable, Identifiable {
        case limits = "Limits", night = "Night"
        var id: String { rawValue }
    }

    enum SheetMode: Identifiable {
        case add, signIn(Account)
        var id: String {
            switch self { case .add: "add"; case .signIn(let a): a.id.uuidString }
        }
    }

    var body: some View {
        Group {
            switch tab {
            case .limits: limits
            case .night: NightView()
            }
        }
        .frame(minWidth: 380, minHeight: 300)
        .toolbar {
            ToolbarItem(placement: .navigation) { Wordmark(size: 20) }
            ToolbarItem(placement: .principal) {
                Picker("View", selection: $tab) {
                    ForEach(Tab.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            accountToolbar
        }
        .sheet(item: $sheet) { mode in
            switch mode {
            case .add: AddAccountView()
            case .signIn(let a): AddAccountView(reauth: a)
            }
        }
    }

    private var limits: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if store.accounts.isEmpty {
                    emptyState
                } else {
                    RecommendationView()
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 14)], spacing: 14) {
                        ForEach(store.accounts) { a in
                            AccountCard(account: a) { sheet = .signIn($0) }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    @ToolbarContentBuilder
    private var accountToolbar: some ToolbarContent {
        ToolbarItem {
            if let t = store.lastRefresh {
                Text("Updated \(t.formatted(date: .omitted, time: .shortened))")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        ToolbarItem {
            Button { Task { await store.refreshAll() } } label: { Image(systemName: "arrow.clockwise") }
                .keyboardShortcut("r")
                .help("Refresh (⌘R)")
        }
        ToolbarItem {
            Button { sheet = .add } label: { Image(systemName: "plus") }
                .keyboardShortcut("n")
                .help("Add account (⌘N)")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            LogoMark(size: 72)
            Text("Know which AI has room left").font(.system(.title2, design: .rounded).weight(.heavy))
            Text("Add your Claude and ChatGPT accounts to see every limit in one place.")
                .foregroundStyle(.secondary)
            Button("Add account") { sheet = .add }.buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}
