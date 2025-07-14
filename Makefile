proto:				 				## Clean and generate the pb files from protos files for gRPC
	rm -rf lib/pb/*.dart
	mkdir -p lib/pb
	protoc --proto_path=proto --dart_out=grpc:lib/pb proto/*.proto google/protobuf/timestamp.proto

build-runner:			 			## Run build_runner to generate resources and codes
	dart run build_runner build --delete-conflicting-outputs

build-runner-watch:					## Watch build_runner to auto generate resources and codes
	flutter pub run build_runner watch --delete-conflicting-outputs

clean:							 	## Cleans the environment
	echo "Cleaning project..."
	rm -rf pubspec.lock
	rm -rf example/ios/Podfile.lock
	flutter clean

pod:	
	rm -rf ios/Podfile.lock
	pod install --project-directory=ios/ --repo-update

.PHONY: proto build-runner clean pod