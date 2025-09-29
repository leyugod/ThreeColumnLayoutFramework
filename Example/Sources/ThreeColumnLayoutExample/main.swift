import SwiftUI
import ThreeColumnLayout

@main
struct ThreeColumnLayoutExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
    }
}

struct ContentView: View {
    @StateObject private var visibilityManager = ColumnVisibilityManager()
    
    // Sample data
    @State private var selectedItem: SampleItem?
    private let sampleItems = SampleItem.sampleData
    
    var body: some View {
        ThreeColumnLayoutView(
            configuration: .default,
            visibilityManager: visibilityManager,
            navigator: {
                NavigatorView(
                    items: sampleItems,
                    selectedItem: $selectedItem
                )
            },
            canvas: {
                CanvasView(selectedItem: selectedItem)
            },
            inspector: {
                InspectorView(selectedItem: selectedItem)
            }
        )
        .frame(minWidth: 800, minHeight: 600)
    }
}

// MARK: - Sample Data Model

struct SampleItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let type: ItemType
    let description: String
    let properties: [String: String]
    
    enum ItemType: String, CaseIterable {
        case document = "Document"
        case image = "Image"
        case folder = "Folder"
        case code = "Code"
        
        var iconName: String {
            switch self {
            case .document: return "doc.text"
            case .image: return "photo"
            case .folder: return "folder"
            case .code: return "curlybraces"
            }
        }
    }
    
    static let sampleData: [SampleItem] = [
        SampleItem(
            name: "Welcome Document",
            type: .document,
            description: "A welcome document for new users",
            properties: ["Size": "2.3 KB", "Modified": "Today", "Type": "Text"]
        ),
        SampleItem(
            name: "Project Images",
            type: .folder,
            description: "Folder containing project images",
            properties: ["Items": "15", "Size": "45.2 MB", "Modified": "Yesterday"]
        ),
        SampleItem(
            name: "Screenshot.png",
            type: .image,
            description: "Application screenshot",
            properties: ["Size": "1.2 MB", "Dimensions": "1920x1080", "Format": "PNG"]
        ),
        SampleItem(
            name: "main.swift",
            type: .code,
            description: "Main application entry point",
            properties: ["Lines": "156", "Size": "4.1 KB", "Language": "Swift"]
        ),
        SampleItem(
            name: "Configuration",
            type: .folder,
            description: "Application configuration files",
            properties: ["Items": "8", "Size": "12.5 KB", "Modified": "2 days ago"]
        )
    ]
}

// MARK: - Navigator View

struct NavigatorView: View {
    let items: [SampleItem]
    @Binding var selectedItem: SampleItem?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Navigator")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button(action: {}) {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderless)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Content List
            List(items, selection: $selectedItem) { item in
                NavigatorItemView(item: item)
                    .tag(item)
            }
            .listStyle(.sidebar)
        }
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct NavigatorItemView: View {
    let item: SampleItem
    
    var body: some View {
        HStack {
            Image(systemName: item.type.iconName)
                .foregroundColor(.accentColor)
                .frame(width: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 13))
                Text(item.type.rawValue)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Canvas View

struct CanvasView: View {
    let selectedItem: SampleItem?
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Text("Canvas")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                
                HStack {
                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    Button(action: {}) {
                        Image(systemName: "gear")
                    }
                }
                .buttonStyle(.borderless)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Main Content
            if let item = selectedItem {
                ItemDetailView(item: item)
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Select an item from the navigator")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("Choose an item from the navigator to view its details here")
                        .font(.body)
                        .foregroundColor(Color.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(NSColor.textBackgroundColor))
    }
}

struct ItemDetailView: View {
    let item: SampleItem
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Item Header
                HStack {
                    Image(systemName: item.type.iconName)
                        .font(.system(size: 32))
                        .foregroundColor(.accentColor)
                    
                    VStack(alignment: .leading) {
                        Text(item.name)
                            .font(.title)
                        Text(item.type.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                Divider()
                
                // Description
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.headline)
                    Text(item.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                // Content Preview
                VStack(alignment: .leading, spacing: 8) {
                    Text("Preview")
                        .font(.headline)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 200)
                        .overlay(
                            VStack {
                                Image(systemName: item.type.iconName)
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary)
                                Text("Content preview would appear here")
                                    .font(.caption)
                                    .foregroundColor(Color.secondary)
                            }
                        )
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

// MARK: - Inspector View

struct InspectorView: View {
    let selectedItem: SampleItem?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Inspector")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Content
            if let item = selectedItem {
                ItemPropertiesView(item: item)
            } else {
                VStack {
                    Spacer()
                    Text("No Selection")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Select an item to view its properties")
                        .font(.caption)
                        .foregroundColor(Color.secondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct ItemPropertiesView: View {
    let item: SampleItem
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Basic Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Basic Information")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        PropertyRow(label: "Name", value: item.name)
                        PropertyRow(label: "Type", value: item.type.rawValue)
                        PropertyRow(label: "ID", value: item.id.uuidString.prefix(8) + "...")
                    }
                }
                
                Divider()
                
                // Properties
                VStack(alignment: .leading, spacing: 8) {
                    Text("Properties")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(item.properties.keys.sorted()), id: \.self) { key in
                            PropertyRow(label: key, value: item.properties[key] ?? "")
                        }
                    }
                }
                
                Divider()
                
                // Actions
                VStack(alignment: .leading, spacing: 8) {
                    Text("Actions")
                        .font(.headline)
                    
                    VStack(spacing: 8) {
                        Button("Open") {}
                            .buttonStyle(.borderedProminent)
                        Button("Duplicate") {}
                            .buttonStyle(.bordered)
                        Button("Delete") {}
                            .buttonStyle(.bordered)
                            .foregroundColor(.red)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

struct PropertyRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .leading)
            Text(value)
                .font(.caption)
                .lineLimit(1)
            Spacer()
        }
    }
}