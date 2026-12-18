import SwiftUI

struct AccountCard: View {
    @EnvironmentObject var store: AccountStore
    let account: Account
    var compact = false
    var onSignIn: (Account) -> Void = { _ in }

    @State private var renaming = false
    @State private var newName = ""

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 6 : 10) {
            header
            content
        }
        .padding(compact ? 0 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if !compact { RoundedRectangle(cornerRadius: 12).fill(.background.secondary) }
        }
        .contextMenu {
            Button("Refresh") { Task { await store.refresh(account) } }
            Button("Rename…") { newName = account.name; renaming = true }
            if account.provider == .claude { Button("Sign in again…") { onSignIn(account) } }
            Divider()
            Button("Remove", role: .destructive) { store.remove(account) }
        }
        .alert("Rename account", isPresented: $renaming) {
            TextField("Name", text: $newName)
            Button("Save") { store.rename(account, to: newName) }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            ProviderBadge(provider: account.provider)
            Text(account.name).font(compact ? .callout.weight(.semibold) : .headline)
            if let plan = store.snapshot(account)?.plan {
                Text(plan).font(.caption2).padding(.horizontal, 5).padding(.vertical, 1)
                    .background(Capsule().fill(.quaternary))
            }
            Spacer()
            if case .loading = store.states[account.id] { ProgressView().controlSize(.small) }
        }
    }

    @ViewBuilder private var content: some View {
        switch store.states[account.id] {
        case .loaded(let s):
            windows(s)
        case .failed(let msg, let needsSignIn, let last):
            if let last { windows(last).opacity(0.5) }
            HStack {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
                Text(msg).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                Spacer()
                if needsSignIn && account.provider == .claude {
                    Button("Sign in") { onSignIn(account) }.controlSize(.small)
                }
            }
        case .loading, .none:
            Text("Loading…").font(.caption).foregroundStyle(.secondary)
        }
    }

    private func windows(_ s: UsageSnapshot) -> some View {
        VStack(alignment: .leading, spacing: compact ? 5 : 9) {
            // The menu shows only the main 5-hour + weekly windows.
            ForEach(compact ? Array(s.windows.prefix(2)) : s.windows) { w in
                UsageBar(window: w, compact: compact)
            }
            sessionEstimate
        }
    }

    @ViewBuilder private var sessionEstimate: some View {
        if let e = store.sessionEstimate(account) {
            VStack(alignment: .leading, spacing: 1) {
                Label(e.text, systemImage: "hourglass")
                    .font((compact ? Font.caption : .callout).weight(.semibold))
                if !compact { Text(e.detail).font(.caption2).foregroundStyle(.secondary) }
            }
            .help("Learned from how your weekly usage grows while you use 5-hour sessions on this account.")
        } else if !compact, store.snapshot(account)?.session != nil, store.snapshot(account)?.weekly != nil {
            Label("Session estimate: learning from your use…", systemImage: "hourglass")
                .font(.caption2).foregroundStyle(.secondary)
                .help("Appears once Headroom has seen about 15% of a 5-hour session being used.")
        }
    }
}
