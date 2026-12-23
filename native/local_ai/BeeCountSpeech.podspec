Pod::Spec.new do |s|
  s.name = 'BeeCountSpeech'
  s.version = '1.0.0'
  s.summary = 'BeeCount on-device speech recognition bridge'
  s.homepage = 'https://github.com/TNT-Likely/BeeCount'
  s.license = { :type => 'Apache-2.0', :file => 'artifacts/speech/sherpa-onnx-LICENSE.txt' }
  s.author = 'BeeCount'
  s.source = { :git => 'https://github.com/TNT-Likely/BeeCount.git' }
  s.ios.deployment_target = '15.5'
  s.source_files = 'local_speech.cpp'
  s.vendored_frameworks = 'artifacts/speech/ios/SherpaOnnxC.xcframework'
  s.resources = 'artifacts/speech/*-LICENSE.txt', 'artifacts/speech/*-ThirdPartyNotices.txt'
  s.pod_target_xcconfig = {
    'HEADER_SEARCH_PATHS' => '$(inherited) "$(PODS_TARGET_SRCROOT)/artifacts/speech/include"',
    'OTHER_LDFLAGS' => '$(inherited) -framework "SherpaOnnxC"',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17'
  }
end
