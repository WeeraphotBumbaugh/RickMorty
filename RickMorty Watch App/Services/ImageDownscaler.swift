//
//  ImageDownscaler.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/4/25.
//

import UIKit
import ImageIO
import MobileCoreServices

enum ImageDownscaler {
    static func downscale(data: Data, maxDimension: CGFloat = 200) -> Data? {
        let opts: [CFString: Any] = [kCGImageSourceShouldCache: false]
        guard let src = CGImageSourceCreateWithData(data as CFData, opts as CFDictionary) else { return nil }
        let props: [CFString: Any] = [
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxDimension)
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, props as CFDictionary) else { return nil }
        let ui = UIImage(cgImage: cg)
        return ui.jpegData(compressionQuality: 0.75)
    }
}
