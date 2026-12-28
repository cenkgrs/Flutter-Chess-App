Pod::Spec.new do |s|
  s.name             = 'patricia'
  s.version          = '5.1.0'
  s.summary          = 'The Patricia chess engine, embedded in ROK.'
  s.homepage         = 'https://github.com/Adam-Kulju/Patricia'
  s.license          = { :file => '../LICENSE', :type => 'MIT' }
  s.author           = 'Adam Kulju'
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.library          = 'c++'
  # The network files are embedded by the assembler, which looks for them on
  # the header search path. The engine is optimized in debug builds as well:
  # without it a search is too slow to play against.
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++20',
    'CLANG_CXX_LIBRARY' => 'libc++',
    'HEADER_SEARCH_PATHS' => '$(inherited) "${PODS_TARGET_SRCROOT}/../src"',
    'GCC_OPTIMIZATION_LEVEL' => '3',
    'GCC_WARN_INHIBIT_ALL_WARNINGS' => 'YES',
    'OTHER_CPLUSPLUSFLAGS' => '$(inherited) -O3 -ffast-math -DNDEBUG -I"${PODS_TARGET_SRCROOT}/../src"'
  }
  s.swift_version = '5.0'
end
