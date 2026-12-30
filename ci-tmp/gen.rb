require 'xcodeproj'
root, tests = ARGV
Dir.chdir(root)
p = Xcodeproj::Project.new('Jalsa.xcodeproj', false, 56)
p.root_object.development_region='ar'; p.root_object.known_regions=%w[ar en Base]
p.root_object.attributes={'LastUpgradeCheck'=>'2600','LastSwiftUpdateCheck'=>'2600','BuildIndependentTargetsInParallel'=>'1'}
t = p.new_target(:application,'Jalsa',:ios,'15.0',nil,:swift)
t.frameworks_build_phase.files.to_a.each{|f| f.remove_from_project}
p.files.select{|f| f.path.to_s.end_with?('Foundation.framework')}.each(&:remove_from_project)
p.main_group['Frameworks']&.remove_from_project
g = p.main_group.new_group('Jalsa','Jalsa')
%w[AppDelegate GameViewController BundledSiteHandler HapticsHandler].each{|n| t.add_file_references([g.new_file("#{n}.swift")])}
t.add_resources([g.new_file('Assets.xcassets')]); g.new_file('Info.plist')
x=g.new_file('PrivacyInfo.xcprivacy'); x.last_known_file_type='text.xml'; t.add_resources([x])
v=g.new_variant_group('InfoPlist.strings')
%w[ar en].each{|l| r=v.new_file("#{l}.lproj/InfoPlist.strings"); r.name=l}
t.add_resources([v])
w=p.main_group.new_group('Web','..')
%w[index.html privacy.html en fonts icons].each{|n| r=w.new_file(n); r.last_known_file_type=n.include?('.') ? 'text.html' : 'folder'; t.add_resources([r])}
p.build_configurations.each{|c| c.build_settings.merge!('SDKROOT'=>'iphoneos','SWIFT_VERSION'=>'5.0','IPHONEOS_DEPLOYMENT_TARGET'=>'15.0','TARGETED_DEVICE_FAMILY'=>'1')}
t.build_configurations.each{|c| c.build_settings.clear; c.build_settings.merge!(
 'PRODUCT_BUNDLE_IDENTIFIER'=>'io.github.cumds.jalsa','PRODUCT_NAME'=>'$(TARGET_NAME)','INFOPLIST_FILE'=>'Jalsa/Info.plist',
 'ASSETCATALOG_COMPILER_APPICON_NAME'=>'AppIcon','CODE_SIGN_STYLE'=>'Automatic','DEVELOPMENT_TEAM'=>'','MARKETING_VERSION'=>'1.0.0','CURRENT_PROJECT_VERSION'=>'1',
 'LD_RUNPATH_SEARCH_PATHS'=>['$(inherited)','@executable_path/Frameworks'],'SUPPORTED_PLATFORMS'=>'iphoneos iphonesimulator','SUPPORTS_MACCATALYST'=>'NO')}
s=Xcodeproj::XCScheme.new
if tests
  u=p.new_target(:unit_test_bundle,'JalsaTests',:ios,'15.0',nil,:swift)
  u.add_file_references([p.main_group.new_file('JalsaTests.swift')]); u.add_dependency(t)
  u.build_configurations.each{|c| c.build_settings.merge!('TEST_HOST'=>'$(BUILT_PRODUCTS_DIR)/Jalsa.app/Jalsa','BUNDLE_LOADER'=>'$(TEST_HOST)','PRODUCT_BUNDLE_IDENTIFIER'=>'io.github.cumds.jalsa.tests','GENERATE_INFOPLIST_FILE'=>'YES','PRODUCT_NAME'=>'$(TARGET_NAME)')}
  s.add_build_target(t); s.add_test_target(u)
else s.add_build_target(t) end
s.set_launch_target(t)
p.save; s.save_as('Jalsa.xcodeproj','Jalsa',true)
