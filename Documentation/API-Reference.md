# ThreeColumnLayout API Reference

## Overview

ThreeColumnLayout是一个专为macOS设计的SwiftUI三列布局框架，提供了灵活、可定制的三列布局解决方案。

## Core Components

### ThreeColumnLayoutView

主要的布局容器组件，支持泛型内容视图。

```swift
public struct ThreeColumnLayoutView<NavigatorContent: View, CanvasContent: View, InspectorContent: View>: View
```

#### Initializers

```swift
public init(
    configuration: ThreeColumnLayoutConfiguration = .default,
    visibilityManager: ColumnVisibilityManager = ColumnVisibilityManager(),
    @ViewBuilder navigator: () -> NavigatorContent,
    @ViewBuilder canvas: () -> CanvasContent,
    @ViewBuilder inspector: () -> InspectorContent
)
```

**Parameters:**
- `configuration`: 布局配置选项
- `visibilityManager`: 列可见性管理器
- `navigator`: 导航列内容构建器
- `canvas`: 画布列内容构建器
- `inspector`: 检查器列内容构建器

#### Properties

```swift
@ObservedObject public var visibilityManager: ColumnVisibilityManager
public weak var delegate: ThreeColumnLayoutDelegate?
```

### ColumnConfiguration

列配置结构体，定义单个列的行为和外观。

```swift
public struct ColumnConfiguration {
    public let minWidth: CGFloat
    public let maxWidth: CGFloat?
    public let defaultWidth: CGFloat
    public let isResizable: Bool
    public let isCollapsible: Bool
}
```

#### Initializer

```swift
public init(
    minWidth: CGFloat = 200,
    maxWidth: CGFloat? = nil,
    defaultWidth: CGFloat = 250,
    isResizable: Bool = true,
    isCollapsible: Bool = true
)
```

#### Predefined Configurations

```swift
public static let navigator: ColumnConfiguration
public static let canvas: ColumnConfiguration
public static let inspector: ColumnConfiguration
```

### ThemeConfiguration

主题配置结构体，定义布局的视觉外观。

```swift
public struct ThemeConfiguration {
    public let backgroundColor: Color
    public let dividerColor: Color
    public let toolbarBackgroundColor: Color
    public let cornerRadius: CGFloat
    public let dividerWidth: CGFloat
}
```

#### Initializer

```swift
public init(
    backgroundColor: Color = Color(NSColor.controlBackgroundColor),
    dividerColor: Color = Color(NSColor.separatorColor),
    toolbarBackgroundColor: Color = Color(NSColor.windowBackgroundColor),
    cornerRadius: CGFloat = 8,
    dividerWidth: CGFloat = 1
)
```

#### Predefined Themes

```swift
public static let `default`: ThemeConfiguration
public static let minimal: ThemeConfiguration
```

### ThreeColumnLayoutConfiguration

主配置结构体，组合所有配置选项。

```swift
public struct ThreeColumnLayoutConfiguration {
    public let navigatorColumn: ColumnConfiguration
    public let canvasColumn: ColumnConfiguration
    public let inspectorColumn: ColumnConfiguration
    public let theme: ThemeConfiguration
    public let showsToolbar: Bool
    public let animationDuration: Double
}
```

#### Initializer

```swift
public init(
    navigatorColumn: ColumnConfiguration = .navigator,
    canvasColumn: ColumnConfiguration = .canvas,
    inspectorColumn: ColumnConfiguration = .inspector,
    theme: ThemeConfiguration = .default,
    showsToolbar: Bool = true,
    animationDuration: Double = 0.3
)
```

### ColumnVisibilityManager

列可见性管理器，控制列的显示和隐藏。

```swift
public class ColumnVisibilityManager: ObservableObject {
    @Published public var isNavigatorVisible: Bool
    @Published public var isInspectorVisible: Bool
}
```

#### Methods

```swift
public func toggleNavigator()
public func toggleInspector()
public func showAll()
public func hideAll()
```

### ThreeColumnLayoutDelegate

委托协议，用于自定义布局行为。

