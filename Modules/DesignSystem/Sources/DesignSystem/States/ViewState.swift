/// The state of an async screen: loading, loaded(value), empty, or error. Sake-agnostic — feature
/// ViewModels drive it. `loaded` and `empty` are distinct so a view can show a tailored empty surface
/// rather than an empty list.
public enum ViewState<Value: Sendable>: Sendable {
    case loading
    case loaded(Value)
    case empty
    case error(UserFacingError)
}

extension ViewState: Equatable where Value: Equatable {}
