import SwiftUI

@main
struct QuidApp: App {
    var body: some Scene {
        // `Window` is a single window. `WindowGroup` would let the user open several.
        Window(Self.name, id: "main") {
            ContentView()
        }
    }

    /// "Quid" or "Quid Beta", read from the running app's Info.plist.
    private static var name: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Quid"
    }
}
