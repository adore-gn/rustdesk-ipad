#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint texture_rgba_renderer.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'texture_rgba_renderer'
  s.version          = '0.0.16'
  s.summary          = 'A Flutter plugin for rendering BGRA/RGBA buffers via CVPixelBuffer textures on iOS.'
  s.description      = <<-DESC
A Flutter plugin for rendering BGRA/RGBA buffers via CVPixelBuffer textures on iOS.
                       DESC
  s.homepage         = 'https://github.com/rustdesk-org/flutter_texture_rgba_renderer'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'RustDesk' => 'info@rustdesk.com' }

  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.frameworks       = 'VideoToolbox', 'CoreMedia', 'CoreVideo'
  s.platform         = :ios, '12.0'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386'
  }
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '$(inherited) -Wl,-u,_FlutterRgbaRendererPluginOnRgba'
  }
  s.swift_version = '5.0'
end
