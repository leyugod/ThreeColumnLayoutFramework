# Migration Guide: From Custom Layout to ThreeColumnLayout Framework

## 目录

1. [迁移概述](#迁移概述)
2. [迁移前准备](#迁移前准备)
3. [逐步迁移指南](#逐步迁移指南)
4. [常见迁移场景](#常见迁移场景)
5. [迁移后优化](#迁移后优化)
6. [回滚策略](#回滚策略)

## 迁移概述

### 为什么要迁移？

从自定义三列布局迁移到ThreeColumnLayout Framework的主要优势：

- ✅ **减少代码量**：消除重复的布局逻辑
- ✅ **提高可维护性**：统一的API和配置系统
- ✅ **增强功能**：内置主题、动画和响应式支持
- ✅ **更好的性能**：优化的布局算法和内存管理
- ✅ **标准化**：遵循macOS设计规范

### 迁移复杂度评估

| 原始实现复杂度 | 迁移时间估算 | 主要工作 |
|---------------|-------------|----------|
| 简单（基础NavigationSplitView） | 1-2小时 | 替换布局组件，调整配置 |
| 中等（自定义状态管理） | 4-8小时 | 重构状态管理，迁移配置 |
| 复杂（高度定制化） | 1-2天 | 重新设计架构，自定义扩展 |

## 迁移前准备

### 1. 环境检查

确保你的开发环境满足要求：

```swift
// 检查系统要求
#if !os(macOS)
#error("ThreeColumnLayout requires macOS")
#endif

#if swift(<5.7)
#error("ThreeColumnLayout requires Swift 5.7 or later")
#endif
```

### 2. 代码审计

分析现有代码结构：

```bash
# 查找所有使用NavigationSplitView的文件
grep -r "NavigationSplitView" --include="*.swift" .

# 查找自定义布局相关代码
grep -r "HSplitView\|VSplitView" --include="*.swift" .

# 查找状态管理代码
grep -r "@State.*visible\|@State.*width" --include="*.swift" .
```

### 3. 备份现有代码

```bash
# 创建迁移分支
git checkout -b migration-to-framework

# 或创建备份
cp -r YourProject YourProject-backup
```

### 4. 依赖分析

记录当前的依赖关系：

```swift
// 记录现有的状态变量
@State var columnVisibility: NavigationSplitViewVisibility = .all
@State var inspectorVisible: Bool = true
@State var navigatorWidth: CGFloat = 250
@State var inspectorWidth: CGFloat = 300

// 记录现有的配置
let minNavigatorWidth: CGFloat = 200
let maxNavigatorWidth: CGFloat = 400
let minInspectorWidth: CGFloat = 250
let maxInspectorWidth: CGFloat = 500
```

## 逐步迁移指南

### 步骤1：添加Framework依赖

#### 1.1 更新Package.swift

```swift
// 添加依赖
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
```

#### 1.2 导入Framework

```swift
import SwiftUI
import ThreeColumnLayout // 添加导入
```

### 步骤2：分析现有布局结构

#### 2.1 识别布局模式

**原始代码示例：**
```swift
struct OriginalContentView: View {
    @State var columnVisibility: NavigationSplitViewVisibility = .all
    @State var inspectorVisible: Bool = true
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Navigator Column
            NavigatorView()
                .frame(minWidth: 200, idealWidth: 250, maxWidth: 400)
        } detail: {
            HSplitView {
                // Canvas Column
                CanvasView()
                    .frame(minWidth: 300)
                
                // Inspector Column
                if inspectorVisible {
                    InspectorView()
                        .frame(minWidth: 250, idealWidth: 300, maxWidth: 500)
                        .transition(.move(edge: .trailing))
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        withAnimation {
                            inspectorVisible.toggle()
                        }
                    } label: {
                        Image(systemName: "sidebar.right")
                    }
                }
            }
        }
    }
}
```

#### 2.2 提取配置信息

```swift
// 从原始代码中提取的配置
struct ExtractedConfiguration {
    static let navigator = ColumnConfiguration(
        minWidth: 200,
        defaultWidth: 250,
        maxWidth: 400
    )
    
    static let canvas = ColumnConfiguration(
        minWidth: 300,
        defaultWidth: 600,
        maxWidth: nil
    )
    
    static let inspector = ColumnConfiguration(
        minWidth: 250,
        defaultWidth: 300,
        maxWidth: 500
    )
}
```

### 步骤3：创建Framework配置

#### 3.1 配置列设置

```swift
let layoutConfiguration = ThreeColumnLayoutConfiguration(
    navigatorColumn: ExtractedConfiguration.navigator,
    canvasColumn: ExtractedConfiguration.canvas,
    inspectorColumn: ExtractedConfiguration.inspector,
    theme: .default,
    showsToolbar: true,
    animationDuration: 0.3
)
```

#### 3.2 设置可见性管理器

```swift
// 迁移状态管理
class MigratedVisibilityManager: ColumnVisibilityManager {
    override init() {
        super.init()
        // 从UserDefaults恢复状态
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

### 步骤4：重构视图结构

#### 4.1 替换主布局

```swift
struct MigratedContentView: View {
    @StateObject private var visibilityManager = MigratedVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: layoutConfiguration,
            visibilityManager: visibilityManager,
            navigator: {
                NavigatorView()
            },
            canvas: {
                CanvasView()
            },
            inspector: {
                InspectorView()
            }
        )
    }
}
```

#### 4.2 迁移子视图

确保子视图保持原有功能：

```swift
// 原始Navigator视图保持不变
struct NavigatorView: View {
    @State private var selectedItem: Item?
    
    var body: some View {
        List(items, selection: $selectedItem) { item in
            NavigatorItemView(item: item)
        }
        .listStyle(.sidebar)
    }
}

// 原始Canvas视图保持不变
struct CanvasView: View {
    let selectedItem: Item?
    
    var body: some View {
        if let item = selectedItem {
            ItemDetailView(item: item)
        } else {
            EmptyStateView()
        }
    }
}

// 原始Inspector视图保持不变
struct InspectorView: View {
    let selectedItem: Item?
    
    var body: some View {
        if let item = selectedItem {
            ItemPropertiesView(item: item)
        } else {
            Text("No Selection")
                .foregroundColor(.secondary)
        }
    }
}
```

### 步骤5：测试和验证

#### 5.1 功能测试

```swift
// 创建测试视图验证功能
struct MigrationTestView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        VStack {
            // 测试按钮
            HStack {
                Button("Toggle Navigator") {
                    visibilityManager.toggleNavigator()
                }
                Button("Toggle Inspector") {
                    visibilityManager.toggleInspector()
                }
                Button("Show All") {
                    visibilityManager.showAll()
                }
            }
            .padding()
            
            // 迁移后的布局
            ThreeColumnLayoutView(
                visibilityManager: visibilityManager,
                navigator: {
                    VStack {
                        Text("Navigator")
                        Text("Visible: \(visibilityManager.isNavigatorVisible ? "Yes" : "No")")
                    }
                    .background(Color.yellow.opacity(0.3))
                },
                canvas: {
                    VStack {
                        Text("Canvas")
                        Text("Always Visible")
                    }
                    .background(Color.green.opacity(0.3))
                },
                inspector: {
                    VStack {
                        Text("Inspector")
                        Text("Visible: \(visibilityManager.isInspectorVisible ? "Yes" : "No")")
                    }
                    .background(Color.blue.opacity(0.3))
                }
            )
        }
    }
}
```

#### 5.2 性能测试

```swift
// 性能对比测试
struct PerformanceComparisonView: View {
    @State private var useFramework = true
    @State private var renderTime: TimeInterval = 0
    
    var body: some View {
        VStack {
            Toggle("Use Framework", isOn: $useFramework)
            Text("Render Time: \(renderTime, specifier: "%.4f")s")
            
            if useFramework {
                MigratedContentView()
                    .onAppear { measureRenderTime() }
            } else {
                OriginalContentView()
                    .onAppear { measureRenderTime() }
            }
        }
    }
    
    private func measureRenderTime() {
        let startTime = CFAbsoluteTimeGetCurrent()
        DispatchQueue.main.async {
            renderTime = CFAbsoluteTimeGetCurrent() - startTime
        }
    }
}
```

## 常见迁移场景

### 场景1：简单三列布局

**原始代码：**
```swift
NavigationSplitView {
    List { /* navigator content */ }
} detail: {
    HSplitView {
        VStack { /* canvas content */ }
        VStack { /* inspector content */ }
    }
}
```

**迁移后：**
```swift
ThreeColumnLayoutView(
    navigator: { List { /* navigator content */ } },
    canvas: { VStack { /* canvas content */ } },
    inspector: { VStack { /* inspector content */ } }
)
```

### 场景2：带状态管理的布局

**原始代码：**
```swift
struct ComplexView: View {
    @State private var inspectorVisible = true
    @State private var navigatorWidth: CGFloat = 250
    @State private var selectedItem: Item?
    
    var body: some View {
        NavigationSplitView {
            NavigatorView(selectedItem: $selectedItem)
                .frame(width: navigatorWidth)
        } detail: {
            HSplitView {
                CanvasView(item: selectedItem)
                if inspectorVisible {
                    InspectorView(item: selectedItem)
                }
            }
        }
    }
}
```

**迁移后：**
```swift
struct MigratedComplexView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    @State private var selectedItem: Item?
    
    private let configuration = ThreeColumnLayoutConfiguration(
        navigatorColumn: ColumnConfiguration(defaultWidth: 250)
    )
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configuration,
            visibilityManager: visibilityManager,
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

### 场景3：自定义工具栏

**原始代码：**
```swift
.toolbar {
    ToolbarItem(placement: .navigation) {
        Button("Add") { addItem() }
    }
    ToolbarItem(placement: .primaryAction) {
        Button { inspectorVisible.toggle() } label: {
            Image(systemName: "sidebar.right")
        }
    }
}
```

**迁移后：**
```swift
ThreeColumnLayoutView { /* content */ }
    .toolbar {
        ToolbarItem(placement: .navigation) {
            Button("Add") { addItem() }
        }
        // Framework自动提供inspector切换按钮
    }
```

### 场景4：主题定制

**原始代码：**
```swift
NavigationSplitView { /* content */ }
    .background(Color.gray.opacity(0.1))
    .cornerRadius(8)
```

**迁移后：**
```swift
let customTheme = ThemeConfiguration(
    backgroundColor: Color.gray.opacity(0.1),
    cornerRadius: 8
)

let configuration = ThreeColumnLayoutConfiguration(theme: customTheme)

ThreeColumnLayoutView(configuration: configuration) { /* content */ }
```

## 迁移后优化

### 1. 性能优化

```swift
// 使用延迟加载
struct OptimizedNavigatorView: View {
    let items: [Item]
    
    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(items) { item in
                    NavigatorItemView(item: item)
                }
            }
        }
    }
}
```

### 2. 状态持久化

```swift
// 扩展VisibilityManager支持持久化
extension ColumnVisibilityManager {
    convenience init(restoreFromDefaults: Bool) {
        self.init()
        if restoreFromDefaults {
            isNavigatorVisible = UserDefaults.standard.bool(forKey: "navigatorVisible")
            isInspectorVisible = UserDefaults.standard.bool(forKey: "inspectorVisible")
        }
    }
    
    func saveToDefaults() {
        UserDefaults.standard.set(isNavigatorVisible, forKey: "navigatorVisible")
        UserDefaults.standard.set(isInspectorVisible, forKey: "inspectorVisible")
    }
}
```

### 3. 响应式设计

```swift
// 添加响应式行为
struct ResponsiveMigratedView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    @State private var windowSize: CGSize = .zero
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configurationForSize(windowSize),
            visibilityManager: visibilityManager
        ) { /* content */ }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResizeNotification)) { _ in
            updateForWindowSize()
        }
    }
    
    private func configurationForSize(_ size: CGSize) -> ThreeColumnLayoutConfiguration {
        if size.width < 800 {
            return ThreeColumnLayoutConfiguration(
                navigatorColumn: ColumnConfiguration(defaultWidth: 200),
                inspectorColumn: ColumnConfiguration(defaultWidth: 250)
            )
        }
        return .default
    }
}
```

## 回滚策略

### 1. 保留原始代码

```swift
// 使用编译标志控制
#if USE_FRAMEWORK
    MigratedContentView()
#else
    OriginalContentView()
#endif
```

### 2. 渐进式迁移

```swift
struct HybridContentView: View {
    @AppStorage("useFramework") private var useFramework = false
    
    var body: some View {
        Group {
            if useFramework {
                MigratedContentView()
            } else {
                OriginalContentView()
            }
        }
        .toolbar {
            ToolbarItem {
                Toggle("Use Framework", isOn: $useFramework)
            }
        }
    }
}
```

### 3. A/B测试

```swift
struct ABTestView: View {
    private let useFramework = Bool.random() // 或基于用户ID
    
    var body: some View {
        Group {
            if useFramework {
                MigratedContentView()
                    .onAppear {
                        Analytics.track("framework_version_shown")
                    }
            } else {
                OriginalContentView()
                    .onAppear {
                        Analytics.track("original_version_shown")
                    }
            }
        }
    }
}
```

## 迁移检查清单

### 迁移前
- [ ] 备份现有代码
- [ ] 分析现有布局结构
- [ ] 识别自定义功能
- [ ] 评估迁移复杂度

### 迁移中
- [ ] 添加Framework依赖
- [ ] 创建配置对象
- [ ] 替换布局组件
- [ ] 迁移状态管理
- [ ] 测试基本功能

### 迁移后
- [ ] 功能完整性测试
- [ ] 性能对比测试
- [ ] 用户体验验证
- [ ] 代码清理
- [ ] 文档更新

## 常见问题

**Q: 迁移后性能是否会受影响？**
A: 通常性能会有所提升，因为Framework使用了优化的布局算法。但具体效果取决于原始实现的复杂度。

**Q: 是否需要重写所有子视图？**
A: 不需要。子视图（Navigator、Canvas、Inspector）可以保持不变，只需要替换主布局结构。

**Q: 如何处理高度定制化的功能？**
A: 可以通过委托模式或扩展Framework来实现自定义功能。如果需求过于特殊，可以考虑部分迁移。

**Q: 迁移失败如何回滚？**
A: 使用版本控制系统回滚到迁移前的状态，或使用编译标志在两个版本间切换。

记住，迁移是一个渐进的过程。建议先在小范围内测试，确认效果后再全面推广。