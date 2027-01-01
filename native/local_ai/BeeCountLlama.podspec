Pod::Spec.new do |s|
  s.name = 'BeeCountLlama'
  s.version = '1.0.0'
  s.summary = 'BeeCount on-device text and vision inference bridge'
  s.homepage = 'https://github.com/TNT-Likely/BeeCount'
  s.license = { :type => 'MIT', :file => 'artifacts/llama.cpp-LICENSE.txt' }
  s.author = 'BeeCount'
  s.source = { :git => 'https://github.com/TNT-Likely/BeeCount.git' }
  s.ios.deployment_target = '15.5'
  s.vendored_frameworks = 'artifacts/ios/BeeCountLlama.xcframework'
end
