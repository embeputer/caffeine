// A browser that takes the screen away from another app — Figma, or a
// computer-use agent — used to join that workspace and resize it, or pull
// the user onto the browser's old workspace. For a few seconds after that
// handoff, new windows stay floating on the workspace already on screen.

import Foundation

final class AgentQuarantine {
    /// Apps that drive the Mac for an agent. A user alt-tab from one of
    /// these to a browser is treated the same as the agent opening it:
    /// the browser stays on the workspace already on screen.
    static let bundleIDs: Set<String> = [
        "com.todesktop.230313mzl4w4u92",
        "com.anthropic.claudefordesktop",
        "com.anthropic.claude",
        "com.openai.chat",
        "com.exafunction.windsurf",
        "com.google.antigravity",
    ]

    var isEnabled: () -> Bool = { true }
    var now: () -> Date = Date.init
    /// Long enough for a cold browser to create its first window.
    var hold: TimeInterval = 8

    private(set) var frontBundleID: String?
    private var armedUntil: Date?

    static func isAgent(_ bundleID: String?) -> Bool {
        guard let bundleID else { return false }
        if bundleIDs.contains(bundleID) { return true }
        return bundleID.hasPrefix("com.anthropic.")
    }

    /// `true` when this activation must not move the visible workspace.
    /// A browser taking over from Figma, or from an agent, stays on the
    /// workspace already on screen. Switching from one browser to another,
    /// or to any other app, still follows that app.
    @discardableResult
    func noteActivation(of bundleID: String?) -> Bool {
        let previous = frontBundleID
        frontBundleID = bundleID
        guard isEnabled() else { return false }
        let browserTookOver = previous != nil && BuiltinFloat.isBrowser(bundleID) && !BuiltinFloat.isBrowser(previous)
        if browserTookOver {
            armedUntil = now().addingTimeInterval(hold)
            return true
        }
        if !Self.isAgent(bundleID) {
            armedUntil = nil
        }
        return false
    }

    /// A browser process started while an agent app is in front. The
    /// activation that follows is the same handoff.
    func noteLaunch(of bundleID: String?) {
        guard isEnabled(), Self.isAgent(frontBundleID), BuiltinFloat.isBrowser(bundleID) else { return }
        armedUntil = now().addingTimeInterval(hold)
    }

    /// New windows discovered during a handoff stay out of the tile tree.
    func shouldQuarantine(bundleID: String?) -> Bool {
        guard isEnabled(), let until = armedUntil, now() < until else { return false }
        return !Self.isAgent(bundleID)
    }
}
