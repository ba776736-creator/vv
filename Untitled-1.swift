// AppStorePlus.swift
// SwiftUI single-file starter for "متجر تطبيقات بلس" (iPhone)
// Swift 5.7+, iOS 16+

import SwiftUI

// MARK: - Models
struct AppItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var subtitle: String
    var developer: String
    var rating: Double
    var category: String
    var description: String
    var iconURL: URL?
    var storeURL: URL?
}

// MARK: - Sample Data
extension AppItem {
    static let sample: [AppItem] = [
        AppItem(id: UUID(), name: "مذكرتي Plus", subtitle: "مفكرة سريعة وذكية", developer: "شركة ذكية", rating: 4.7, category: "أدوات", description: "مذكّرة سريعة مع تذكير ذكي، تزامن سحابي وواجهة جميلة.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com")),
        AppItem(id: UUID(), name: "صور جميلة", subtitle: "محرر صور محترف", developer: "ستوديو الصور", rating: 4.5, category: "تصوير", description: "فلترات وطبقات و أدوات تحرير متقدمة.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com")),
        AppItem(id: UUID(), name: "لعبة رحلة", subtitle: "مغامرة لا نهاية لها", developer: "FunDev", rating: 4.3, category: "ألعاب", description: "انطلق في مغامرة مليئة بالألغاز والمعارك.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com"))
    ]
}

// MARK: - ViewModel
@MainActor
class AppStoreViewModel: ObservableObject {
    @Published var apps: [AppItem] = []
    @Published var query: String = ""
    @Published var selectedCategory: String? = nil
    @Published var showAdmin: Bool = false

    var categories: [String] {
        let cats = Set(apps.map { $0.category })
        return Array(cats).sorted()
    }

    init() {
        loadSample()
    }

    func loadSample() {
        apps = AppItem.sample
    }

    func filteredApps() -> [AppItem] {
        apps.filter { item in
            (query.isEmpty || item.name.localizedCaseInsensitiveContains(query) || item.subtitle.localizedCaseInsensitiveContains(query)) &&
            (selectedCategory == nil || item.category == selectedCategory)
        }
    }

    // Placeholder for hooking to a real API
    func fetchAppsFromAPI() async {
        // Implement network call here. For now we keep sample data.
    }

    // Admin functions (local demonstration)
    func addApp(_ app: AppItem) {
        apps.insert(app, at: 0)
    }

    func removeApp(id: UUID) {
        apps.removeAll { $0.id == id }
    }
}

// MARK: - Views
struct ContentView: View {
    @StateObject var vm = AppStoreViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchBar(text: $vm.query)
                    .padding(.horizontal)
                    .padding(.top)

                CategoryScroll(categories: vm.categories, selected: $vm.selectedCategory)
                    .padding(.vertical, 8)

                List {
                    ForEach(vm.filteredApps()) { app in
                        NavigationLink(value: app) {
                            AppRow(app: app)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("متجر تطبيقات بلس")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { vm.showAdmin.toggle() }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $vm.showAdmin) {
                AdminView(vm: vm)
            }
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
        }
    }
}

