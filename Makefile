TARGET ?= $(HOME)

.PHONY: diff
diff:
	@if [ -n "$$file" ]; then \
		colordiff -u "$$file" "$(TARGET)/$$file" || echo; \
	else \
		FILES=`find . -path ./.git -prune -o -type f -print`; \
		for f in $$FILES; do \
			diff -q $$f $(TARGET)/$$f || echo; \
		done; \
	fi

.PHONY: install-beep
install-beep: $(TARGET)/.local/share/beep/beep-07.wav $(TARGET)/bin/beep

$(TARGET)/bin/beep: bin/beep
	mkdir -p $(shell dirname $@)
	cp $< $@

$(TARGET)/.local/share/beep/beep-07.wav: .local/share/beep/beep-07.wav
	mkdir -p $(shell dirname $@)
	cp $< $@

# Run Neovim against $(TARGET), also when the XDG variables are set
NVIM = HOME="$(TARGET)" \
	XDG_CONFIG_HOME="$(TARGET)/.config" \
	XDG_DATA_HOME="$(TARGET)/.local/share" \
	XDG_STATE_HOME="$(TARGET)/.local/state" \
	XDG_CACHE_HOME="$(TARGET)/.cache" \
	nvim

# Install the Neovim config and the plugins at revisions from the lockfile
.PHONY: install-vim
install-vim:
	mkdir -p "$(TARGET)/.config/nvim" \
		"$(TARGET)/.vim/backupdir" \
		"$(TARGET)/.vim/swapdir" \
		"$(TARGET)/.vim/undodir"
	@# Neovim complains if both init.vim and init.lua are present
	if [ -e "$(TARGET)/.config/nvim/init.vim" ]; then \
		mv "$(TARGET)/.config/nvim/init.vim" "$(TARGET)/.config/nvim/init.vim.bak"; \
	fi
	cp .config/nvim/init.lua .config/nvim/nvim-pack-lock.json "$(TARGET)/.config/nvim/"
	$(NVIM) --headless -i NONE \
		-c 'lua if vim.v.errmsg ~= "" then vim.cmd("cquit") end' \
		-c 'lua vim.pack.update(nil, { target = "lockfile", force = true })' \
		-c 'lua if not require("nvim-treesitter").install({ "elixir" }):wait(300000) then vim.cmd("cquit") end' \
		-c 'qall'

# Save plugin revisions to the repo after running vim.pack.update() in Neovim
.PHONY: vim-lock
vim-lock:
	cp "$(TARGET)/.config/nvim/nvim-pack-lock.json" .config/nvim/

.PHONY: install
install:
	@if [ -n "$$file" ]; then \
		cp -i "$$file" $(TARGET)/"$$file"; \
	else \
		echo "no file specified"; \
	fi
