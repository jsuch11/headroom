import SwiftUI

/// The Night tab: what the night shift would work on. Step 1 is read-only.
struct NightView: View {
    @EnvironmentObject var night: NightStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                content
            }
            .padding(20)
        }
        .task { await night.scanIfNeeded() }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "moon.stars.fill")
                .font(.title2)
                .foregroundStyle(Brand.lime)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Brand.cobalt))
            VStack(alignment: .leading, spacing: 4) {
                Text("Night shift")
                    .font(.system(.title2, design: .rounded).weight(.heavy))
                Text("Ideas you keep coming back to, found in your agent sessions, notes, TODO comments and issues. "
                     + "Tonight's work will be picked from this list. It is read on your Mac; nothing is sent to an AI to make it.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Button {
                    Task { await night.scan() }
                } label: {
                    Label(night.lastScan == nil ? "Scan" : "Scan again", systemImage: "arrow.clockwise")
                }
                .disabled(night.phase == .scanning)
                if let t = night.lastScan {
                    Text("Scanned \(t.formatted(date: .omitted, time: .shortened))")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch night.phase {
        case .scanning where night.ideas.isEmpty:
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text("Reading your sessions and notes… this can take a minute or two.").foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 40)
        case .engineMissing:
            message("This build of Headroom doesn't include the night-shift engine.",
                    detail: "Build it with ./scripts/build-app.sh after `git submodule update --init` (needs Rust), "
                          + "or install sleepytoken on your PATH.")
        case .failed(let m):
            message("Couldn't read your ideas.", detail: m)
        default:
            if night.ideas.isEmpty, night.lastScan != nil {
                message("No ideas found yet.",
                        detail: "Unchecked boxes, Idea: / TODO: lines and unfinished agent sessions show up here.")
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(Array(night.ideas.enumerated()), id: \.element.id) { rank, idea in
                        IdeaRow(rank: rank + 1, idea: idea)
                    }
                }
            }
        }
    }

    private func message(_ title: String, detail: String) -> some View {
        VStack(spacing: 6) {
            Text(title).font(.headline)
            Text(detail).font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}

private struct IdeaRow: View {
    let rank: Int
    let idea: Idea

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(rank)")
                .font(.system(.callout, design: .rounded).weight(.heavy).monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 22, alignment: .trailing)
            VStack(alignment: .leading, spacing: 6) {
                Text(idea.text)
                    .font(.callout)
                    .lineLimit(4)
                    .textSelection(.enabled)
                HStack(spacing: 6) {
                    ForEach(idea.sources, id: \.self) { s in
                        Text(s)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Capsule().fill(.quaternary))
                    }
                    if idea.mentions > 1 {
                        Text("\(idea.mentions) mentions").font(.caption2).foregroundStyle(.secondary)
                    }
                    if !idea.lastSeen.isEmpty {
                        Text("last seen \(idea.lastSeen)").font(.caption2).foregroundStyle(.secondary)
                    }
                    if let repo = idea.repo {
                        Text((repo as NSString).abbreviatingWithTildeInPath)
                            .font(.caption2.monospaced()).foregroundStyle(.secondary)
                            .lineLimit(1).truncationMode(.middle)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(.background.secondary))
        .help(idea.locations.joined(separator: "\n"))
    }
}
