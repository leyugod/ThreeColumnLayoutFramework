import SwiftUI

// MARK: - Layout Delegate Protocol

/// Protocol for handling three-column layout events and customizations
public protocol ThreeColumnLayoutDelegate: AnyObject {
    /// Called when a column's visibility changes
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool)
    
    /// Called when a column is being resized
    func columnDidResize(column: ColumnType, newWidth: CGFloat)
    
    /// Called when the layout needs custom toolbar configuration
    func configureToolbar<NavigatorContent: View, CanvasContent: View, InspectorContent: View>(
        for layout: ThreeColumnLayoutView<NavigatorContent, CanvasContent, InspectorContent>
    )
    
    /// Called to determine if a column can be collapsed
    func canCollapseColumn(_ column: ColumnType) -> Bool
    
    /// Called to get the minimum width for a column dynamically
    func minimumWidth(for column: ColumnType) -> CGFloat?
}

// MARK: - Default Implementation

public extension ThreeColumnLayoutDelegate {
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool) {
        // Default implementation - do nothing
    }
    
    func columnDidResize(column: ColumnType, newWidth: CGFloat) {
        // Default implementation - do nothing
    }
    
    func configureToolbar<NavigatorContent: View, CanvasContent: View, InspectorContent: View>(
        for layout: ThreeColumnLayoutView<NavigatorContent, CanvasContent, InspectorContent>
    ) {
        // Default implementation - do nothing, use built-in toolbar
    }
    
    func canCollapseColumn(_ column: ColumnType) -> Bool {
        // Default implementation - allow collapsing based on configuration
        return true
    }
    
    func minimumWidth(for column: ColumnType) -> CGFloat? {
        // Default implementation - use configuration values
        return nil
    }
}

// MARK: - Column Type

/// Enumeration of column types in the three-column layout
public enum ColumnType: String, CaseIterable {
    case navigator = "navigator"
    case canvas = "canvas"
    case inspector = "inspector"
    
    public var displayName: String {
        switch self {
        case .navigator:
            return "Navigator"
        case .canvas:
            return "Canvas"
        case .inspector:
            return "Inspector"
        }
    }
}

// MARK: - Toolbar Item

/// Represents a toolbar item for the three-column layout
public struct CustomToolbarItem {
    public let placement: ToolbarItemPlacement
    public let content: AnyView
    
    public init<Content: View>(placement: ToolbarItemPlacement, @ViewBuilder content: () -> Content) {
        self.placement = placement
        self.content = AnyView(content())
    }
}