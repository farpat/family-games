.PHONY: dart-format flutter-analyze flutter-test flutter-run sounds apk adb-install adb-screenshot

run_quietly = $(if $(CLAUDECODE),out=$$($(1) 2>&1) || { printf '%s\n' "$$out"; exit 1; },$(1))
TEST_OUTPUT := $(if $(CLAUDECODE),--reporter=failures-only)
# The keys, never in git. See .env.example.
ENV := $(if $(wildcard .env),--dart-define-from-file=.env)
APK := build/app/outputs/flutter-apk/app-release.apk
SCREENSHOT := /tmp/family-games.png

dart-format: ## Rewrite the Dart files in the house style
	@$(call run_quietly,dart format lib test tool)

flutter-analyze: ## Static analysis
	@flutter analyze

# For Claude Code, the analysis goes first: it reports a compile error in far fewer lines than the tests.
flutter-test: ## Run the tests: make flutter-test ARGS="test/two_letters_game_test.dart"
	@$(if $(CLAUDECODE),$(call run_quietly,flutter analyze --no-fatal-infos --no-fatal-warnings))
	@flutter test $(TEST_OUTPUT) $(ARGS)

flutter-run: ## Run on the device plugged in by USB, with hot reload
	@flutter run $(ENV)

sounds: ## Write the generated sounds again, after a change in the draw timeline or in the tool
	@$(call run_quietly,dart run tool/make_sounds.dart)

apk: ## Build the Android release APK
	@$(call run_quietly,flutter build apk --release $(ENV))
	@echo "$(APK)"

adb-install: apk ## Build, then install on the device plugged in by USB
	@$(call run_quietly,adb install -r $(APK))

adb-screenshot: ## Take a small picture of the screen of the device plugged in by USB
	@adb exec-out screencap -p | convert - -resize 400x $(SCREENSHOT)
	@echo "$(SCREENSHOT)"
