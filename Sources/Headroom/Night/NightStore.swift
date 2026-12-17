import Foundation

/// State of the Night tab. Step 1: the ranked ideas, read-only.
@MainActor
final class NightStore: ObservableObject {
    enum Phase: Equatable {
        case idle, scanning, failed(String), engineMissing
    }

    @Published private(set) var ideas: [Idea] = []
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var lastScan: Date?

    /// Scans once per launch; later visits to the tab reuse the list until "Scan again".
    func scanIfNeeded() async {
        guard lastScan == nil, phase != .scanning else { return }
        await scan()
    }

    func scan() async {
        guard phase != .scanning else { return }
        phase = .scanning
        do {
            ideas = try await Engine.ideas()
            lastScan = .now
            phase = .idle
        } catch EngineError.notFound {
            phase = .engineMissing
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }
}
