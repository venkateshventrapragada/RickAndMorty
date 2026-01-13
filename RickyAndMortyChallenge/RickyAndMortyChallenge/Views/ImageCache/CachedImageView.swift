//
//  CachedImageView.swift
//  RickyAndMortyChallenge
//
//  Created by Venkatesh Ventrapragada on 1/13/26.
//

import SwiftUI
import UIKit

final class ImageCache {
    static let shared = ImageCache()
    private let memoryCache = NSCache<NSString, UIImage>()
    private let urlCache = URLCache.shared

    func image(forKey key: String) -> UIImage? {
        if let mem = memoryCache.object(forKey: key as NSString) {
            return mem
        }
        if let url = URL(string: key) {
            let request = URLRequest(url: url)
            if let cached = urlCache.cachedResponse(for: request), let img = UIImage(data: cached.data) {
                memoryCache.setObject(img, forKey: key as NSString)
                return img
            }
        }
        return nil
    }

    func setImage(_ image: UIImage, forKey key: String, response: CachedURLResponse? = nil) {
        memoryCache.setObject(image, forKey: key as NSString)
        if let response = response, let url = URL(string: key) {
            let request = URLRequest(url: url)
            urlCache.storeCachedResponse(response, for: request)
        }
    }
}

struct CachedImageView: View {
    let urlString: String
    var contentMode: ContentMode = .fill
    var placeholderHeight: CGFloat? = nil

    @State private var uiImage: UIImage?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let image = uiImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .frame(height: placeholderHeight)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .frame(height: placeholderHeight)
            }
        }
        .task(id: urlString) {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard !urlString.isEmpty else { return }
        if let cached = ImageCache.shared.image(forKey: urlString) {
            self.uiImage = cached
            return
        }
        guard let url = URL(string: urlString) else { return }
        isLoading = true
        let request = URLRequest(url: url)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let img = UIImage(data: data) {
                let cachedResponse = CachedURLResponse(response: response, data: data)
                ImageCache.shared.setImage(img, forKey: urlString, response: cachedResponse)
                await MainActor.run { self.uiImage = img }
            }
        } catch {
        }
        isLoading = false
    }
}
