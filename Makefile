.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: Core POSIX C99 & POSIX Implementations
# ----------------------------------------------------------------

SUBDIRS = rtdo rtgo

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel hooks ci all help build debug check format clang-format prettier format-c format-docs format-check format-check-c format-check-docs clean install

all: help

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	printf "\n  Core POSIX — Suíte de Utilitários em C99 / POSIX\n"; \
	_ui_help_sec "Compilação & Build:"; \
	_ui_help_cmd "build"          "Compila todos os utilitários (rtdo, rtgo)"; \
	_ui_help_cmd "debug"          "Compila em modo debug com símbolos (-g)"; \
	_ui_help_cmd "install"        "Instala os binários compilados no sistema"; \
	_ui_help_sec "Qualidade & Testes:"; \
	_ui_help_cmd "check"          "Executa testes unitários e valida formatação"; \
	_ui_help_cmd "format"         "Formata códigos C (clang-format) e docs (prettier)"; \
	_ui_help_cmd "clang-format"   "Formata arquivos C/Header com clang-format"; \
	_ui_help_cmd "prettier"       "Formata documentações e configs com Prettier"; \
	_ui_help_cmd "format-check"   "Verifica se a formatação está em conformidade"; \
	_ui_help_sec "Limpeza:"; \
	_ui_help_cmd "clean"          "Remove artefatos compilados em todos os subdiretórios"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### BUILD & COMPILATION
### ================================
build:
	for dir in $(SUBDIRS); do \
		(cd "$$dir" && $(MAKE) all); \
	done

debug:
	for dir in $(SUBDIRS); do \
		(cd "$$dir" && $(MAKE) debug); \
	done

### ================================
### QUALITY & FORMATTING
### ================================
check:
	for dir in $(SUBDIRS); do \
		(cd "$$dir" && $(MAKE) check); \
	done
	$(MAKE) format-check

format: format-c format-docs

clang-format: format-c
prettier: format-docs

format-c:
	find . -type f \( -name "*.c" -o -name "*.h" \) -not -path "*/.*" -exec clang-format -i {} +

format-docs:
	if command -v prettier > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/OSS/*" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec prettier --write {} + 2> "/dev/null" || true; \
	fi

format-check: format-check-c format-check-docs

format-check-c:
	find . -type f \( -name "*.c" -o -name "*.h" \) -not -path "*/.*" -exec clang-format --dry-run --Werror {} +

format-check-docs:
	if command -v prettier > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/OSS/*" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec prettier --check {} +; \
	fi

### ================================
### CLEANUP & INSTALLATION
### ================================
clean:
	for dir in $(SUBDIRS); do \
		(cd "$$dir" && $(MAKE) clean); \
	done
	rm -rf .venv
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true

install:
	for dir in $(SUBDIRS); do \
		(cd "$$dir" && $(MAKE) install); \
	done

hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "core.hooksPath -> .githooks"

ci: check
	$(UI) ok "Pipeline local CI concluído"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)
