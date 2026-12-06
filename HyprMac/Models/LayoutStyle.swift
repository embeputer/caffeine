// How new windows join a workspace. Dwindle is the binary spiral.
// Columns is the scrollable-column layout: each new window is its own
// column to the right of the focused one, the way niri opens windows.

import Foundation

enum LayoutStyle: String, Codable, CaseIterable, Identifiable {
    case dwindle
    case columns

    var id: Self { self }

    var displayName: String {
        switch self {
        case .dwindle: return "Dwindle"
        case .columns: return "Columns"
        }
    }
}