```swift
public protocol ThreeColumnLayoutDelegate: AnyObject {
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool)
    func columnDidResize(column: ColumnType, newWidth: CGFloat)
    func configureToolbar<NavigatorContent: View, CanvasContent: View, InspectorContent: View>(
        for layout: ThreeColumnLayoutView<NavigatorContent, CanvasContent, InspectorContent>
    )
    func canCollapseColumn(_ column: ColumnType) -> Bool
    func minimumWidth(for column: ColumnType) -> CGFloat?
}
```

所有方法都有默认实现，可选择性重写。

### ColumnType

列类型枚举。

```swift
public enum ColumnType: String, CaseIterable {
    case navigator = "navigator"
    case canvas = "canvas"
    case inspector = "inspector"
    
    public var displayName: String { get }
}
```

## Builder Pattern Support

### ThreeColumnLayoutBuilder

流式API构建器，用于创建配置。

```swift
public class ThreeColumnLayoutBuilder {
    public func navigator(_ config: ColumnConfiguration) -> Self
    public func canvas(_ config: ColumnConfiguration) -> Self
    public func inspector(_ config: ColumnConfiguration) -> Self
    public func theme(_ theme: ThemeConfiguration) -> Self
    public func toolbar(_ shows: Bool) -> Self
    public func animationDuration(_ duration: Double) -> Self
    public func build() -> ThreeColumnLayoutConfiguration
}
```

#### Usage Example

```swift
let configuration = ThreeColumnLayoutBuilder()
    .navigator(.navigator)
    .canvas(.canvas)
    .inspector(.inspector)
    .theme(.minimal)
    .toolbar(true)
    .animationDuration(0.25)
    .build()
```

## Environment Support

### Environment Keys

```swift
public struct ColumnVisibilityManagerKey: EnvironmentKey
public struct ThreeColumnLayoutConfigurationKey: EnvironmentKey
```

### Environment Values

```swift
public extension EnvironmentValues {
    var columnVisibilityManager: ColumnVisibilityManager { get set }
    var threeColumnLayoutConfiguration: ThreeColumnLayoutConfiguration { get set }
}
```

### View Modifiers

```swift
public extension View {
    func threeColumnLayoutEnvironment(
        configuration: ThreeColumnLayoutConfiguration = .default,
        visibilityManager: ColumnVisibilityManager = ColumnVisibilityManager()
    ) -> some View
}
```

## Type Aliases

为了简化使用，框架提供了以下类型别名：

```swift
public typealias ThreeColumnLayout<Navigator: View, Canvas: View, Inspector: View> = ThreeColumnLayoutView<Navigator, Canvas, Inspector>
public typealias ColumnConfig = ColumnConfiguration
public typealias ThemeConfig = ThemeConfiguration
public typealias LayoutConfig = ThreeColumnLayoutConfiguration
public typealias VisibilityManager = ColumnVisibilityManager
```

## Framework Information

```swift
public struct ThreeColumnLayoutFramework {
    public static let version: String
    public static let name: String
    public static var info: String { get }
}
```

## Usage Examples

### Basic Usage

```swift
import ThreeColumnLayout

struct ContentView: View {
    var body: some View {
        ThreeColumnLayoutView(
            navigator: { NavigatorView() },
            canvas: { CanvasView() },
            inspector: { InspectorView() }
        )
    }
}
```

### Advanced Configuration

```swift
let configuration = ThreeColumnLayoutConfiguration(
    navigatorColumn: ColumnConfiguration(
        minWidth: 200,
        defaultWidth: 250,
        maxWidth: 400
    ),
    theme: .minimal,
    showsToolbar: true
)

ThreeColumnLayoutView(configuration: configuration) {
    NavigatorView()
} canvas: {
    CanvasView()
} inspector: {
    InspectorView()
}
```

### With Visibility Management

```swift
struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: visibilityManager,
            navigator: { NavigatorView() },
            canvas: { CanvasView() },
            inspector: { InspectorView() }
        )
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button("Toggle Navigator") {
                    visibilityManager.toggleNavigator()
                }
            }
        }
    }
}