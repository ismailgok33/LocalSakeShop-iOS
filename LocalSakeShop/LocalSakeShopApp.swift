import Foundation
import SwiftUI

/// App entry point. Builds the composition root once (the only place the dependency graph is
/// assembled — CLAUDE.md rule 6) and hosts the root navigation view.
@main
struct LocalSakeShopApp: App {
    private let composition = CompositionRoot(
        forceBundledData: ProcessInfo.processInfo.arguments.contains(LaunchArgument.useBundledData)
    )

    var body: some Scene {
        WindowGroup {
            RootView(composition: composition)
        }
    }
}
