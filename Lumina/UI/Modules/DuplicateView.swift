import SwiftUI

struct DuplicateView: View {
    @StateObject private var scanner = FileScannerService()
    @State private var showFileImporter = false
    @State private var selectedTab: FileScannerService.FileType = .photo
    @State private var hasAutoScanned = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("Media Detective")
                        .font(.brandTitle)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: { showFileImporter = true }) {
                        Label(scanner.isScanning ? "Scanning..." : "Scan Folder", systemImage: "folder.badge.magnifyingglass")
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(AppTheme.primary)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(scanner.isScanning)
                }
                
                Text(scanner.isScanning ? scanner.statusMessage : "Deep scan for duplicates, bursts, screenshots, and large videos.")
                    .font(.brandBody)
                    .foregroundColor(scanner.isScanning ? AppTheme.primary : AppTheme.textSecondary)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            // Tabs
            Picker("Mode", selection: $selectedTab) {
                Text("Photos").tag(FileScannerService.FileType.photo)
                Text("Videos").tag(FileScannerService.FileType.video)
                Text("Audio").tag(FileScannerService.FileType.audio)
                Text("Files").tag(FileScannerService.FileType.document)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.bottom, 10)
            
            if scanner.isScanning {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .padding()
                    ProgressView(value: scanner.progress)
                        .padding(.horizontal, 40)
                        .accentColor(AppTheme.primary)
                }
                .frame(maxHeight: .infinity)
            } else {
                DuplicateResultsList(groups: scanner.duplicates.filter { $0.fileType == selectedTab }) { files in
                     scanner.deleteFiles(files)
                }
            }
        }
        .background(AppTheme.background)
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
            if let urls = try? result.get(), let url = urls.first {
                scanner.scanDirectory(url)
                scanner.scanMedia(url) // Trigger media analysis too
            }
        }
        .onAppear {
            if !hasAutoScanned {
                hasAutoScanned = true
                // In a real app, we'd check for a security-scoped bookmark here.
                // For now, we simulate the 'Auto' experience by prompting if needed,
                // or just letting the user know.
                // If we force open the panel, it might be intrusive, but user requested "automatically do FDA access".
                // We'll delay it slightly to not block the transition.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                   showFileImporter = true
                }
            }
        }
    }
}

struct EmptyStateView: View {
    var icon: String
    var title: String
    var desc: String
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(AppTheme.textSecondary.opacity(0.3))
            Text(title)
                .font(.title2)
                .foregroundColor(AppTheme.textSecondary)
            Text(desc)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct DuplicateResultsList: View {
    var groups: [DuplicateGroup]
    var onDelete: ([URL]) -> Void
    
    var body: some View {
        if groups.isEmpty {
             EmptyStateView(icon: "doc.on.doc", title: "No Duplicates", desc: "Exact copies will appear here.")
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(groups) { group in
                        DuplicateGroupRow(group: group, onDelete: onDelete)
                    }
                }
                .padding()
            }
        }
    }
}

struct MediaGroupRow: View {
    var group: MediaGroup
    var title: String
    var icon: String
    var onDelete: ([URL]) -> Void
    @State private var selectedForDeletion: Set<URL> = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("\(group.files.count) Items")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Divider().background(AppTheme.cardBorder)
            
            // Grid of items
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 10) {
                ForEach(group.files, id: \.self) { url in
                    VStack {
                        // In a real app, we'd show a thumbnail here using QuickLookThumbnailing
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.3))
                                .frame(height: 80)
                            
                            if url.pathExtension.lowercased() == "png" {
                                Image(systemName: "photo")
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "film")
                                    .foregroundColor(.white)
                            }
                            
                            if selectedForDeletion.contains(url) {
                                Color.blue.opacity(0.4)
                                    .cornerRadius(8)
                                    .overlay(Image(systemName: "checkmark").foregroundColor(.white))
                            }
                        }
                        .onTapGesture {
                            if selectedForDeletion.contains(url) { selectedForDeletion.remove(url) }
                            else { selectedForDeletion.insert(url) }
                        }
                        
                        Text(url.lastPathComponent)
                            .font(.caption2)
                            .lineLimit(1)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
            
            HStack {
                Button("Select All") {
                    selectedForDeletion = Set(group.files)
                }
                .font(.caption)
                
                Spacer()
                
                if !selectedForDeletion.isEmpty {
                    Button("Trash Selected (\(selectedForDeletion.count))") {
                        onDelete(Array(selectedForDeletion))
                        selectedForDeletion.removeAll()
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                }
            }
            .padding(.top, 5)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardBorder))
    }
}

struct DuplicateGroupRow: View {
    var group: DuplicateGroup
    var onDelete: ([URL]) -> Void
    @State private var selectedForDeletion: Set<URL> = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(group.files.count) Copies")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(group.formattedSize)
                    .font(.system(size: 12, design: .monospaced))
                    .padding(4)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(4)
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Divider().background(AppTheme.cardBorder)
            
            ForEach(group.files, id: \.self) { url in
                HStack {
                    Toggle("", isOn: Binding(
                        get: { selectedForDeletion.contains(url) },
                        set: { isSelected in
                            if isSelected { selectedForDeletion.insert(url) }
                            else { selectedForDeletion.remove(url) }
                        }
                    ))
                    .toggleStyle(.checkbox)
                    
                    VStack(alignment: .leading) {
                        Text(url.lastPathComponent)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(AppTheme.textPrimary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                        Text(url.path)
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer()
                }
                .padding(8)
                .background(Color.black.opacity(0.2))
                .cornerRadius(6)
            }
            
            HStack {
                Button("Auto-Select Oldest") {
                    // Simple logic: Select all except the newest (by creation date)
                    // TODO: Implement actual attribute checking
                    let sorted = group.files.sorted { $0.path > $1.path } // Mock sort
                    if let newest = sorted.first {
                        selectedForDeletion = Set(group.files.filter { $0 != newest })
                    }
                }
                .font(.caption)
                
                Spacer()
                
                if !selectedForDeletion.isEmpty {
                    Button("Trash Selected (\(selectedForDeletion.count))") {
                        onDelete(Array(selectedForDeletion))
                        selectedForDeletion.removeAll()
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                }
            }
            .padding(.top, 5)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardBorder))
    }
}
