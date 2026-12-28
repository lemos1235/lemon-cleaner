# Uncomment the next line to define a global platform for your project
#source 'https://github.com/CocoaPods/Specs.git'

platform :osx, '12.0'

install! 'cocoapods', :disable_input_output_paths => true

workspace 'Lemon'

project 'Lemon.xcodeproj'
project 'Tools/LemonDaemon/LemonDaemon.xcodeproj'

#use_frameworks!
def available_pods
    pod 'QMUICommon',:path => './localPod/QMUICommon'
    pod 'QMCoreFunction',:path => './localPod/QMCoreFunction'
    pod 'Masonry', '= 1.1.0'
    pod 'FMDB', '= 2.7.5'
    pod 'LemonFileManager',:path => './localPod/LemonFileManager'
end
target 'Lemon' do
   use_frameworks!
   inherit! :search_paths
  project 'Lemon.xcodeproj'
  available_pods
  pod 'LemonSpaceAnalyse',:path => './localPod/LemonSpaceAnalyse'
  pod 'LemonBigOldFile',:path => './localPod/LemonBigOldFile'
  pod 'LemonPhotoClean',:path => './localPod/LemonPhotoClean'
  pod 'LemonDuplicateFile',:path => './localPod/LemonDuplicateFile'
  pod 'LemonPrivacyClean',:path => './localPod/LemonPrivacyClean'
end

target 'LemonDaemon' do
    inherit! :search_paths
    project 'Tools/LemonDaemon/LemonDaemon.xcodeproj'
end

target 'LemonClener' do
    use_frameworks!
    inherit! :search_paths
    project 'LemonClener/LemonClener.xcodeproj'
    available_pods
end

post_install do |installer_representation|
    installer_representation.pods_project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['ARCHS'] = 'arm64'
            config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
            config.build_settings['MACOSX_DEPLOYMENT_TARGET'] = '12.0'
            if config.name == 'Release'
                # 减小体积：优化尺寸、去除死代码与符号
                config.build_settings['GCC_OPTIMIZATION_LEVEL'] = 's'
                config.build_settings['SWIFT_OPTIMIZATION_LEVEL'] = '-Osize'
                config.build_settings['LLVM_LTO'] = 'YES_THIN'
                config.build_settings['DEAD_CODE_STRIPPING'] = 'YES'
                config.build_settings['DEPLOYMENT_POSTPROCESSING'] = 'YES'
                config.build_settings['STRIP_INSTALLED_PRODUCT'] = 'YES'
                config.build_settings['STRIP_STYLE'] = 'non-global'
                config.build_settings['ASSETCATALOG_COMPILER_OPTIMIZATION'] = 'space'
                # 允许把框架代码并入主程序，见下方 merge_frameworks
                config.build_settings['MERGEABLE_LIBRARY'] = 'YES'
            end
            config.build_settings['CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES'] = 'YES'
        end
    end

    # Release 版把所有框架的代码并入主程序，运行时不再加载任何第三方动态库，
    # 这样就不需要 disable-library-validation，别的程序无法靠替换框架冒充本 App 连接守护进程。
    # 框架包本身仍会内嵌，只提供图片、xib 和多语言资源。
    names = installer_representation.pod_targets.map(&:product_module_name)
    xcconfig = File.join(installer_representation.sandbox.root, 'Target Support Files/Pods-Lemon/Pods-Lemon.release.xcconfig')
    content = File.read(xcconfig)
    names.each { |name| content.gsub!(%(-framework "#{name}"), "-Wl,-merge_framework,#{name}") }
    File.write(xcconfig, content)
end
