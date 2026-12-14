.PHONY: dart-format flutter-analyze flutter-test flutter-run apk adb-install

run_quietly = $(if $(CLAUDECODE),out=$$($(1) 2>&1) || { printf '%s\n' "$$out"; exit 1; },$(1))
TEST_OUTPUT := $(if $(CLAUDECODE),--reporter=failures-only)
APK := build/app/outputs/flutter-apk/app-release.apk

dart-format: ## Rewrite the Dart files in the house style
	@$(call run_quietly,dart format lib test)

flutter-analyze: ## Static analysis
	@flutter analyze

flutter-test: ## Run the tests: make flutter-test ARGS="test/two_letters_game_test.dart"
	@flutter test $(TEST_OUTPUT) $(ARGS)

flutter-run: ## Run on the device plugged in by USB, with hot reload
	@flutter run

apk: ## Build the Android release APK
	@$(call run_quietly,flutter build apk --release)
	@echo "$(APK)"

adb-install: apk ## Build, then install on the device plugged in by USB
	@$(call run_quietly,adb install -r $(APK))
