import SwiftUI
import ThreeColumnLayout

// MARK: - Migration Example: From Original to Framework

@main
struct MigrationExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
    }
}

// MARK: - Original Implementation (Before Framework)

struct OriginalColumnView: View {
    let color: Color
    let name: String
    
    var body: some View {
        ZStack {
            color
            Text(name)
        }
    }
}

struct OriginalContentView: View {
    @State var columnVisibility: NavigationSplitViewVisibility = .all
    @State var inspectorVisible: Bool = true
    
    var body: some View {
        NavigationSplitView {
            OriginalColumnView(color: .yellow, name: "Navigator")
                .ignoresSafeArea()
        } detail: {
            HSplitView {
                OriginalColumnView(color: .green, name: "Canvas")
                    .ignoresSafeArea()
                if inspectorVisible {
                    OriginalColumnView(color: .blue, name: "Inspector")
                        .ignoresSafeArea()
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
        .font(.title)
    }
}

// MARK: - New Framework Implementation (After Migration)

struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("三列布局Framework迁移示例")
                .font(.largeTitle)
                .padding()
            
            HStack(spacing: 40) {
                // Original Implementation
                VStack {
                    Text("原始实现")
                        .font(.headline)
                        .padding(.bottom, 10)
                    
                    OriginalContentView()
                        .frame(width: 400, height: 300)
                        .border(Color.gray, width: 1)
                }
                
                // Framework Implementation
                VStack {
                    Text("Framework实现")
                        .font(.headline)
                        .padding(.bottom, 10)
                    
                    ThreeColumnLayoutView(
                        configuration: ThreeColumnLayoutConfiguration(
                            theme: ThemeConfiguration(
                                backgroundColor: Color.clear,
                                cornerRadius: 0
                            )
                        ),
                        visibilityManager: visibilityManager,
                        navigator: {
                            ZStack {
                                Color.yellow.opacity(0.8)
                                Text("Navigator")
                                    .font(.title)
                            }
                        },
                        canvas: {
                            ZStack {
                                Color.green.opacity(0.8)
                                Text("Canvas")
                                    .font(.title)
                            }
                        },
                        inspector: {
                            ZStack {
                                Color.blue.opacity(0.8)
                                Text("Inspector")
                                    .font(.title)
                            }
                        }
                    )
                    .frame(width: 400, height: 300)
                    .border(Color.gray, width: 1)
                }
            }
            
            // Migration Benefits
            VStack(alignment: .leading, spacing: 10) {
                Text("迁移到Framework的优势:")
                    .font(.headline)
                    .padding(.top)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("✅ 可复用的组件架构")
                    Text("✅ 灵活的配置选项")
                    Text("✅ 统一的API接口")
                    Text("✅ 内置主题支持")
                    Text("✅ 响应式布局管理")
                    Text("✅ 易于维护和扩展")
                }
                .font(.body)
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            
            Spacer()
        }
        .padding()
        .frame(minWidth: 900, minHeight: 700)
    }
}

// MARK: - Preview

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif