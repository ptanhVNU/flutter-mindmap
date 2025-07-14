proto:				 				## Clean and generate the pb files from protos files for gRPC
	rm -rf lib/pb/*.dart
	mkdir -p lib/pb
	protoc --proto_path=proto --dart_out=grpc:lib/pb proto/*.proto google/protobuf/timestamp.proto

build-runner:			 			## Run build_runner to generate resources and codes
	dart run build_runner build --delete-conflicting-outputs

build-runner-watch:					## Watch build_runner to auto generate resources and codes
	flutter pub run build_runner watch --delete-conflicting-outputs

build-dependencies:
	flutter pub run flutter_native_splash:create
	rm -rf lib/pb/*.dart
	mkdir -p lib/pb
	protoc --proto_path=proto --dart_out=grpc:lib/pb proto/*.proto google/protobuf/timestamp.proto

clean:							 	## Cleans the environment
	echo "Cleaning project..."
	rm -rf pubspec.lock
	rm -rf ios/Podfile.lock
	flutter clean

pod:	
	rm -rf ios/Podfile.lock
	pod install --project-directory=ios/ --repo-update

localize:
	dart pub run intl_utils:generate

# Adding a help file: https://gist.github.com/prwhite/8168133#gistcomment-1313022
help: 				 				## Show this help.
	@fgrep -h "##" $(MAKEFILE_LIST) | fgrep -v fgrep | sed -e 's/\\$$//' | sed -e 's/##//'

build-apk: 							## Build release apk
	flutter build apk --release --obfuscate --split-debug-info=./debug-info
	firebase crashlytics:symbols:upload --app=1:1055562671205:android:049b26a94a8aa82781128c ./debug-info/app.android-arm.symbols
	firebase crashlytics:symbols:upload --app=1:1055562671205:android:049b26a94a8aa82781128c ./debug-info/app.android-arm64.symbols

build-aab:							## Build release app bundle
	flutter build appbundle --release --obfuscate --split-debug-info=./debug-info
	firebase crashlytics:symbols:upload --app=1:1055562671205:android:049b26a94a8aa82781128c ./debug-info/app.android-arm.symbols
	firebase crashlytics:symbols:upload --app=1:1055562671205:android:049b26a94a8aa82781128c ./debug-info/app.android-arm64.symbols

build-ipa:							## Build IPA file to upload to AppStore or TestFlight
	flutter build ipa --obfuscate --split-debug-info=./debug-info
	./clean_up.sh

analyze-ipa-size:							## Build IPA file to upload to AppStore or TestFlight
	flutter build ios --analyze-size

analyze-apk-size:
	flutter build appbundle --target-platform android-arm64 --analyze-size 


gen-intl:							## Generate localization strings
flutter --no-color pub global run intl_utils:generate

# flutterfire config --project=faceswap-staging --out=lib/src/infras/firebase_options.dart --ios-bundle-id=com.faceswap.apptool --android-app-id=com.faceswap.apptool --platforms="android,ios" --yes
flutter-config-dev:					## Generate firebase configuration for production. Make sure to delete GoogleServices-Info.plist first
	rm -rf ios/Runner/GoogleService-Info.plist
	flutterfire config \
		--project=faceswap-staging \
  		--out=lib/src/infras/firebase_options.dart \
  		--ios-bundle-id=com.faceswap.apptool	\  		
  		--android-app-id=com.faceswap.apptool \
		--platforms="android,ios" \
    	--yes

flutter-config-prod:					## Generate firebase configuration for production. Make sure to delete GoogleServices-Info.plist first
	rm -rf ios/Runner/GoogleService-Info.plist
	flutterfire config \
		--project=faceswap-production \
  		--out=lib/src/infras/firebase_options.dart \
  		--ios-bundle-id=com.faceswap.apptool	\  		
  		--android-app-id=com.faceswap.apptool \
		--platforms="android,ios" \
    	--yes

test-upload-image: 
	flutter test test/src/features/upload_face_image/data/source/mock_upload_face_image_remote_data_source_impl_test.dart

app_icons:
	dart run flutter_launcher_icons

splash_screen:
	dart run flutter_native_splash:create --path=flutter_native_splash.yaml	


.PHONY: proto build-runner clean build-android-prd build-android-dev 
		build-ios-dev build-ios-prd build-ipa build-dependencies 
		flutter-config-dev  flutter-config-prod analyze-ipa-size app_icons splash_screen
		help