struct AppRow: View {
    let app: AppItem
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: app.iconURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 64, height: 64)
                case .success(let img):
                    img
                        .resizable()
                        .frame(width: 64, height: 64)
                        .cornerRadius(12)
                case .failure:
                    Image(systemName: "app.fill")
                        .resizable()
                        .frame(width: 64, height: 64)
                        .cornerRadius(12)
                @unknown default:
                    EmptyView()
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(app.name).font(.headline)
                Text(app.subtitle).font(.subheadline).foregroundColor(.secondary)
                HStack(spacing: 6) {
                    Text(String(format: "%.1f", app.rating))
                        .font(.caption)
                    Image(systemName: "star.fill").font(.caption2)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct AppDetailView: View {
    let app: AppItem
    @Environment(\.openURL) var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    AsyncImage(url: app.iconURL) { img in
                        img.resizable()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 120, height: 120)
                    .cornerRadius(18)

                    VStack(alignment: .leading) {
                        Text(app.name).font(.title2).bold()
                        Text(app.developer).font(.subheadline).foregroundColor(.secondary)
                        HStack {
                            Text(String(format: "%.1f", app.rating))
                            Image(systemName: "star.fill")
                        }
                    }
                    Spacer()
                }

                Text(app.description).font(.body)

                if let url = app.storeURL {
                    Button(action: { openURL(url) }) {
                        Label("فتح في App Store", systemImage: "arrow.up.right.square")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.regularMaterial)
                            .cornerRadius(12)
                    }
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle(app.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - SearchBar
struct SearchBar: View {
    @Binding var text: String
    @State private var isEditing = false

    var body: some View {
        HStack {
            TextField("ابحث عن تطبيقات...", text: $text)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)
            if isEditing && !text.isEmpty {
                Button("مسح") { text = "" }
            }
        }
        .onTapGesture { isEditing = true }
    }
}

// MARK: - Category Scroll
struct CategoryScroll: View {
    let categories: [String]
    @Binding var selected: String?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: { selected = nil }) {
                    Text("الكل")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selected == nil ? .primary.opacity(0.2) : .clear)
                        .cornerRadius(10)
                }
                ForEach(categories, id: \.
self) { cat in
                    Button(action: { selected = cat }) {
                        Text(cat)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selected == cat ? .primary.opacity(0.2) : .clear)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Admin View (simple local editor)
struct AdminView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var vm: AppStoreViewModel

    @State private var name = ""
    @State private var subtitle = ""
    @State private var developer = ""
    @State private var category = ""
    @State private var description = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("إضافة تطبيق جديد")) {
                    TextField("اسم التطبيق", text: $name)
                    TextField("العنوان الفرعي", text: $subtitle)
                    TextField("المطوّر", text: $developer)
                    TextField("التصنيف", text: $category)
                    TextEditor(text: $description).frame(height: 120)

                    Button("إضافة") {
                        let app = AppItem(id: UUID(), name: name, subtitle: subtitle, developer: developer, rating: 0.0, category: category.isEmpty ? "عام" : category, description: description, iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com"))
                        vm.addApp(app)
                        clear()
                    }
                }

                Section(header: Text("تطبيقات")) {
                    ForEach(vm.apps) { app in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(app.name)
                                Text(app.developer).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                vm.removeApp(id: app.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("لوحة الإدارة")
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("إغلاق") { dismiss() } } }
        }
    }

    func clear() {
        name = ""; subtitle = ""; developer = ""; category = ""; description = ""
    }
}

// MARK: - App Entry
@main
struct AppStorePlusApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// End of file
// ...existing code...
struct AppItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var subtitle: String
    var developer: String
    var rating: Double
    var category: String
    var description: String
    var iconURL: URL?
    var storeURL: URL?
}
// ...existing code...
ForEach(categories, id: \.self) { cat in
    Button(action: { selected = cat }) {
        Text(cat)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selected == cat ? .primary.opacity(0.2) : .clear)
            .cornerRadius(10)
    }
}
// ...existing code...// ...existing code...
struct AppItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var subtitle: String
    var developer: String
    var rating: Double
    var category: String
    var description: String
    var iconURL: URL?
    var storeURL: URL?
}
// ...existing code...
struct CategoryScroll: View {
    let categories: [String]
    @Binding var selected: String?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: { selected = nil }) {
                    Text("الكل")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selected == nil ? .primary.opacity(0.2) : .clear)
                        .cornerRadius(10)
                }
                ForEach(categories, id: \.self) { cat in
                    Button(action: { selected = cat }) {
                        Text(cat)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selected == cat ? .primary.opacity(0.2) : .clear)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}
// ...existing code...// ...existing code...
import SwiftUI

// MARK: - Models
struct AppItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var subtitle: String
    var developer: String
    var rating: Double
    var category: String
    var description: String
    var iconURL: URL?
    var storeURL: URL?
}

// MARK: - Sample Data
extension AppItem {
    static let sample: [AppItem] = [
        AppItem(id: UUID(), name: "مذكرتي Plus", subtitle: "مفكرة سريعة وذكية", developer: "شركة ذكية", rating: 4.7, category: "أدوات", description: "مذكّرة سريعة مع تذكير ذكي، تزامن سحابي وواجهة جميلة.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com")),
        AppItem(id: UUID(), name: "صور جميلة", subtitle: "محرر صور محترف", developer: "ستوديو الصور", rating: 4.5, category: "تصوير", description: "فلترات وطبقات و أدوات تحرير متقدمة.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com")),
        AppItem(id: UUID(), name: "لعبة رحلة", subtitle: "مغامرة لا نهاية لها", developer: "FunDev", rating: 4.3, category: "ألعاب", description: "انطلق في مغامرة مليئة بالألغاز والمعارك.", iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com"))
    ]
}

// MARK: - ViewModel
@MainActor
class AppStoreViewModel: ObservableObject {
    @Published var apps: [AppItem] = []
    @Published var query: String = ""
    @Published var selectedCategory: String? = nil
    @Published var showAdmin: Bool = false

    var categories: [String] {
        let cats = Set(apps.map { $0.category })
        return Array(cats).sorted()
    }

    init() {
        loadSample()
    }

    func loadSample() {
        apps = AppItem.sample
    }

