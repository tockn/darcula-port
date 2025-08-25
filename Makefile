# VSCode Theme Extension Build & Install Makefile
EXTENSION_NAME = real-darcula
VERSION = $(shell node -p "require('./package.json').version")
VSIX_FILE = $(EXTENSION_NAME)-$(VERSION).vsix

# Colors for output
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
NC = \033[0m # No Color

.PHONY: help install build clean dev package publish check-deps

help: ## Show this help message
	@echo "$(GREEN)VSCode Theme Extension Build System$(NC)"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}'

check-deps: ## Check if required dependencies are installed
	@command -v node >/dev/null 2>&1 || { echo "$(RED)Error: node is not installed$(NC)" >&2; exit 1; }
	@command -v npm >/dev/null 2>&1 || { echo "$(RED)Error: npm is not installed$(NC)" >&2; exit 1; }
	@command -v code >/dev/null 2>&1 || { echo "$(RED)Error: VSCode CLI is not installed$(NC)" >&2; exit 1; }
	@echo "$(GREEN)✓ All dependencies are installed$(NC)"

install-vsce: ## Install vsce if not already installed
	@if ! command -v vsce >/dev/null 2>&1; then \
		echo "$(YELLOW)Installing vsce...$(NC)"; \
		npm install -g @vscode/vsce; \
	else \
		echo "$(GREEN)✓ vsce is already installed$(NC)"; \
	fi

build: check-deps install-vsce ## Build the extension package
	@echo "$(YELLOW)Building extension package...$(NC)"
	@vsce package --no-dependencies
	@echo "$(GREEN)✓ Built $(VSIX_FILE)$(NC)"

install: build ## Build and install the extension to VSCode
	@echo "$(YELLOW)Installing extension to VSCode...$(NC)"
	@code --install-extension $(VSIX_FILE) --force
	@echo "$(GREEN)✓ Extension installed successfully!$(NC)"
	@echo ""
	@echo "$(YELLOW)Please reload VSCode window to apply the theme:$(NC)"
	@echo "  • Press $(GREEN)Cmd+Shift+P$(NC) (Mac) or $(GREEN)Ctrl+Shift+P$(NC) (Windows/Linux)"
	@echo "  • Type 'Reload Window' and press Enter"
	@echo ""
	@echo "$(YELLOW)To activate the theme:$(NC)"
	@echo "  • Press $(GREEN)Cmd+K Cmd+T$(NC) (Mac) or $(GREEN)Ctrl+K Ctrl+T$(NC) (Windows/Linux)"
	@echo "  • Select 'tockn-Darcula'"

dev: ## Install extension in development mode (quick install)
	@echo "$(YELLOW)Installing in development mode...$(NC)"
	@rm -f "$(HOME)/.vscode/extensions/$(EXTENSION_NAME)-dev" 2>/dev/null || true
	@ln -sf "$(PWD)" "$(HOME)/.vscode/extensions/$(EXTENSION_NAME)-dev"
	@echo "$(GREEN)✓ Development link created$(NC)"
	@echo "$(YELLOW)Reload VSCode to see changes$(NC)"

clean: ## Remove built files and development links
	@echo "$(YELLOW)Cleaning up...$(NC)"
	@rm -f *.vsix
	@rm -f "$(HOME)/.vscode/extensions/$(EXTENSION_NAME)-dev"
	@echo "$(GREEN)✓ Cleaned$(NC)"

uninstall: ## Uninstall the extension from VSCode
	@echo "$(YELLOW)Uninstalling extension...$(NC)"
	@code --uninstall-extension tockn.real-darcula 2>/dev/null || true
	@echo "$(GREEN)✓ Extension uninstalled$(NC)"

package: build ## Alias for build
	@echo "$(GREEN)✓ Package ready: $(VSIX_FILE)$(NC)"

watch: ## Watch for changes and auto-reload (requires nodemon)
	@if ! command -v nodemon >/dev/null 2>&1; then \
		echo "$(YELLOW)Installing nodemon...$(NC)"; \
		npm install -g nodemon; \
	fi
	@echo "$(YELLOW)Watching for changes...$(NC)"
	@nodemon --watch themes/ --watch package.json --exec "make dev && echo '$(GREEN)✓ Theme updated$(NC)'"

validate: ## Validate theme JSON files
	@echo "$(YELLOW)Validating theme files...$(NC)"
	@for file in themes/*.json; do \
		node -e "try { require('./$$file'); console.log('$(GREEN)✓$(NC) $$file is valid'); } catch(e) { console.error('$(RED)✗$(NC) $$file:', e.message); process.exit(1); }" || exit 1; \
	done

info: ## Show extension information
	@echo "$(GREEN)Extension Information:$(NC)"
	@echo "  Name:      $(EXTENSION_NAME)"
	@echo "  Version:   $(VERSION)"
	@echo "  VSIX File: $(VSIX_FILE)"
	@echo ""
	@echo "$(GREEN)Current Theme Files:$(NC)"
	@ls -la themes/*.json 2>/dev/null || echo "  No theme files found"

# Default target
all: install ## Build and install (default)

.DEFAULT_GOAL := help


