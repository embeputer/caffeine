// Windows that must not enter a tile. FaceTime, System Settings and a
// browser picture-in-picture window fight every resize: tiling one makes
// the app snap it back, and the next pass snaps it again.

import CoreGraphics
import Foundation

enum BuiltinFloat {
    enum Kind: Equatable {
        /// an app whose windows are tools, calls or settings, not documents
        case systemWindow
        /// a video pop-out. tiling it is what makes the window thrash
        case pictureInPicture
    }

    static let systemBundleIDs: Set<String> = [
        "com.apple.FaceTime",
        "com.apple.systempreferences",
        "com.apple.SystemSettings",
        "com.apple.Preferences",
        "com.apple.controlcenter",
        "com.apple.notificationcenterui",
        "com.apple.PIPAgent",
        "com.apple.screencaptureui",
    ]

    /// Browsers whose picture-in-picture window is a normal layer-0 window,
    /// so discovery would otherwise tile it.
    static let browserBundleIDs: Set<String> = [
        "com.apple.Safari",
        "com.apple.SafariTechnologyPreview",
        "com.google.Chrome",
        "com.google.Chrome.canary",
        "com.brave.Browser",
        "com.microsoft.edgemac",
        "org.mozilla.firefox",
        "org.mozilla.nightly",
        "company.thebrowser.Browser",
        "company.thebrowser.dia",
        "com.operasoftware.Opera",
        "com.vivaldi.Vivaldi",
        "org.chromium.Chromium",
        "com.microsoft.edgemac.Beta",
        "com.apple.mobilesafari",
    ]

    static func isBrowser(_ bundleID: String?) -> Bool {
        guard let bundleID else { return false }
        return browserBundleIDs.contains(bundleID)
    }

    static func isPictureInPicture(title: String?) -> Bool {
        guard let title else { return false }
        let folded = title.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
        return folded.contains("picture in picture") || folded.contains("picture-in-picture")
    }

    /// `title` is read only when the window is small or belongs to a browser.
    /// A full-size document never needs the accessibility title for this.
    static func kind(bundleID: String?, title: () -> String?, frame: CGRect?) -> Kind? {
        if let bundleID, systemBundleIDs.contains(bundleID) { return .systemWindow }
        let small = frame.map { rect in
            rect.width >= 40 && rect.height >= 40 && rect.width <= 960 && rect.height <= 640
        } ?? false
        guard small || isBrowser(bundleID) else { return nil }
        return isPictureInPicture(title: title()) ? .pictureInPicture : nil
    }
}
