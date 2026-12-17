import Foundation

/// One idea mined by the engine (`sleepytoken ideas --json`).
struct Idea: Decodable, Identifiable, Hashable {
    let id: Int
    let text: String
    let sources: [String]
    let locations: [String]
    let repo: String?
    let endedWith: String?
    let mentions: Int
    let lastSeen: String

    enum CodingKeys: String, CodingKey {
        case id, text, sources, locations, repo, mentions
        case endedWith = "ended_with"
        case lastSeen = "last_seen"
    }
}

enum EngineError: LocalizedError {
    case notFound
    case failed(Int32, String)
    case badOutput(String)

    var errorDescription: String? {
        switch self {
        case .notFound: "The night-shift engine isn't in this build of Headroom."
        case .failed(let code, let err): "The engine stopped (exit \(code)): \(err.suffix(300))"
        case .badOutput(let m): "Unexpected output from the engine: \(m)"
        }
    }
}

/// Runs the bundled sleepytoken engine (MIT, github.com/erkamyaman/sleepytoken).
enum Engine {
    /// Contents/Helpers/sleepytoken in the app bundle; for development, `sleepytoken` on the user's PATH.
    static var executable: URL? {
        let bundled = Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/sleepytoken")
        if FileManager.default.isExecutableFile(atPath: bundled.path) { return bundled }
        for dir in userPath.split(separator: ":") {
            let candidate = URL(fileURLWithPath: String(dir)).appendingPathComponent("sleepytoken")
            if FileManager.default.isExecutableFile(atPath: candidate.path) { return candidate }
        }
        return nil
    }

    /// Apps started from Finder get a bare PATH. The engine finds claude, codex, gh… on PATH,
    /// so take it from the user's login shell once.
    static let userPath: String = {
        let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: shell)
        p.arguments = ["-l", "-c", "printf %s \"$PATH\""]
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        p.standardInput = FileHandle.nullDevice
        var path = ""
        if (try? p.run()) != nil {
            let data = out.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            path = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let home = NSHomeDirectory()
        let extras = ["/opt/homebrew/bin", "/usr/local/bin", "\(home)/.cargo/bin", "\(home)/.local/bin",
                      "/usr/bin", "/bin", "/usr/sbin", "/sbin"]
        var parts = path.split(separator: ":").map(String.init)
        for e in extras where !parts.contains(e) { parts.append(e) }
        return parts.joined(separator: ":")
    }()

    /// The ranked ideas the night shift would pick from. Mining is local; this can take a few seconds.
    static func ideas(limit: Int = 40) async throws -> [Idea] {
        let data = try await run(["ideas", "--json", "--limit", String(limit)])
        do {
            return try JSONDecoder().decode([Idea].self, from: data)
        } catch {
            throw EngineError.badOutput(String(decoding: data.prefix(200), as: UTF8.self))
        }
    }

    /// Runs the engine with `args` and returns its standard output. The blocking reads happen on a
    /// dispatch queue, not on Swift's concurrency threads.
    static func run(_ args: [String]) async throws -> Data {
        guard let exe = executable else { throw EngineError.notFound }
        return try await withCheckedThrowingContinuation { cont in
            DispatchQueue.global(qos: .userInitiated).async {
                cont.resume(with: Result { try runBlocking(exe, args) })
            }
        }
    }

    private static func runBlocking(_ exe: URL, _ args: [String]) throws -> Data {
        let p = Process()
        p.executableURL = exe
        p.arguments = args
        var env = ProcessInfo.processInfo.environment
        env["PATH"] = userPath
        env["NO_COLOR"] = "1"
        p.environment = env
        p.standardInput = FileHandle.nullDevice
        let out = Pipe(), err = Pipe()
        p.standardOutput = out
        p.standardError = err
        try p.run()
        // Drain stderr concurrently so neither pipe can fill up and stall the engine.
        let errBox = DataBox()
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global().async {
            errBox.data = err.fileHandleForReading.readDataToEndOfFile()
            group.leave()
        }
        let outData = out.fileHandleForReading.readDataToEndOfFile()
        group.wait()
        p.waitUntilExit()
        guard p.terminationStatus == 0 else {
            // The engine prints its own errors ("✗ …") on stdout, so show both streams.
            let text = [errBox.data, outData]
                .map { String(decoding: $0, as: UTF8.self) }
                .joined(separator: "\n")
                .replacingOccurrences(of: "\u{1B}\\[[0-9;]*m", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            throw EngineError.failed(p.terminationStatus, text.isEmpty ? "no message" : text)
        }
        return outData
    }
}

/// Holds stderr while it is read on another queue; the DispatchGroup orders the write before the read.
private final class DataBox: @unchecked Sendable {
    var data = Data()
}
