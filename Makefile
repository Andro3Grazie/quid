.PHONY: setup format lint test test-ui build coverage

PACKAGES := FinanceCore FinanceSecurity FinanceStore

# Runs a tool in the version pinned in mise.lock.
TOOL := mise exec --

# Where Xcode looks for the pinned package versions.
XCODE_PINS := Quid.xcodeproj/project.xcworkspace/xcshareddata/swiftpm

# The scheme "All" contains both apps, Quid and Quid Beta.
XCODEBUILD := xcodebuild -project Quid.xcodeproj -scheme All -derivedDataPath build/DerivedData \
	-destination platform=macOS,arch=arm64 -onlyUsePackageVersionsFromResolvedFile -quiet

setup: ## Install the tools and git hooks, and generate the Xcode project
	brew bundle install --no-upgrade
	mise install --locked
	$(TOOL) lefthook install
	$(TOOL) xcodegen generate
	mkdir -p $(XCODE_PINS)
	cp Packages/FinanceStore/Package.resolved $(XCODE_PINS)/

format: ## Format the code
	$(TOOL) swiftformat .

lint: ## Check format and lint, without changing files
	$(TOOL) swiftformat --lint .
	$(TOOL) swiftlint

test: ## Run the package tests
	set -e; for package in $(PACKAGES); do \
		swift test --package-path Packages/$$package --only-use-versions-from-resolved-file; \
	done

test-ui: ## Run the UI tests of both apps
	$(XCODEBUILD) test

build: ## Build both apps
	$(XCODEBUILD) build

coverage: ## Run the package tests and check the coverage of each package
	./scripts/coverage.py
