import SwiftUI

// MARK: - Column Configuration

/// Configuration for individual columns in the three-column layout
public struct ColumnConfiguration {
    public let minWidth: CGFloat
    public let maxWidth: CGFloat?
    public let defaultWidth: CGFloat
    public let isResizable: Bool
    public let isCollapsible: Bool
    
    public init(
        minWidth: CGFloat = 200,
        maxWidth: CGFloat? = nil,
        defaultWidth: CGFloat = 250,
        isResizable: Bool = true,
        isCollapsible: Bool = true
    ) {
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.defaultWidth = defaultWidth
        self.isResizable = isResizable
        self.isCollapsible = isCollapsible
    }
    
    // Predefined configurations
    public static let navigator = ColumnConfiguration(
        minWidth: 180,
        maxWidth: 400,
        defaultWidth: 250,
        isResizable: true,
        isCollapsible: true
    )
    
    public static let inspector = ColumnConfiguration(
        minWidth: 200,
        maxWidth: 500,
        defaultWidth: 300,
        isResizable: true,
        isCollapsible: true
    )
    
    public static let canvas = ColumnConfiguration(
        minWidth: 300,
        maxWidth: nil,
        defaultWidth: 600,
        isResizable: true,
        isCollapsible: false
    )
}

// MARK: - Theme Configuration

/// Theme configuration for the three-column layout
public struct ThemeConfiguration {
    public let backgroundColor: Color
    public let dividerColor: Color
    public let toolbarBackgroundColor: Color
    public let cornerRadius: CGFloat
    public let dividerWidth: CGFloat
    
    public init(
        backgroundColor: Color = Color(NSColor.controlBackgroundColor),
        dividerColor: Color = Color(NSColor.separatorColor),
        toolbarBackgroundColor: Color = Color(NSColor.windowBackgroundColor),
        cornerRadius: CGFloat = 8,
        dividerWidth: CGFloat = 1
    ) {
        self.backgroundColor = backgroundColor
        self.dividerColor = dividerColor
        self.toolbarBackgroundColor = toolbarBackgroundColor
        self.cornerRadius = cornerRadius
        self.dividerWidth = dividerWidth
    }
    
    // Predefined themes
    public static let `default` = ThemeConfiguration()
    
    public static let minimal = ThemeConfiguration(
        backgroundColor: Color.clear,
        dividerColor: Color.gray.opacity(0.3),
        toolbarBackgroundColor: Color.clear,
        cornerRadius: 0,
        dividerWidth: 0.5
    )
}

// MARK: - Layout Configuration

/// Main configuration for the three-column layout
public struct ThreeColumnLayoutConfiguration {
    public let navigatorColumn: ColumnConfiguration
    public let canvasColumn: ColumnConfiguration
    public let inspectorColumn: ColumnConfiguration
    public let theme: ThemeConfiguration
    public let showsToolbar: Bool
    public let animationDuration: Double
    
    public init(
        navigatorColumn: ColumnConfiguration = .navigator,
        canvasColumn: ColumnConfiguration = .canvas,
        inspectorColumn: ColumnConfiguration = .inspector,
        theme: ThemeConfiguration = .default,
        showsToolbar: Bool = true,
        animationDuration: Double = 0.3
    ) {
        self.navigatorColumn = navigatorColumn
        self.canvasColumn = canvasColumn
        self.inspectorColumn = inspectorColumn
        self.theme = theme
        self.showsToolbar = showsToolbar
        self.animationDuration = animationDuration
    }
    
    public static let `default` = ThreeColumnLayoutConfiguration()
}

// MARK: - Column Visibility

/// Manages the visibility state of columns
public class ColumnVisibilityManager: ObservableObject {
    @Published public var isNavigatorVisible: Bool
    @Published public var isInspectorVisible: Bool
    
    public init(
        isNavigatorVisible: Bool = true,
        isInspectorVisible: Bool = true
    ) {
        self.isNavigatorVisible = isNavigatorVisible
        self.isInspectorVisible = isInspectorVisible
    }
    
    public func toggleNavigator() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isNavigatorVisible.toggle()
        }
    }
    
    public func toggleInspector() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isInspectorVisible.toggle()
        }
    }
    
    public func showAll() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isNavigatorVisible = true
            isInspectorVisible = true
        }
    }
    
    public func hideAll() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isNavigatorVisible = false
            isInspectorVisible = false
        }
    }
}