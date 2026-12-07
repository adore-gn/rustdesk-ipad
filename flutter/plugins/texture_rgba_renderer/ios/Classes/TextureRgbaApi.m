//
//  TextureRgbaApi.m
//  texture_rgba_renderer (iOS)
//

#import <Foundation/Foundation.h>
#if __has_include(<texture_rgba_renderer/texture_rgba_renderer-Swift.h>)
#import <texture_rgba_renderer/texture_rgba_renderer-Swift.h>
#else
#import "texture_rgba_renderer-Swift.h"
#endif

#if __cplusplus
extern "C" {
#endif

/// Exported C symbol called from Rust `VideoRenderer::on_rgba`.
/// Keep default visibility and `used` attribute so iOS Release builds do not strip it.
__attribute__((visibility("default"))) __attribute__((used))
void FlutterRgbaRendererPluginOnRgba(
    void* texture_rgba_ptr,
    const uint8_t* buffer,
    int len,
    int width,
    int height,
    int stride_align
) {
    if (texture_rgba_ptr == NULL || buffer == NULL || len <= 0) {
        return;
    }
    TextRgba* texture_rgba = (__bridge TextRgba *)(texture_rgba_ptr);
    [texture_rgba markFrameAvaliableRawWithBuffer:buffer
                                              len:len
                                            width:width
                                           height:height
                                     stride_align:stride_align];
}

#if __cplusplus
}
#endif
