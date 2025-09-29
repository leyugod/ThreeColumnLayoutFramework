# Getting Started with ThreeColumnLayout

## 快速开始指南

### 1. 安装Framework

#### 使用Swift Package Manager

在Xcode中：
1. 打开你的项目
2. 选择 `File` → `Add Package Dependencies...`
3. 输入仓库URL：`https://github.com/yourusername/ThreeColumnLayout.git`
4. 选择版本并添加到项目

或在Package.swift中添加：

```swift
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

### 2. 基础使用

#### 最简单的实现

```swift
import SwiftUI
import ThreeColumnLayout

struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: visibilityManager,
            navigator: {
                Text("Navigator")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.yellow.opacity(0.3))
            },
            canvas: {
                Text("Canvas")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.green.opacity(0.3))
            },
            inspector: {
                Text("Inspector")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.blue.opacity(0.3))
            }
        )
    }
}
```

#### 带配置的实现

```swift
struct ConfiguredContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    private let configuration = ThreeColumnLayoutConfiguration(
        navigatorColumn: ColumnConfiguration(
            minWidth: 200,
            defaultWidth: 250,
            maxWidth: 400
        ),
        inspectorColumn: ColumnConfiguration(
            minWidth: 250,
            defaultWidth: 300,
            maxWidth: 500
        ),
        theme: .default,
        showsToolbar: true,
        animationDuration: 0.3
    )
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: configuration,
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

### 3. 实际应用示例

#### 文件管理器风格

```swift
struct FileManagerView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    @State private var selectedFile: FileItem?
    @State private var files: [FileItem] = FileItem.sampleFiles
    
    var body: some View {
        ThreeColumnLayoutView(
            visibilityManager: visibilityManager,
            navigator: {
                FileNavigatorView(
                    files: files,
                    selectedFile: $selectedFile
                )
            },
            canvas: {
                FileContentView(file: selectedFile)
            },
            inspector: {
                FileInspectorView(file: selectedFile)
            }
        )
        .navigationTitle("File Manager")
    }
}

struct FileNavigatorView: View {
    let files: [FileItem]
    @Binding var selectedFile: FileItem?
    
    var body: some View {
        List(files, selection: $selectedFile) { file in
            HStack {
                Image(systemName: file.icon)
                    .foregroundColor(file.iconColor)
                VStack(alignment: .leading) {
                    Text(file.name)
                        .font(.body)
                    Text(file.size)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Files")
    }
}

struct FileContentView: View {
    let file: FileItem?
    
    var body: some View {
        Group {
            if let file = file {
                VStack {
                    Image(systemName: file.icon)
                        .font(.system(size: 64))
                        .foregroundColor(file.iconColor)
                    Text(file.name)
                        .font(.title)
                    Text("File content would be displayed here")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding()
            } else {
                VStack {
                    Image(systemName: "doc.text")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("Select a file to preview")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.textBackgroundColor))
    }
}

struct FileInspectorView: View {
    let file: FileItem?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let file = file {
                Text("Properties")
                    .font(.headline)
                
                VStack(alignment: .leading, spacing: 8) {
                    PropertyRow(label: "Name", value: file.name)
                    PropertyRow(label: "Size", value: file.size)
                    PropertyRow(label: "Type", value: file.type)
                    PropertyRow(label: "Modified", value: file.modifiedDate)
                }
                
                Divider()
                
                Text("Actions")
                    .font(.headline)
                
                VStack(spacing: 8) {
                    Button("Open") { /* action */ }
                    Button("Rename") { /* action */ }
                    Button("Delete") { /* action */ }
                        .foregroundColor(.red)
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("No file selected")
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PropertyRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label + ":")
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
        }
    }
}

// 示例数据模型
struct FileItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let size: String
    let type: String
    let modifiedDate: String
    let icon: String
    let iconColor: Color
    
    static let sampleFiles = [
        FileItem(name: "Document.pdf", size: "2.3 MB", type: "PDF", modifiedDate: "Today", icon: "doc.fill", iconColor: .red),
        FileItem(name: "Image.jpg", size: "1.8 MB", type: "JPEG", modifiedDate: "Yesterday", icon: "photo.fill", iconColor: .blue),
        FileItem(name: "Presentation.pptx", size: "5.1 MB", type: "PowerPoint", modifiedDate: "2 days ago", icon: "doc.richtext.fill", iconColor: .orange),
        FileItem(name: "Spreadsheet.xlsx", size: "892 KB", type: "Excel", modifiedDate: "1 week ago", icon: "tablecells.fill", iconColor: .green)
    ]
}
```