    func filteredApps() -> [AppItem] {
        apps.filter { item in
            (query.isEmpty || item.name.localizedCaseInsensitiveContains(query) || item.subtitle.localizedCaseInsensitiveContains(query)) &&
            (selectedCategory == nil || item.category == selectedCategory)
        }
    }

    func fetchAppsFromAPI() async { }

    func addApp(_ app: AppItem) {
        apps.insert(app, at: 0)
    }

    func removeApp(id: UUID) {
        apps.removeAll { $0.id == id }
    }
}

// MARK: - Views
struct ContentView: View {
    @StateObject var vm = AppStoreViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchBar(text: $vm.query)
                    .padding(.horizontal)
                    .padding(.top)

                CategoryScroll(categories: vm.categories, selected: $vm.selectedCategory)
                    .padding(.vertical, 8)

                List {
                    ForEach(vm.filteredApps()) { app in
                        NavigationLink(value: app) {
                            AppRow(app: app)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("متجر تطبيقات بلس")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { vm.showAdmin.toggle() }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $vm.showAdmin) {
                AdminView(vm: vm)
            }
            .navigationDestination(for: AppItem.self) { app in
                AppDetailView(app: app)
            }
        }
    }
}

struct AppRow: View {
    let app: AppItem
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: app.iconURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 64, height: 64)
                case .success(let img):
                    img
                        .resizable()
                        .frame(width: 64, height: 64)
                        .cornerRadius(12)
                case .failure:
                    Image(systemName: "app.fill")
                        .resizable()
                        .frame(width: 64, height: 64)
                        .cornerRadius(12)
                @unknown default:
                    EmptyView()
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(app.name).font(.headline)
                Text(app.subtitle).font(.subheadline).foregroundColor(.secondary)
                HStack(spacing: 6) {
                    Text(String(format: "%.1f", app.rating))
                        .font(.caption)
                    Image(systemName: "star.fill").font(.caption2)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct AppDetailView: View {
    let app: AppItem
    @Environment(\.openURL) var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    AsyncImage(url: app.iconURL) { img in
                        img.resizable()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 120, height: 120)
                    .cornerRadius(18)

                    VStack(alignment: .leading) {
                        Text(app.name).font(.title2).bold()
                        Text(app.developer).font(.subheadline).foregroundColor(.secondary)
                        HStack {
                            Text(String(format: "%.1f", app.rating))
                            Image(systemName: "star.fill")
                        }
                    }
                    Spacer()
                }

                Text(app.description).font(.body)

                if let url = app.storeURL {
                    Button(action: { openURL(url) }) {
                        Label("فتح في App Store", systemImage: "arrow.up.right.square")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.regularMaterial)
                            .cornerRadius(12)
                    }
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle(app.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - SearchBar
struct SearchBar: View {
    @Binding var text: String
    @State private var isEditing = false

    var body: some View {
        HStack {
            TextField("ابحث عن تطبيقات...", text: $text)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)
            if isEditing && !text.isEmpty {
                Button("مسح") { text = "" }
            }
        }
        .onTapGesture { isEditing = true }
    }
}

// MARK: - Category Scroll
struct CategoryScroll: View {
    let categories: [String]
    @Binding var selected: String?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: { selected = nil }) {
                    Text("الكل")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(selected == nil ? .primary.opacity(0.2) : .clear)
                        .cornerRadius(10)
                }
                ForEach(categories, id: \.self) { cat in
                    Button(action: { selected = cat }) {
                        Text(cat)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selected == cat ? .primary.opacity(0.2) : .clear)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Admin View
struct AdminView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var vm: AppStoreViewModel

    @State private var name = ""
    @State private var subtitle = ""
    @State private var developer = ""
    @State private var category = ""
    @State private var description = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("إضافة تطبيق جديد")) {
                    TextField("اسم التطبيق", text: $name)
                    TextField("العنوان الفرعي", text: $subtitle)
                    TextField("المطوّر", text: $developer)
                    TextField("التصنيف", text: $category)
                    TextEditor(text: $description).frame(height: 120)

                    Button("إضافة") {
                        let app = AppItem(id: UUID(), name: name, subtitle: subtitle, developer: developer, rating: 0.0, category: category.isEmpty ? "عام" : category, description: description, iconURL: URL(string: "https://via.placeholder.com/150"), storeURL: URL(string: "https://apps.apple.com"))
                        vm.addApp(app)
                        clear()
                    }
                }

                Section(header: Text("تطبيقات")) {
                    ForEach(vm.apps) { app in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(app.name)
                                Text(app.developer).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                vm.removeApp(id: app.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("لوحة الإدارة")
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("إغلاق") { dismiss() } } }
        }
    }

    func clear() {
        name = ""; subtitle = ""; developer = ""; category = ""; description = ""
    }
}

// MARK: - App Entry
@main
struct AppStorePlusApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
// ...existing code...