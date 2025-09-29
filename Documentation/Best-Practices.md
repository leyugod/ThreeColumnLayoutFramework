# ThreeColumnLayout Best Practices

## 目录

1. [架构设计原则](#架构设计原则)
2. [性能优化](#性能优化)
3. [用户体验](#用户体验)
4. [代码组织](#代码组织)
5. [测试策略](#测试策略)
6. [可访问性](#可访问性)
7. [国际化支持](#国际化支持)

## 架构设计原则

### 1. 单一职责原则

每个列应该有明确的职责：

```swift
// ✅ 好的实践：职责明确
struct NavigatorView: View {
    // 只负责导航和选择
    @Binding var selectedItem: Item?
    let items: [Item]
    
    var body: some View {
        List(items, selection: $selectedItem) { item in
            NavigatorItemView(item: item)
        }
    }
}

struct CanvasView: View {
    // 只负责主要内容展示
    let selectedItem: Item?
    
    var body: some View {
        if let item = selectedItem {
            ItemDetailView(item: item)
        } else {
            EmptyStateView()
        }
    }
}

struct InspectorView: View {
    // 只负责属性编辑
    @Binding var selectedItem: Item?
    
    var body: some View {
        if let item = selectedItem {
            ItemPropertiesEditor(item: item)
        } else {
            Text("No Selection")
        }
    }
}
```

### 2. 数据流管理

使用清晰的数据流模式：

```swift
// ✅ 推荐：使用ObservableObject管理共享状态
class AppState: ObservableObject {
    @Published var selectedItem: Item?
    @Published var items: [Item] = []
    @Published var searchText: String = ""
    
    var filteredItems: [Item] {
        if searchText.isEmpty {
            return items
        }
        return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
}

struct ContentView: View {
    @StateObject private var appState = AppState()
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: visibilityManager,
            navigator: {
                NavigatorView(
                    items: appState.filteredItems,
                    selectedItem: $appState.selectedItem,
                    searchText: $appState.searchText
                )
            },
            canvas: {
                CanvasView(selectedItem: appState.selectedItem)
            },
            inspector: {
                InspectorView(selectedItem: $appState.selectedItem)
            }
        )
        .environmentObject(appState)
    }
}
```

### 3. 配置管理

集中管理配置：

```swift
// ✅ 推荐：配置管理器
class LayoutConfigurationManager: ObservableObject {
    @Published var configuration: ThreeColumnLayoutConfiguration
    
    init() {
        self.configuration = Self.loadConfiguration()
    }
    
    private static func loadConfiguration() -> ThreeColumnLayoutConfiguration {
        // 从UserDefaults或配置文件加载
        let navigatorWidth = UserDefaults.standard.double(forKey: "navigatorWidth")
        let inspectorWidth = UserDefaults.standard.double(forKey: "inspectorWidth")
        
        return ThreeColumnLayoutConfiguration(
            navigatorColumn: ColumnConfiguration(
                defaultWidth: navigatorWidth > 0 ? navigatorWidth : 250
            ),
            inspectorColumn: ColumnConfiguration(
                defaultWidth: inspectorWidth > 0 ? inspectorWidth : 300
            ),
            theme: .default
        )
    }
    
    func saveConfiguration() {
        UserDefaults.standard.set(configuration.navigatorColumn.defaultWidth, forKey: "navigatorWidth")
        UserDefaults.standard.set(configuration.inspectorColumn.defaultWidth, forKey: "inspectorWidth")
    }
}
```

## 性能优化

### 1. 延迟加载和虚拟化

```swift
// ✅ 推荐：使用LazyVStack处理大量数据
struct OptimizedNavigatorView: View {
    let items: [Item]
    @Binding var selectedItem: Item?
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(items) { item in
                    NavigatorItemView(item: item)
                        .onTapGesture {
                            selectedItem = item
                        }
                }
            }
        }
    }
}

// ✅ 推荐：条件渲染避免不必要的计算
struct ConditionalInspectorView: View {
    let selectedItem: Item?
    
    var body: some View {
        Group {
            if let item = selectedItem {
                ItemInspectorView(item: item)
            } else {
                EmptyInspectorView()
            }
        }
    }
}
```

### 2. 图片和资源优化

```swift
// ✅ 推荐：异步图片加载
struct AsyncImageView: View {
    let url: URL?
    
    var body: some View {
        AsyncImage(url: url) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fit)
        } placeholder: {
            ProgressView()
                .frame(width: 50, height: 50)
        }
    }
}

// ✅ 推荐：图片缓存
class ImageCache: ObservableObject {
    private var cache: [URL: NSImage] = [:]
    
    func image(for url: URL) -> NSImage? {
        return cache[url]
    }
    
    func setImage(_ image: NSImage, for url: URL) {
        cache[url] = image
    }
}
```

### 3. 内存管理

```swift
// ✅ 推荐：及时清理资源
struct ResourceManagedView: View {
    @State private var heavyResource: HeavyResource?
    
    var body: some View {
        VStack {
            // content
        }
        .onAppear {
            loadHeavyResource()
        }
        .onDisappear {
            cleanupHeavyResource()
        }
    }
    
    private func loadHeavyResource() {
        heavyResource = HeavyResource()
    }
    
    private func cleanupHeavyResource() {
        heavyResource?.cleanup()
        heavyResource = nil
    }
}
```

## 用户体验

### 1. 响应式设计

```swift
// ✅ 推荐：响应式布局
struct ResponsiveLayoutView: View {
    @State private var windowSize: CGSize = .zero
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configurationForWindowSize(windowSize),
            visibilityManager: visibilityManager
        ) {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
        .background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        windowSize = geometry.size
                    }
                    .onChange(of: geometry.size) { newSize in
                        windowSize = newSize
                        adaptToWindowSize(newSize)
                    }
            }
        )
    }
    
    private func configurationForWindowSize(_ size: CGSize) -> ThreeColumnLayoutConfiguration {
        if size.width < 800 {
            return ThreeColumnLayoutConfiguration(
                navigatorColumn: ColumnConfiguration(minWidth: 150, defaultWidth: 200),
                inspectorColumn: ColumnConfiguration(minWidth: 180, defaultWidth: 250),
                theme: .minimal
            )
        } else {
            return .default
        }
    }
    
    private func adaptToWindowSize(_ size: CGSize) {
        if size.width < 600 {
            // 自动隐藏检查器列
            visibilityManager.isInspectorVisible = false
        }
        
        if size.width < 400 {
            // 自动隐藏导航列
            visibilityManager.isNavigatorVisible = false
        }
    }
}
```

### 2. 状态保持

```swift
// ✅ 推荐：保存和恢复用户状态
class UserPreferences: ObservableObject {
    @AppStorage("navigatorVisible") var navigatorVisible: Bool = true
    @AppStorage("inspectorVisible") var inspectorVisible: Bool = true
    @AppStorage("navigatorWidth") var navigatorWidth: Double = 250
    @AppStorage("inspectorWidth") var inspectorWidth: Double = 300
    @AppStorage("selectedTheme") var selectedTheme: String = "default"
    
    var themeConfiguration: ThemeConfiguration {
        switch selectedTheme {
        case "minimal":
            return .minimal
        default:
            return .default
        }
    }
    
    func createVisibilityManager() -> ColumnVisibilityManager {
        let manager = ColumnVisibilityManager(
            isNavigatorVisible: navigatorVisible,
            isInspectorVisible: inspectorVisible
        )
        
        // 监听变化并保存
        manager.$isNavigatorVisible
            .sink { [weak self] value in
                self?.navigatorVisible = value
            }
            .store(in: &cancellables)
        
        manager.$isInspectorVisible
            .sink { [weak self] value in
                self?.inspectorVisible = value
            }
            .store(in: &cancellables)
        
        return manager
    }
    
    private var cancellables = Set<AnyCancellable>()
}
```

### 3. 动画和过渡

```swift
// ✅ 推荐：自定义动画
struct AnimatedLayoutView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: ThreeColumnLayoutConfiguration(
                animationDuration: 0.3
            ),
            visibilityManager: visibilityManager
        ) {
            NavigatorView()
                .transition(.move(edge: .leading).combined(with: .opacity))
        } canvas: {
            CanvasView()
                .transition(.opacity)
        } inspector: {
            InspectorView()
                .transition(.move(edge: .trailing).combined(with: .opacity))
        }
    }
}
```

## 代码组织

### 1. 模块化结构

```
YourApp/
├── Views/
│   ├── Navigator/
│   │   ├── NavigatorView.swift
│   │   ├── NavigatorItemView.swift
│   │   └── NavigatorSearchView.swift
│   ├── Canvas/
│   │   ├── CanvasView.swift
│   │   ├── ItemDetailView.swift
│   │   └── EmptyStateView.swift
│   └── Inspector/
│       ├── InspectorView.swift
│       ├── PropertyEditorView.swift
│       └── ActionButtonsView.swift
├── Models/
│   ├── Item.swift
│   ├── AppState.swift
│   └── UserPreferences.swift
├── Services/
│   ├── DataService.swift
│   ├── ImageCache.swift
│   └── ConfigurationManager.swift
└── Extensions/
    ├── View+Extensions.swift
    └── Color+Extensions.swift
```

### 2. 视图组合

```swift
// ✅ 推荐：可复用的视图组件
struct NavigatorView: View {
    @Binding var selectedItem: Item?
    let items: [Item]
    @State private var searchText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            NavigatorHeaderView(searchText: $searchText)
            Divider()
            NavigatorListView(
                items: filteredItems,
                selectedItem: $selectedItem
            )
        }
    }
    
    private var filteredItems: [Item] {
        if searchText.isEmpty {
            return items
        }
        return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
}

struct NavigatorHeaderView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            Text("Navigator")
                .font(.headline)
            Spacer()
            Button(action: addItem) {
                Image(systemName: "plus")
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        
        SearchField(text: $searchText)
            .padding(.horizontal)
    }
    
    private func addItem() {
        // 添加项目逻辑
    }
}
```

## 测试策略

### 1. 单元测试

```swift
import XCTest
@testable import YourApp
import ThreeColumnLayout

class ColumnVisibilityManagerTests: XCTestCase {
    var visibilityManager: ColumnVisibilityManager!
    
    override func setUp() {
        super.setUp()
        visibilityManager = ColumnVisibilityManager()
    }
    
    func testToggleNavigator() {
        let initialState = visibilityManager.isNavigatorVisible
        visibilityManager.toggleNavigator()
        XCTAssertEqual(visibilityManager.isNavigatorVisible, !initialState)
    }
    
    func testToggleInspector() {
        let initialState = visibilityManager.isInspectorVisible
        visibilityManager.toggleInspector()
        XCTAssertEqual(visibilityManager.isInspectorVisible, !initialState)
    }
    
    func testShowAll() {
        visibilityManager.isNavigatorVisible = false
        visibilityManager.isInspectorVisible = false
        
        visibilityManager.showAll()
        
        XCTAssertTrue(visibilityManager.isNavigatorVisible)
        XCTAssertTrue(visibilityManager.isInspectorVisible)
    }
}
```

### 2. UI测试

```swift
import XCTest

class ThreeColumnLayoutUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launch()
    }
    
    func testNavigatorToggle() {
        let navigatorToggleButton = app.buttons["sidebar.right"]
        XCTAssertTrue(navigatorToggleButton.exists)
        
        navigatorToggleButton.tap()
        
        // 验证导航列是否隐藏
        let navigator = app.otherElements["Navigator"]
        XCTAssertFalse(navigator.isHittable)
    }
    
    func testItemSelection() {
        let firstItem = app.tables.cells.firstMatch
        XCTAssertTrue(firstItem.exists)
        
        firstItem.tap()
        
        // 验证画布区域是否显示选中项目
        let canvasContent = app.otherElements["Canvas"]
        XCTAssertTrue(canvasContent.exists)
    }
}
```

## 可访问性

### 1. VoiceOver支持

```swift
// ✅ 推荐：添加可访问性标签
struct AccessibleNavigatorView: View {
    let items: [Item]
    @Binding var selectedItem: Item?
    
    var body: some View {
        List(items, selection: $selectedItem) { item in
            NavigatorItemView(item: item)
                .accessibilityLabel(item.name)
                .accessibilityHint("Double tap to select this item")
                .accessibilityAddTraits(selectedItem?.id == item.id ? .isSelected : [])
        }
        .accessibilityLabel("Navigator")
        .accessibilityHint("List of available items")
    }
}
```

### 2. 键盘导航

```swift
// ✅ 推荐：键盘快捷键支持
struct KeyboardNavigationView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(visibilityManager: visibilityManager) {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .keyDown)) { notification in
            handleKeyDown(notification)
        }
    }
    
    private func handleKeyDown(_ notification: Notification) {
        guard let event = notification.object as? NSEvent else { return }
        
        if event.modifierFlags.contains(.command) {
            switch event.keyCode {
            case 0: // A key
                visibilityManager.toggleNavigator()
            case 1: // S key
                visibilityManager.toggleInspector()
            default:
                break
            }
        }
    }
}
```

## 国际化支持

### 1. 本地化字符串

```swift
// ✅ 推荐：使用本地化字符串
struct LocalizedNavigatorView: View {
    var body: some View {
        VStack {
            Text("navigator.title", bundle: .main)
                .font(.headline)
            
            Button("navigator.add_item", bundle: .main) {
                addItem()
            }
        }
    }
    
    private func addItem() {
        // 添加项目逻辑
    }
}

// Localizable.strings (English)
"navigator.title" = "Navigator";
"navigator.add_item" = "Add Item";

// Localizable.strings (Chinese)
"navigator.title" = "导航器";
"navigator.add_item" = "添加项目";
```

### 2. 布局适配

```swift
// ✅ 推荐：适配不同语言的布局
struct AdaptiveLayoutView: View {
    @Environment(\.locale) var locale
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configurationForLocale(locale)
        ) {
            NavigatorView()
        } canvas: {
            CanvasView()
        } inspector: {
            InspectorView()
        }
    }
    
    private func configurationForLocale(_ locale: Locale) -> ThreeColumnLayoutConfiguration {
        // 为不同语言调整默认宽度
        let isRTL = locale.characterDirection == .rightToLeft
        
        return ThreeColumnLayoutConfiguration(
            navigatorColumn: ColumnConfiguration(
                defaultWidth: isRTL ? 280 : 250
            ),
            inspectorColumn: ColumnConfiguration(
                defaultWidth: isRTL ? 320 : 300
            )
        )
    }
}
```

## 总结

遵循这些最佳实践可以帮助你：

1. **提高代码质量**：清晰的架构和职责分离
2. **优化性能**：延迟加载和资源管理
3. **改善用户体验**：响应式设计和状态保持
4. **增强可维护性**：模块化结构和测试覆盖
5. **支持可访问性**：VoiceOver和键盘导航
6. **国际化支持**：多语言和布局适配

记住，最佳实践是指导原则，应该根据具体项目需求进行调整。