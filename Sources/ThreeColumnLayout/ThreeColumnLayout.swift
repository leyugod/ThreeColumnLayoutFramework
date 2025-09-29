import SwiftUI

// MARK: - Public API Entry Point

/// ThreeColumnLayout - A flexible and customizable three-column layout framework for macOS
///
/// This framework provides a reusable three-column layout solution that can be easily integrated
/// into any macOS SwiftUI application. It supports customizable columns, themes, and interactions.
///
/// ## Basic Usage
///
/// ```swift
/// import ThreeColumnLayout
///
/// struct ContentView: View {
///     var body: some View {
///         ThreeColumnLayoutView(
///             navigator: {
///                 NavigatorView()
///             },
///             canvas: {
///                 CanvasView()
///             },
///             inspector: {
///                 InspectorView()
///             }
///         )
///     }
/// }
/// ```
///
/// ## Advanced Configuration
///
/// ```swift
/// let configuration = ThreeColumnLayoutConfiguration(
///     navigatorColumn: .navigator,
///     canvasColumn: .canvas,
///     inspectorColumn: .inspector,
///     theme: .minimal,
///     showsToolbar: true
/// )
///
/// ThreeColumnLayoutView(configuration: configuration) {
///     // Navigator content
/// } canvas: {
///     // Canvas content
/// } inspector: {
///     // Inspector content
/// }
/// ```

// MARK: - Framework Version

public struct ThreeColumnLayoutFramework {
    public static let version = "1.0.0"
    public static let name = "ThreeColumnLayout"
    
    /// Returns framework information
    public static var info: String {
        return "\(name) v\(version) - A flexible three-column layout framework for macOS"
    }
}

// MARK: - Public Exports

// Re-export all public types for easy access
@_exported import SwiftUI

// MARK: - Convenience Type Aliases

/// Convenience typealias for the main layout view
public typealias ThreeColumnLayout<Navigator: View, Canvas: View, Inspector: View> = ThreeColumnLayoutView<Navigator, Canvas, Inspector>

/// Convenience typealias for column configuration
public typealias ColumnConfig = ColumnConfiguration

/// Convenience typealias for theme configuration
public typealias ThemeConfig = ThemeConfiguration

/// Convenience typealias for layout configuration
public typealias LayoutConfig = ThreeColumnLayoutConfiguration

/// Convenience typealias for visibility manager
public typealias VisibilityManager = ColumnVisibilityManager

// MARK: - Builder Pattern Support

/// Builder class for creating ThreeColumnLayoutConfiguration with a fluent API
public class ThreeColumnLayoutBuilder {
    private var navigatorColumn: ColumnConfiguration = .navigator
    private var canvasColumn: ColumnConfiguration = .canvas
    private var inspectorColumn: ColumnConfiguration = .inspector
    private var theme: ThemeConfiguration = .default
    private var showsToolbar: Bool = true
    private var animationDuration: Double = 0.3
    
    public init() {}
    
    @discardableResult
    public func navigator(_ config: ColumnConfiguration) -> Self {
        self.navigatorColumn = config
        return self
    }
    
    @discardableResult
    public func canvas(_ config: ColumnConfiguration) -> Self {
        self.canvasColumn = config
        return self
    }
    
    @discardableResult
    public func inspector(_ config: ColumnConfiguration) -> Self {
        self.inspectorColumn = config
        return self
    }
    
    @discardableResult
    public func theme(_ theme: ThemeConfiguration) -> Self {
        self.theme = theme
        return self
    }
    
    @discardableResult
    public func toolbar(_ shows: Bool) -> Self {
        self.showsToolbar = shows
        return self
    }
    
    @discardableResult
    public func animationDuration(_ duration: Double) -> Self {
        self.animationDuration = duration
        return self
    }
    
    public func build() -> ThreeColumnLayoutConfiguration {
        return ThreeColumnLayoutConfiguration(
            navigatorColumn: navigatorColumn,
            canvasColumn: canvasColumn,
            inspectorColumn: inspectorColumn,
            theme: theme,
            showsToolbar: showsToolbar,
            animationDuration: animationDuration
        )
    }
}

// MARK: - SwiftUI Environment Support

/// Environment key for accessing the column visibility manager
public struct ColumnVisibilityManagerKey: EnvironmentKey {
    public static let defaultValue: ColumnVisibilityManager = ColumnVisibilityManager()
}

public extension EnvironmentValues {
    var columnVisibilityManager: ColumnVisibilityManager {
        get { self[ColumnVisibilityManagerKey.self] }
        set { self[ColumnVisibilityManagerKey.self] = newValue }
    }
}

/// Environment key for accessing the layout configuration
public struct ThreeColumnLayoutConfigurationKey: EnvironmentKey {
    public static let defaultValue: ThreeColumnLayoutConfiguration = .default
}

public extension EnvironmentValues {
    var threeColumnLayoutConfiguration: ThreeColumnLayoutConfiguration {
        get { self[ThreeColumnLayoutConfigurationKey.self] }
        set { self[ThreeColumnLayoutConfigurationKey.self] = newValue }
    }
}

// MARK: - View Modifiers

public extension View {
    /// Applies three-column layout environment values
    func threeColumnLayoutEnvironment(
        configuration: ThreeColumnLayoutConfiguration = .default,
        visibilityManager: ColumnVisibilityManager = ColumnVisibilityManager()
    ) -> some View {
        self
            .environment(\.threeColumnLayoutConfiguration, configuration)
            .environment(\.columnVisibilityManager, visibilityManager)
    }
}

// MARK: - Debugging Support

#if DEBUG
public extension ThreeColumnLayoutFramework {
    /// Debug information for development
    static var debugInfo: String {
        return """
        \(info)
        
        Available Configurations:
        - ColumnConfiguration: .navigator, .canvas, .inspector
        - ThemeConfiguration: .default, .minimal
        - ThreeColumnLayoutConfiguration: .default
        
        Environment Keys:
        - columnVisibilityManager
        - threeColumnLayoutConfiguration
        """
    }
}
#endif