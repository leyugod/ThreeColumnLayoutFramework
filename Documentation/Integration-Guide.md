# ThreeColumnLayout Integration Guide

## 目录

1. [安装](#安装)
2. [快速开始](#快速开始)
3. [迁移指南](#迁移指南)
4. [配置选项](#配置选项)
5. [最佳实践](#最佳实践)
6. [常见问题](#常见问题)
7. [性能优化](#性能优化)

## 安装

### Swift Package Manager

#### 通过Xcode添加

1. 在Xcode中打开你的项目
2. 选择 `File` → `Add Package Dependencies`
3. 输入仓库URL: `https://github.com/yourusername/ThreeColumnLayout.git`
4. 选择版本并添加到目标

#### 通过Package.swift添加

```swift
// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "YourApp",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/yourusername/ThreeColumnLayout.git", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "YourApp",
            dependencies: [
                .product(name: "ThreeColumnLayout", package: "ThreeColumnLayout")
            ]
        )
    ]
)
```

### 系统要求

- macOS 13.0+
- Swift 5.7+
- Xcode 14.0+

## 快速开始

### 1. 基础实现

```swift
import SwiftUI
import ThreeColumnLayout

struct ContentView: View {
    var body: some View {
        ThreeColumnLayoutView(
            navigator: {
                // 导航列内容
                List {
                    Text("Item 1")
                    Text("Item 2")
                    Text("Item 3")
                }
            },
            canvas: {
                // 主内容区域
                VStack {
                    Text("Main Content")
                    Spacer()
                }
            },
            inspector: {
                // 属性面板
                VStack {
                    Text("Properties")
                    Form {
                        TextField("Name", text: .constant(""))
                        TextField("Value", text: .constant(""))
                    }
                }
            }
        )
    }
}
```

### 2. 应用程序集成

```swift
import SwiftUI
import ThreeColumnLayout

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
    }
}
```

## 迁移指南

### 从原始NavigationSplitView迁移

#### 迁移前 (原始代码)

```swift
struct OriginalView: View {
    @State var columnVisibility: NavigationSplitViewVisibility = .all
    @State var inspectorVisible: Bool = true
    
    var body: some View {
        NavigationSplitView {
            // Navigator
            List { /* content */ }
        } detail: {
            HSplitView {
                // Canvas
                VStack { /* content */ }
                
                if inspectorVisible {
                    // Inspector
                    VStack { /* content */ }
                        .frame(maxWidth: 300)
                }
            }
            .toolbar {
                ToolbarItem {
                    Button {
                        inspectorVisible.toggle()
                    } label: {
                        Image(systemName: "sidebar.right")
                    }
                }
            }
        }
    }
}
```

#### 迁移后 (使用Framework)

```swift
struct MigratedView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: visibilityManager,
            navigator: {
                List { /* content */ }
            },
            canvas: {
                VStack { /* content */ }
            },
            inspector: {
                VStack { /* content */ }
            }
        )
    }
}
```

### 迁移步骤

1. **导入Framework**
   ```swift
   import ThreeColumnLayout
   ```

2. **替换布局结构**
   - 移除 `NavigationSplitView` 和 `HSplitView`
   - 使用 `ThreeColumnLayoutView`

3. **迁移状态管理**
   - 替换自定义状态变量
   - 使用 `ColumnVisibilityManager`

4. **简化工具栏**
   - 移除手动工具栏实现
   - Framework自动提供标准工具栏

## 配置选项

### 列配置

```swift
// 自定义导航列
let navigatorConfig = ColumnConfiguration(
    minWidth: 180,
    maxWidth: 400,
    defaultWidth: 250,
    isResizable: true,
    isCollapsible: true
)

// 自定义检查器列
let inspectorConfig = ColumnConfiguration(
    minWidth: 200,
    maxWidth: 500,
    defaultWidth: 300,
    isResizable: true,
    isCollapsible: true
)
```

### 主题配置

```swift
// 自定义主题
let customTheme = ThemeConfiguration(
    backgroundColor: Color.gray.opacity(0.1),
    dividerColor: Color.blue,
    toolbarBackgroundColor: Color.white,
    cornerRadius: 12,
    dividerWidth: 2
)

// 使用预定义主题
let minimalTheme = ThemeConfiguration.minimal
```

### 完整配置示例

```swift
let configuration = ThreeColumnLayoutConfiguration(
    navigatorColumn: navigatorConfig,
    canvasColumn: .canvas,
    inspectorColumn: inspectorConfig,
    theme: customTheme,
    showsToolbar: true,
    animationDuration: 0.25
)

ThreeColumnLayoutView(configuration: configuration) {
    NavigatorView()
} canvas: {
    CanvasView()
} inspector: {
    InspectorView()
}
```

## 最佳实践

### 1. 状态管理

```swift
// ✅ 推荐：使用@StateObject管理VisibilityManager
struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            // content
        }
    }
}

// ❌ 避免：每次重新创建manager
struct ContentView: View {
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: ColumnVisibilityManager()) {
            // content - manager会被重复创建
        }
    }
}
```

### 2. 性能优化

```swift
// ✅ 推荐：使用LazyVStack处理大量数据
struct NavigatorView: View {
    let items: [Item]
    
    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(items) { item in
                    ItemRow(item: item)
                }
            }
        }
    }
}

// ✅ 推荐：缓存配置对象
struct ContentView: View {
    private static let layoutConfiguration = ThreeColumnLayoutConfiguration(
        theme: .minimal,
        animationDuration: 0.2
    )
    
    var body: some View {
        ThreeColumnLayoutView(configuration: Self.layoutConfiguration) {
            // content
        }
    }
}
```

### 3. 响应式设计

```swift
struct ResponsiveContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    @State private var windowSize: CGSize = .zero
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configurationForSize(windowSize),
            visibilityManager: visibilityManager
        ) {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResizeNotification)) { _ in
            updateWindowSize()
        }
    }
    
    private func configurationForSize(_ size: CGSize) -> ThreeColumnLayoutConfiguration {
        if size.width < 800 {
            // 小窗口配置
            return ThreeColumnLayoutConfiguration(
                navigatorColumn: ColumnConfiguration(minWidth: 150, defaultWidth: 200),
                inspectorColumn: ColumnConfiguration(minWidth: 180, defaultWidth: 250)
            )
        } else {
            // 大窗口配置
            return .default
        }
    }
}
```

### 4. 委托模式使用

```swift
class LayoutCoordinator: ThreeColumnLayoutDelegate {
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool) {
        print("\(column.displayName) visibility changed: \(isVisible)")
        
        // 保存用户偏好
        UserDefaults.standard.set(isVisible, forKey: "\(column.rawValue)Visible")
    }
    
    func columnDidResize(column: ColumnType, newWidth: CGFloat) {
        // 保存列宽度偏好
        UserDefaults.standard.set(newWidth, forKey: "\(column.rawValue)Width")
    }
}

struct ContentView: View {
    @StateObject private var coordinator = LayoutCoordinator()
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
        .onAppear {
            // 设置委托
            // Note: 需要在ThreeColumnLayoutView中添加delegate设置方法
        }
    }
}
```

## 常见问题

### Q: 如何自定义工具栏？

A: 目前Framework提供基础的工具栏支持。你可以在主视图上添加额外的工具栏项目：

```swift
ThreeColumnLayoutView { /* content */ }
    .toolbar {
        ToolbarItem(placement: .navigation) {
            Button("Custom Action") {
                // 自定义操作
            }
        }
    }
```

### Q: 如何保存和恢复布局状态？

A: 使用UserDefaults或其他持久化方案：

```swift
class PersistentVisibilityManager: ColumnVisibilityManager {
    override init() {
        super.init()
        loadState()
    }
    
    private func loadState() {
        isNavigatorVisible = UserDefaults.standard.bool(forKey: "navigatorVisible")
        isInspectorVisible = UserDefaults.standard.bool(forKey: "inspectorVisible")
    }
    
    override func toggleNavigator() {
        super.toggleNavigator()
        UserDefaults.standard.set(isNavigatorVisible, forKey: "navigatorVisible")
    }
    
    override func toggleInspector() {
        super.toggleInspector()
        UserDefaults.standard.set(isInspectorVisible, forKey: "inspectorVisible")
    }
}
```

### Q: 如何处理深色模式？

A: Framework自动支持深色模式。你也可以自定义主题：

```swift
let adaptiveTheme = ThemeConfiguration(
    backgroundColor: Color(NSColor.controlBackgroundColor), // 自动适应
    dividerColor: Color(NSColor.separatorColor),
    toolbarBackgroundColor: Color(NSColor.windowBackgroundColor)
)
```

### Q: 如何在列之间传递数据？

A: 使用SwiftUI的标准数据传递方式：

```swift
struct ContentView: View {
    @State private var selectedItem: Item?
    
    var body: some View {
        ThreeColumnLayoutView(
            navigator: {
                NavigatorView(selectedItem: $selectedItem)
            },
            canvas: {
                CanvasView(item: selectedItem)
            },
            inspector: {
                InspectorView(item: selectedItem)
            }
        )
    }
}
```

## 性能优化

### 1. 延迟加载

```swift
struct LazyInspectorView: View {
    let item: Item?
    
    var body: some View {
        Group {
            if let item = item {
                ItemInspectorView(item: item)
            } else {
                Text("No Selection")
                    .foregroundColor(.secondary)
            }
        }
    }
}
```

### 2. 视图缓存

```swift
struct CachedNavigatorView: View {
    @State private var cachedViews: [String: AnyView] = [:]
    
    var body: some View {
        // 实现视图缓存逻辑
    }
}
```

### 3. 内存管理

```swift
// 在不需要时清理资源
struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            // content
        }
        .onDisappear {
            // 清理资源
        }
    }
}
```

## 下一步

- 查看 [API Reference](API-Reference.md) 了解详细的API文档
- 查看示例项目了解更多实际应用
- 参考 [Best Practices](Best-Practices.md) 了解高级用法