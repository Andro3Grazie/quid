.PHONY: setup

setup: ## Install the tools and generate the Xcode project
	brew bundle install --no-upgrade
	xcodegen generate
