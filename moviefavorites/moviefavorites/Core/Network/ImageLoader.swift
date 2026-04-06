import SwiftUI

final class ImageCache {
    static let shared: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
        return cache
    }()
}

struct CachedAsyncImage: View {
    let url: URL?

    @State private var image: UIImage?
    @State private var hasFailed: Bool = false
    @State private var task: Task<Void, Never>?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .transition(.opacity)
            } else if url == nil || hasFailed {
                Color.gray.opacity(0.2)
            } else {
                ZStack {
                    Color.gray.opacity(0.2)
                    ProgressView()
                }
            }
        }
        .onChange(of: url) { _ in
            image = nil
            hasFailed = false
        }
        .task(id: url) {
            task?.cancel()

            task = Task {
                await loadImage()
            }
        }
        .onDisappear {
            task?.cancel()
        }
    }

    @MainActor
    private func loadImage() async {
        guard let url else {
            image = nil
            return
        }
        hasFailed = false

        if let cached = ImageCache.shared.object(forKey: url as NSURL) {
            image = cached
            return
        }

        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .returnCacheDataElseLoad

            let (data, _) = try await URLSession.shared.data(for: request)
            if Task.isCancelled { return }
            guard let uiImage = UIImage(data: data) else {
                hasFailed = true
                return
            }
            ImageCache.shared.setObject(uiImage, forKey: url as NSURL)
            withAnimation(.easeIn(duration: 0.2)) {
                image = uiImage
            }
        } catch {
            hasFailed = true
        }
    }
}
