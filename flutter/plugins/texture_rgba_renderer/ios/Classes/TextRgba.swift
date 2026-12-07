//
//  TextRgba.swift
//  texture_rgba_renderer (iOS)
//

import Foundation
import Flutter
import CoreVideo

@objc public class TextRgba: NSObject, FlutterTexture {
    public var textureId: Int64 = -1
    private var registry: FlutterTextureRegistry?
    private var data: CVPixelBuffer?
    private var pixelBufferPool: CVPixelBufferPool?
    private var poolWidth: Int = 0
    private var poolHeight: Int = 0
    private var poolAlign: Int = 0
    private var width: Int = 0
    private var height: Int = 0
    private let queue = DispatchQueue(label: "text_rgba_sync_queue")

    public static func new(registry: FlutterTextureRegistry?) -> TextRgba {
        let textRgba = TextRgba()
        textRgba.registry = registry
        textRgba.textureId = registry?.register(textRgba) ?? -1
        return textRgba
    }

    public func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
        queue.sync {
            guard let pixelBuffer = data else {
                return nil
            }
            return Unmanaged.passRetained(pixelBuffer)
        }
    }

    private func _markFrameAvaliable(
        buffer: UnsafePointer<UInt8>,
        len: Int,
        width: Int,
        height: Int,
        stride_align: Int
    ) -> Bool {
        guard width > 0, height > 0, len > 0 else {
            return false
        }
        var pixelBufferCopy: CVPixelBuffer?
        let align = stride_align > 0 ? stride_align : 64
        if pixelBufferPool == nil || poolWidth != width || poolHeight != height || poolAlign != align {
            pixelBufferPool = nil
            let poolAttrs: [String: Any] = [
                kCVPixelBufferPoolMinimumBufferCountKey as String: 3
            ]
            let bufferAttrs: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height,
                kCVPixelBufferIOSurfacePropertiesKey as String: [:],
                kCVPixelBufferMetalCompatibilityKey as String: true,
                kCVPixelBufferBytesPerRowAlignmentKey as String: align
            ]
            var newPool: CVPixelBufferPool?
            if CVPixelBufferPoolCreate(
                kCFAllocatorDefault,
                poolAttrs as CFDictionary,
                bufferAttrs as CFDictionary,
                &newPool
            ) == kCVReturnSuccess {
                pixelBufferPool = newPool
                poolWidth = width
                poolHeight = height
                poolAlign = align
            }
        }
        var result: CVReturn = kCVReturnError
        if let pool = pixelBufferPool {
            result = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixelBufferCopy)
        }
        if result != kCVReturnSuccess || pixelBufferCopy == nil {
            let dict: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferIOSurfacePropertiesKey as String: [:],
                kCVPixelBufferMetalCompatibilityKey as String: true,
                kCVPixelBufferBytesPerRowAlignmentKey as String: align
            ]
            result = CVPixelBufferCreate(
                kCFAllocatorDefault,
                width,
                height,
                kCVPixelFormatType_32BGRA,
                dict as CFDictionary,
                &pixelBufferCopy
            )
        }
        guard result == kCVReturnSuccess, let pb = pixelBufferCopy else {
            return false
        }

        CVPixelBufferLockBaseAddress(pb, [])
        if let dstBase = CVPixelBufferGetBaseAddress(pb) {
            let dstBytesPerRow = CVPixelBufferGetBytesPerRow(pb)
            let srcBytesPerRow = len / height
            if dstBytesPerRow == srcBytesPerRow && dstBytesPerRow * height <= len {
                memcpy(dstBase, buffer, dstBytesPerRow * height)
            } else {
                let copyBytes = min(dstBytesPerRow, srcBytesPerRow)
                for row in 0..<height {
                    memcpy(
                        dstBase.advanced(by: row * dstBytesPerRow),
                        buffer.advanced(by: row * srcBytesPerRow),
                        copyBytes
                    )
                }
            }
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        self.data = pb
        self.width = width
        self.height = height
        if textureId != -1 && self.data != nil {
            registry?.textureFrameAvailable(textureId)
            return true
        } else {
            return false
        }
    }

    @objc public func markFrameAvaliableRaw(
        buffer: UnsafePointer<UInt8>,
        len: Int,
        width: Int,
        height: Int,
        stride_align: Int
    ) -> Bool {
        queue.sync {
            _markFrameAvaliable(
                buffer: buffer,
                len: len,
                width: width,
                height: height,
                stride_align: stride_align
            )
        }
    }

    @objc public func markFrameAvaliable(
        data: Data,
        width: Int,
        height: Int,
        stride_align: Int
    ) -> Bool {
        data.withUnsafeBytes { buffer in
            guard let base = buffer.baseAddress else { return false }
            return markFrameAvaliableRaw(
                buffer: base.assumingMemoryBound(to: UInt8.self),
                len: data.count,
                width: width,
                height: height,
                stride_align: stride_align
            )
        }
    }
}
