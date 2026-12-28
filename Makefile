.PHONY: setup

# Where Xcode looks for the pinned package versions.
XCODE_PINS := Quid.xcodeproj/project.xcworkspace/xcshareddata/swiftpm

setup: ## Install the tools and generate the Xcode project
	brew bundle install --no-upgrade
	xcodegen generate
	mkdir -p $(XCODE_PINS)
	cp Packages/FinanceStore/Package.resolved $(XCODE_PINS)/
