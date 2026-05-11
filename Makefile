.PHONY: run-ios-sim run-android-emu run-ios run-android

# iOS simulator (default -- uses http://localhost via .env)
run-ios-sim:
	flutter run

# Android emulator
run-android-emu:
	flutter run --dart-define=API_BASE_URL=http://10.0.2.2

# Physical iOS device: make run-ios HOST_IP=192.168.x.x
run-ios:
	flutter run --dart-define=API_BASE_URL=http://$(HOST_IP)

# Physical Android device: make run-android HOST_IP=192.168.x.x
run-android:
	flutter run --dart-define=API_BASE_URL=http://$(HOST_IP)