### 4. 自定义主题

```swift
// 创建自定义主题
let darkTheme = ThemeConfiguration(
    backgroundColor: Color.black,
    separatorColor: Color.gray,
    cornerRadius: 12,
    shadowRadius: 8
)

let configuration = ThreeColumnLayoutConfiguration(
    theme: darkTheme
)

// 使用自定义主题
ThreeColumnLayoutView(
    configuration: configuration,
    visibilityManager: visibilityManager
) {
    // content
}
```

### 5. 响应式设计

```swift
struct ResponsiveLayoutView: View {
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
    
    private func configurationForSize(_ size: CGSize) -> ThreeColumnLayoutConfiguration {
        if size.width < 800 {
            return ThreeColumnLayoutConfiguration(
                navigatorColumn: ColumnConfiguration(defaultWidth: 200),
                inspectorColumn: ColumnConfiguration(defaultWidth: 250)
            )
        }
        return .default
    }
    
    private func adaptToWindowSize(_ size: CGSize) {
        if size.width < 600 {
            visibilityManager.isInspectorVisible = false
        }
        if size.width < 400 {
            visibilityManager.isNavigatorVisible = false
        }
    }
}
```

### 6. 状态持久化

```swift
class PersistentVisibilityManager: ColumnVisibilityManager {
    override init() {
        super.init()
        loadState()
        setupStateObservers()
    }
    
    private func loadState() {
        isNavigatorVisible = UserDefaults.standard.bool(forKey: "navigatorVisible")
        isInspectorVisible = UserDefaults.standard.bool(forKey: "inspectorVisible")
    }
    
    private func setupStateObservers() {
        $isNavigatorVisible
            .sink { UserDefaults.standard.set($0, forKey: "navigatorVisible") }
            .store(in: &cancellables)
        
        $isInspectorVisible
            .sink { UserDefaults.standard.set($0, forKey: "inspectorVisible") }
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
}
```

### 7. 常见问题

#### Q: 如何隐藏工具栏？
```swift
let configuration = ThreeColumnLayoutConfiguration(
    showsToolbar: false
)
```

#### Q: 如何自定义动画时长？
```swift
let configuration = ThreeColumnLayoutConfiguration(
    animationDuration: 0.5
)
```

#### Q: 如何设置列的最小宽度？
```swift
let configuration = ThreeColumnLayoutConfiguration(
    navigatorColumn: ColumnConfiguration(
        minWidth: 150,
        defaultWidth: 250
    )
)
```

### 8. 下一步

- 查看 [API Reference](API-Reference.md) 了解详细的API文档
- 阅读 [Best Practices](Best-Practices.md) 学习最佳实践
- 参考 [Integration Guide](Integration-Guide.md) 了解集成细节
- 查看 [Migration Guide](Migration-Guide.md) 了解如何从现有代码迁移

### 9. 示例项目

Framework包含完整的示例项目，展示了各种使用场景：

- **基础示例**：`Example/` - 展示基本功能
- **迁移示例**：`MigrationExample/` - 展示如何从原始代码迁移

运行示例：
```bash
cd ThreeColumnLayoutFramework/Example
swift run
```

### 10. 获取帮助

如果遇到问题：
1. 查看 [Troubleshooting Guide](Troubleshooting.md)
2. 在GitHub上提交Issue
3. 查看示例代码
4. 阅读完整文档

开始使用ThreeColumnLayout，让你的macOS应用拥有专业的三列布局！