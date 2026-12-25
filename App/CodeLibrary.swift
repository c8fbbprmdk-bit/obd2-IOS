import SwiftUI

@MainActor
final class CodeLibrary: ObservableObject {
    @Published private(set) var savedCodes: [String]
    @Published private(set) var recentCodes: [String]

    private let defaults: UserDefaults
    private static let savedKey = "codewise.savedCodes"
    private static let recentKey = "codewise.recentCodes"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        savedCodes = defaults.stringArray(forKey: Self.savedKey) ?? []
        recentCodes = defaults.stringArray(forKey: Self.recentKey) ?? []
    }

    var saved: [DiagnosticCode] { savedCodes.compactMap { CodeCatalog.find($0) } }
    var recent: [DiagnosticCode] { recentCodes.compactMap { CodeCatalog.find($0) } }

    func isSaved(_ code: DiagnosticCode) -> Bool {
        savedCodes.contains(code.code)
    }

    func toggleSaved(_ code: DiagnosticCode) {
        if isSaved(code) {
            savedCodes.removeAll { $0 == code.code }
        } else {
            savedCodes.insert(code.code, at: 0)
        }
        defaults.set(savedCodes, forKey: Self.savedKey)
    }

    func recordViewed(_ code: DiagnosticCode) {
        recentCodes.removeAll { $0 == code.code }
        recentCodes.insert(code.code, at: 0)
        recentCodes = Array(recentCodes.prefix(8))
        defaults.set(recentCodes, forKey: Self.recentKey)
    }

    func clearRecent() {
        recentCodes = []
        defaults.removeObject(forKey: Self.recentKey)
    }
}
