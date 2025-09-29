import SwiftUI

// MARK: - Main Three Column Layout View

/// A customizable three-column layout view for macOS applications
public struct ThreeColumnLayoutView<NavigatorContent: View, CanvasContent: View, InspectorContent: View>: View {
    
    // MARK: - Properties
    
    private let navigatorContent: NavigatorContent
    private let canvasContent: CanvasContent
    private let inspectorContent: InspectorContent
    private let configuration: ThreeColumnLayoutConfiguration
    
    @ObservedObject public var visibilityManager: ColumnVisibilityManager
    public weak var delegate: ThreeColumnLayoutDelegate?
    
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    
    // MARK: - Initialization
    
    public init(
        configuration: ThreeColumnLayoutConfiguration = .default,
        visibilityManager: ColumnVisibilityManager = ColumnVisibilityManager(),
        @ViewBuilder navigator: () -> NavigatorContent,
        @ViewBuilder canvas: () -> CanvasContent,
        @ViewBuilder inspector: () -> InspectorContent
    ) {
        self.configuration = configuration
        self.visibilityManager = visibilityManager
        self.navigatorContent = navigator()
        self.canvasContent = canvas()
        self.inspectorContent = inspector()
    }
    
    // MARK: - Body
    
    public var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Navigator Column
            if visibilityManager.isNavigatorVisible {
                navigatorColumn
                    .frame(
                        minWidth: configuration.navigatorColumn.minWidth,
                        idealWidth: configuration.navigatorColumn.defaultWidth,
                        maxWidth: configuration.navigatorColumn.maxWidth
                    )
                    .background(configuration.theme.backgroundColor)
            }
        } detail: {
            // Canvas + Inspector Columns
            mainContentArea
        }
        .navigationSplitViewStyle(.balanced)
        .onReceive(visibilityManager.$isNavigatorVisible) { isVisible in
            delegate?.columnVisibilityDidChange(column: .navigator, isVisible: isVisible)
            updateColumnVisibility()
        }
        .onReceive(visibilityManager.$isInspectorVisible) { isVisible in
            delegate?.columnVisibilityDidChange(column: .inspector, isVisible: isVisible)
        }
    }
    
    // MARK: - Private Views
    
    private var navigatorColumn: some View {
        VStack(spacing: 0) {
            navigatorContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(configuration.theme.backgroundColor)
        .cornerRadius(configuration.theme.cornerRadius)
    }
    
    private var mainContentArea: some View {
        HSplitView {
            // Canvas Column
            canvasColumn
                .frame(
                    minWidth: configuration.canvasColumn.minWidth,
                    idealWidth: configuration.canvasColumn.defaultWidth
                )
            
            // Inspector Column
            if visibilityManager.isInspectorVisible {
                inspectorColumn
                    .frame(
                        minWidth: configuration.inspectorColumn.minWidth,
                        idealWidth: configuration.inspectorColumn.defaultWidth,
                        maxWidth: configuration.inspectorColumn.maxWidth
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .toolbar {
            if configuration.showsToolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        visibilityManager.toggleInspector()
                    }) {
                        Image(systemName: "sidebar.right")
                            .help("Toggle Inspector")
                    }
                }
            }
        }
    }
    
    private var canvasColumn: some View {
        VStack(spacing: 0) {
            canvasContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(configuration.theme.backgroundColor)
        .cornerRadius(configuration.theme.cornerRadius)
    }
    
    private var inspectorColumn: some View {
        VStack(spacing: 0) {
            inspectorContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(configuration.theme.backgroundColor)
        .cornerRadius(configuration.theme.cornerRadius)
    }
    
    // MARK: - Private Methods
    
    private func updateColumnVisibility() {
        withAnimation(.easeInOut(duration: configuration.animationDuration)) {
            if visibilityManager.isNavigatorVisible {
                columnVisibility = .all
            } else {
                columnVisibility = .detailOnly
            }
        }
    }
}

// MARK: - Convenience Initializers

public extension ThreeColumnLayoutView {
    /// Convenience initializer with default empty views
    init(configuration: ThreeColumnLayoutConfiguration = .default) where NavigatorContent == EmptyView, CanvasContent == EmptyView, InspectorContent == EmptyView {
        self.init(
            configuration: configuration,
            navigator: { EmptyView() },
            canvas: { EmptyView() },
            inspector: { EmptyView() }
        )
    }
}

// MARK: - Preview Support

#if DEBUG
struct ThreeColumnLayoutView_Previews: PreviewProvider {
    static var previews: some View {
        ThreeColumnLayoutView(
            navigator: {
                VStack {
                    Text("Navigator")
                        .font(.title2)
                        .padding()
                    List(1..<20) { item in
                        Text("Item \(item)")
                    }
                }
                .background(Color.yellow.opacity(0.3))
            },
            canvas: {
                VStack {
                    Text("Canvas")
                        .font(.title)
                        .padding()
                    Spacer()
                    Text("Main content area")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .background(Color.green.opacity(0.3))
            },
            inspector: {
                VStack {
                    Text("Inspector")
                        .font(.title2)
                        .padding()
                    Form {
                        Section("Properties") {
                            TextField("Name", text: .constant(""))
                            TextField("Value", text: .constant(""))
                        }
                    }
                    .padding()
                }
                .background(Color.blue.opacity(0.3))
            }
        )
        .frame(minWidth: 800, minHeight: 600)
    }
}
#endif