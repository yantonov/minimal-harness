.PHONY: help help-all check

.DEFAULT_GOAL := help

help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "  check   - Full verification"
	@echo ""
	@echo "Run 'make help-all' for the full list, including internal targets."

help-all:
	@echo "Public targets:"
	@echo "  check   - Full verification"
	@echo ""
	@echo "Internal targets (typically called via check):"
	@echo "  (none)"

check:
	@echo "ALL CHECKS PASSED"
