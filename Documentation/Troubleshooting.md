# ThreeColumnLayout Troubleshooting Guide

## 目录

1. [常见问题](#常见问题)
2. [编译错误](#编译错误)
3. [运行时问题](#运行时问题)
4. [性能问题](#性能问题)
5. [布局问题](#布局问题)
6. [调试技巧](#调试技巧)
7. [已知限制](#已知限制)

## 常见问题

### Q1: Framework导入失败

**问题描述：**
```swift
import ThreeColumnLayout // 编译错误：No such module 'ThreeColumnLayout'
```

**解决方案：**

1. **检查Package.swift配置：**
```swift
dependencies: [
    .package(url: "https://github.com/yourusername/ThreeColumnLayout.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "ThreeColumnLayout", package: "ThreeColumnLayout")
        ]
    )
]
```

2. **清理构建缓存：**
```bash
# 在Xcode中
Product → Clean Build Folder (Cmd+Shift+K)

# 或使用命令行
swift package clean
```

3. **重新解析包依赖：**
```bash
# 在Xcode中
File → Packages → Reset Package Caches

# 或删除.build目录
rm -rf .build
```

### Q2: 列宽度不正确

**问题描述：**
列的宽度与配置不符，或者无法调整大小。

**解决方案：**

1. **检查配置参数：**
```swift
// ❌ 错误：maxWidth小于minWidth
let config = ColumnConfiguration(
    minWidth: 300,
    maxWidth: 200,  // 错误！
    defaultWidth: 250
)

// ✅ 正确：确保maxWidth >= minWidth >= defaultWidth
let config = ColumnConfiguration(
    minWidth: 200,
    maxWidth: 400,
    defaultWidth: 250
)
```

2. **检查父视图约束：**
```swift
// ✅ 确保父视图有足够空间
ThreeColumnLayoutView { /* content */ }
    .frame(minWidth: 800, minHeight: 600) // 设置最小尺寸
```

### Q3: 动画效果异常

**问题描述：**
列的显示/隐藏动画不流畅或没有动画效果。

**解决方案：**

1. **检查动画配置：**
```swift
let configuration = ThreeColumnLayoutConfiguration(
    animationDuration: 0.3 // 确保动画时长合理
)
```

2. **避免在动画期间修改状态：**
```swift
// ❌ 错误：在动画期间修改多个状态
func toggleBothColumns() {
    visibilityManager.toggleNavigator()
    visibilityManager.toggleInspector() // 可能导致动画冲突
}

// ✅ 正确：使用延迟或批量更新
func toggleBothColumns() {
    visibilityManager.toggleNavigator()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        visibilityManager.toggleInspector()
    }
}
```

### Q4: 内存泄漏

**问题描述：**
应用程序内存使用持续增长。

**解决方案：**

1. **检查强引用循环：**
```swift
// ❌ 错误：可能导致循环引用
class MyDelegate: ThreeColumnLayoutDelegate {
    var layoutView: ThreeColumnLayoutView<AnyView, AnyView, AnyView>?
    
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool) {
        layoutView?.someMethod() // 强引用循环
    }
}

// ✅ 正确：使用弱引用
class MyDelegate: ThreeColumnLayoutDelegate {
    weak var layoutView: ThreeColumnLayoutView<AnyView, AnyView, AnyView>?
    
    func columnVisibilityDidChange(column: ColumnType, isVisible: Bool) {
        layoutView?.someMethod()
    }
}
```

2. **及时清理资源：**
```swift
struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            // content
        }
        .onDisappear {
            // 清理资源
            visibilityManager.cleanup()
        }
    }
}
```

## 编译错误

### 错误1: Generic type requires arguments

**错误信息：**
```
error: reference to generic type 'ThreeColumnLayoutView' requires arguments in <...>
```

**解决方案：**
```swift
// ❌ 错误：缺少泛型参数
var layoutView: ThreeColumnLayoutView

// ✅ 正确：提供完整的泛型参数
var layoutView: ThreeColumnLayoutView<NavigatorView, CanvasView, InspectorView>

// 或使用类型擦除
var layoutView: AnyView
```

### 错误2: Cannot convert value of type

**错误信息：**
```
error: cannot convert value of type 'SomeView' to expected argument type 'AnyView'
```

**解决方案：**
```swift
// ❌ 错误：类型不匹配
ThreeColumnLayoutView(
    navigator: { SomeView() },
    canvas: { AnotherView() },
    inspector: { ThirdView() }
)

// ✅ 正确：确保返回类型一致
ThreeColumnLayoutView(
    navigator: { AnyView(SomeView()) },
    canvas: { AnyView(AnotherView()) },
    inspector: { AnyView(ThirdView()) }
)

// 或使用@ViewBuilder
ThreeColumnLayoutView {
    SomeView()
} canvas: {
    AnotherView()
} inspector: {
    ThirdView()
}
```

### 错误3: Ambiguous use of 'init'

**错误信息：**
```
error: ambiguous use of 'init'
```

**解决方案：**
```swift
// ❌ 可能引起歧义
ThreeColumnLayoutView(configuration: config) {
    // content
}

// ✅ 明确指定初始化方法
ThreeColumnLayoutView(
    configuration: config,
    visibilityManager: ColumnVisibilityManager(),
    navigator: { NavigatorView() },
    canvas: { CanvasView() },
    inspector: { InspectorView() }
)
```

## 运行时问题

### 问题1: 列内容不显示

**症状：**
- 列容器显示正常，但内容为空
- 控制台没有错误信息

**诊断步骤：**

1. **检查内容视图：**
```swift
// 添加调试信息
struct DebugNavigatorView: View {
    var body: some View {
        VStack {
            Text("Navigator Content")
                .onAppear {
                    print("Navigator appeared")
                }
        }
        .background(Color.red.opacity(0.3)) // 临时背景色
    }
}
```

2. **检查数据绑定：**
```swift
struct NavigatorView: View {
    let items: [Item]
    
    var body: some View {
        VStack {
            Text("Items count: \(items.count)")
            List(items) { item in
                Text(item.name)
            }
        }
        .onAppear {
            print("Navigator items: \(items)")
        }
    }
}
```

### 问题2: 状态更新不生效

**症状：**
- 修改VisibilityManager状态，但UI不更新
- 列的显示/隐藏不响应

**解决方案：**

1. **确保使用@StateObject：**
```swift
// ❌ 错误：每次重新创建
struct ContentView: View {
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: ColumnVisibilityManager() // 每次都是新实例
        ) {
            // content
        }
    }
}

// ✅ 正确：使用@StateObject
struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            // content
        }
    }
}
```

2. **检查发布者链：**
```swift
// 确保ColumnVisibilityManager正确发布更新
class ColumnVisibilityManager: ObservableObject {
    @Published var isNavigatorVisible: Bool = true {
        didSet {
            print("Navigator visibility changed: \(isNavigatorVisible)")
        }
    }
    
    @Published var isInspectorVisible: Bool = true {
        didSet {
            print("Inspector visibility changed: \(isInspectorVisible)")
        }
    }
}
```

## 性能问题

### 问题1: 滚动卡顿

**症状：**
- 列表滚动不流畅
- CPU使用率过高

**解决方案：**

1. **使用LazyVStack：**
```swift
// ❌ 性能问题：一次性创建所有视图
VStack {
    ForEach(largeItemList) { item in
        ComplexItemView(item: item)
    }
}

// ✅ 性能优化：延迟创建视图
ScrollView {
    LazyVStack {
        ForEach(largeItemList) { item in
            ComplexItemView(item: item)
        }
    }
}
```

2. **优化视图复杂度：**
```swift
// ❌ 复杂视图：每次都重新计算
struct ComplexItemView: View {
    let item: Item
    
    var body: some View {
        VStack {
            // 复杂的计算和布局
            expensiveComputation(item)
        }
    }
    
    private func expensiveComputation(_ item: Item) -> some View {
        // 昂贵的计算
    }
}

// ✅ 优化：缓存计算结果
struct OptimizedItemView: View {
    let item: Item
    @State private var cachedResult: ComputationResult?
    
    var body: some View {
        VStack {
            if let result = cachedResult {
                ResultView(result: result)
            } else {
                ProgressView()
                    .onAppear {
                        computeResult()
                    }
            }
        }
    }
    
    private func computeResult() {
        DispatchQueue.global(qos: .userInitiated).async {
            let result = expensiveComputation(item)
            DispatchQueue.main.async {
                cachedResult = result
            }
        }
    }
}
```

### 问题2: 内存使用过高

**症状：**
- 应用程序内存使用持续增长
- 系统内存警告

**解决方案：**

1. **实现图片缓存清理：**
```swift
class ImageCache: ObservableObject {
    private var cache: [URL: NSImage] = [:]
    private let maxCacheSize = 100
    
    func image(for url: URL) -> NSImage? {
        return cache[url]
    }
    
    func setImage(_ image: NSImage, for url: URL) {
        if cache.count >= maxCacheSize {
            // 清理最旧的缓存
            let oldestKey = cache.keys.first
            cache.removeValue(forKey: oldestKey!)
        }
        cache[url] = image
    }
    
    func clearCache() {
        cache.removeAll()
    }
}
```

2. **监听内存警告：**
```swift
struct MemoryAwareView: View {
    @StateObject private var imageCache = ImageCache()
    
    var body: some View {
        ThreeColumnLayoutView {
            // content
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)) { _ in
            imageCache.clearCache()
        }
    }
}
```

## 布局问题

### 问题1: 列宽度计算错误

**症状：**
- 列宽度与预期不符
- 列重叠或间距异常

**解决方案：**

1. **检查约束冲突：**
```swift
// 使用调试视图检查布局
struct DebugLayoutView: View {
    var body: some View {
        ThreeColumnLayoutView {
            NavigatorView()
                .background(Color.red.opacity(0.3))
                .overlay(
                    Text("Navigator")
                        .foregroundColor(.white)
                )
        } canvas: {
            CanvasView()
                .background(Color.green.opacity(0.3))
                .overlay(
                    Text("Canvas")
                        .foregroundColor(.white)
                )
        } inspector: {
            InspectorView()
                .background(Color.blue.opacity(0.3))
                .overlay(
                    Text("Inspector")
                        .foregroundColor(.white)
                )
        }
    }
}
```

2. **验证配置参数：**
```swift
// 添加配置验证
extension ColumnConfiguration {
    var isValid: Bool {
        guard minWidth > 0 else { return false }
        guard defaultWidth >= minWidth else { return false }
        if let maxWidth = maxWidth {
            guard maxWidth >= defaultWidth else { return false }
        }
        return true
    }
}

// 使用验证
let config = ColumnConfiguration(minWidth: 200, defaultWidth: 250, maxWidth: 400)
assert(config.isValid, "Invalid column configuration")
```

## 调试技巧

### 1. 启用调试日志

```swift
// 在Framework中添加调试支持
#if DEBUG
extension ThreeColumnLayoutView {
    func enableDebugLogging() -> Self {
        print("ThreeColumnLayout Debug Mode Enabled")
        return self
    }
}
#endif

// 使用调试模式
#if DEBUG
ThreeColumnLayoutView { /* content */ }
    .enableDebugLogging()
#endif
```

### 2. 视觉调试

```swift
// 添加边框和背景色进行视觉调试
struct VisualDebugView: View {
    var body: some View {
        ThreeColumnLayoutView {
            NavigatorView()
                .border(Color.red, width: 2)
                .background(Color.red.opacity(0.1))
        } canvas: {
            CanvasView()
                .border(Color.green, width: 2)
                .background(Color.green.opacity(0.1))
        } inspector: {
            InspectorView()
                .border(Color.blue, width: 2)
                .background(Color.blue.opacity(0.1))
        }
    }
}
```

### 3. 性能监控

```swift
// 添加性能监控
struct PerformanceMonitorView: View {
    @State private var renderTime: TimeInterval = 0
    
    var body: some View {
        ThreeColumnLayoutView {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
        .onAppear {
            measureRenderTime()
        }
    }
    
    private func measureRenderTime() {
        let startTime = CFAbsoluteTimeGetCurrent()
        DispatchQueue.main.async {
            let endTime = CFAbsoluteTimeGetCurrent()
            renderTime = endTime - startTime
            print("Render time: \(renderTime)s")
        }
    }
}
```

## 已知限制

### 1. 平台限制

- **仅支持macOS 13.0+**：Framework基于NavigationSplitView构建
- **不支持iOS/iPadOS**：当前版本专为macOS设计

### 2. 功能限制

- **固定三列布局**：不支持动态添加/删除列
- **有限的工具栏自定义**：工具栏自定义选项有限
- **不支持嵌套布局**：不建议在列内嵌套其他ThreeColumnLayoutView

### 3. 性能限制

- **大数据集性能**：处理超过1000项的列表时可能出现性能问题
- **复杂视图渲染**：包含大量子视图的列可能影响性能

### 4. 解决方案和替代方案

```swift
// 对于大数据集，使用分页或虚拟化
struct PaginatedNavigatorView: View {
    let items: [Item]
    @State private var currentPage = 0
    private let itemsPerPage = 100
    
    var paginatedItems: [Item] {
        let startIndex = currentPage * itemsPerPage
        let endIndex = min(startIndex + itemsPerPage, items.count)
        return Array(items[startIndex..<endIndex])
    }
    
    var body: some View {
        VStack {
            List(paginatedItems) { item in
                ItemView(item: item)
            }
            
            HStack {
                Button("Previous") {
                    if currentPage > 0 {
                        currentPage -= 1
                    }
                }
                .disabled(currentPage == 0)
                
                Text("Page \(currentPage + 1)")
                
                Button("Next") {
                    if (currentPage + 1) * itemsPerPage < items.count {
                        currentPage += 1
                    }
                }
                .disabled((currentPage + 1) * itemsPerPage >= items.count)
            }
        }
    }
}
```

## 获取帮助

如果以上解决方案都无法解决你的问题，可以：

1. **查看示例代码**：参考Framework提供的示例应用
2. **提交Issue**：在GitHub仓库提交详细的问题报告
3. **查看文档**：阅读完整的API文档和集成指南
4. **社区讨论**：在相关开发者社区寻求帮助

记住在报告问题时提供：
- 完整的错误信息
- 最小可复现的代码示例
- 系统环境信息（macOS版本、Xcode版本等）
- 预期行为和实际行为的描述