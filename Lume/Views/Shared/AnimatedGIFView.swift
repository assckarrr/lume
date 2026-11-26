import SwiftUI

// MARK: - Animated GIF View
// Downloads all animation frames and cycles through them like a GIF.

struct AnimatedGIFView: View {
    let frames: [URL]
    let exerciseId: String

    @State private var loadedFrames: [UIImage] = []
    @State private var currentIndex = 0
    @State private var isLoading = true
    @State private var animationTask: Task<Void, Never>? = nil

    private let cacheDir: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ExerciseGIFs")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    var body: some View {
        Group {
            if !loadedFrames.isEmpty {
                GeometryReader { geo in
                    Image(uiImage: loadedFrames[currentIndex])
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width)
                }
            } else if isLoading {
                ShimmerView()
            } else {
                placeholderView
            }
        }
        .clipped()
        .task(id: exerciseId) {
            await loadFrames()
        }
        .onDisappear {
            animationTask?.cancel()
            animationTask = nil
        }
    }

    private var placeholderView: some View {
        ZStack {
            Color(.systemGray5)
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 48))
                .foregroundStyle(Color("DL").opacity(0.4))
        }
    }

    // MARK: - Animation

    private func startAnimation() {
        animationTask?.cancel()
        guard loadedFrames.count > 1 else { return }
        animationTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(0.8))
                if Task.isCancelled { break }
                let count = loadedFrames.count
                guard count > 1 else { break }
                await MainActor.run {
                    if loadedFrames.count > 1 {
                        currentIndex = (currentIndex + 1) % loadedFrames.count
                    }
                }
            }
        }
    }

    // MARK: - Loading

    private func loadFrames() async {
        animationTask?.cancel()
        animationTask = nil
        isLoading = true
        loadedFrames = []
        currentIndex = 0

        var images: [UIImage] = []
        for (i, frameURL) in frames.enumerated() {
            if let img = cachedFrame(index: i) {
                images.append(img)
            } else if let img = await downloadFrame(frameURL, index: i) {
                images.append(img)
            }
        }

        loadedFrames = images
        isLoading = false
        if !images.isEmpty {
            startAnimation()
        }
    }

    private func cachedFrame(index: Int) -> UIImage? {
        // Check new per-frame cache key, then legacy single-file key for frame 0
        let frameFile = cacheDir.appendingPathComponent("\(exerciseId)_f\(index).jpg")
        if let data = try? Data(contentsOf: frameFile), let img = UIImage(data: data) {
            return img
        }
        if index == 0 {
            let legacy = cacheDir.appendingPathComponent("\(exerciseId).jpg")
            if let data = try? Data(contentsOf: legacy), let img = UIImage(data: data) {
                return img
            }
        }
        return nil
    }

    private func downloadFrame(_ url: URL, index: Int) async -> UIImage? {
        guard let (tempURL, response) = try? await URLSession.shared.download(from: url),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        let dest = cacheDir.appendingPathComponent("\(exerciseId)_f\(index).jpg")
        try? FileManager.default.moveItem(at: tempURL, to: dest)
        if let data = try? Data(contentsOf: dest) { return UIImage(data: data) }
        return nil
    }
}

// MARK: - Shimmer Placeholder

struct ShimmerView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(.systemGray5), location: phase - 0.3),
                        .init(color: Color(.systemGray4), location: phase),
                        .init(color: Color(.systemGray5), location: phase + 0.3)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1.3
                }
            }
    }
}
