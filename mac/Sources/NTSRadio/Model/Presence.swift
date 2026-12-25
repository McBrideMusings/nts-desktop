/// Where the app shows itself: the menu bar, the Dock, or both. The raw values
/// are what the defaults store and the scripting dictionary spell.
enum Presence: String, CaseIterable {
    case menuBar = "menu-bar"
    case dock
    case both

    var label: String {
        switch self {
        case .menuBar: return "Menu bar"
        case .dock: return "Dock"
        case .both: return "Both"
        }
    }

    var showsDockIcon: Bool { self != .menuBar }
    var showsMenuBarIcon: Bool { self != .dock }
}
