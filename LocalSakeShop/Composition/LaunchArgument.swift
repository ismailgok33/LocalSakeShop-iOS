/// Launch arguments the app recognizes, set by the UI-test target.
enum LaunchArgument {
    /// Forces the bundled (offline) data source so UI tests are deterministic and network-free.
    static let useBundledData = "--uitests"
}
