-- You can configure your bookmarks by lua language
local bookmarks = {}

local path_sep = package.config:sub(1, 1)
local home_path = ya.target_family() == "windows" and os.getenv("USERPROFILE") or os.getenv("HOME")
if ya.target_family() == "windows" then
	table.insert(bookmarks, {
		tag = "Scoop Local",
		path = (os.getenv("SCOOP") or home_path .. "\\scoop") .. "\\",
		key = "p",
	})
	table.insert(bookmarks, {
		tag = "Scoop Global",
		path = (os.getenv("SCOOP_GLOBAL") or "C:\\ProgramData\\scoop") .. "\\",
		key = "P",
	})
end
table.insert(bookmarks, {
	tag = "Desktop",
	path = home_path .. path_sep .. "Desktop" .. path_sep,
	key = "d",
})

require("duckdb"):setup()

require("yamb"):setup({
	-- Optional, the path ending with path seperator represents folder.
	bookmarks = bookmarks,
	-- Optional, recieve notification everytime you jump.
	jump_notify = true,
	-- Optional, the cli of fzf.
	cli = "fzf",
	-- Optional, a string used for randomly generating keys, where the preceding characters have higher priority.
	keys = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
	-- Optional, the path of bookmarks
	path = (ya.target_family() == "windows" and os.getenv("APPDATA") .. "\\yazi\\config\\bookmark")
		or (os.getenv("HOME") .. "/.config/yazi/bookmark"),
})

require("mux"):setup({
	remember_per_file_extension = true,
	aliases = {
		eza_tree_1 = {
			previewer = "piper",
			args = {},
			'cd "$1" && LS_COLORS="ex=32:di=34" eza --oneline --tree --level 1 --color=always --icons=always --group-directories-first --no-quotes .',
		},
		eza_tree_2 = {
			previewer = "piper",
			args = {
				'cd "$1" && LS_COLORS="ex=32:di=34" eza --oneline --tree --level 2 --color=always --icons=always --group-directories-first --no-quotes .',
			},
		},
		eza_tree_3 = {
			previewer = "piper",
			args = {
				'cd "$1" && LS_COLORS="ex=32:di=34" eza --oneline --tree --level 3 --color=always --icons=always --group-directories-first --no-quotes .',
			},
		},
		eza_tree_4 = {
			previewer = "piper",
			args = {
				'cd "$1" && LS_COLORS="ex=32:di=34" eza --oneline --tree --level 4 --color=always --icons=always --group-directories-first --no-quotes .',
			},
		},
		snap_list = {
			previewer = "piper",
			args = {
				'unsquashfs -ll "$1" 2>/dev/null | head -n 1500 | batcat --color=always --style=plain',
			},
		},
		snap_tree_4 = {
			previewer = "piper",
			args = {
				'unsquashfs -l "$1" 2>/dev/null | tree -C --fromfile -L 7',
			},
		},
	},
})
require("projects"):setup({
	event = {
		save = {
			enable = true,
			name = "project-saved",
		},
		load = {
			enable = true,
			name = "project-loaded",
		},
		delete = {
			enable = true,
			name = "project-deleted",
		},
		delete_all = {
			enable = true,
			name = "project-deleted-all",
		},
		merge = {
			enable = true,
			name = "project-merged",
		},
	},
	save = {
		method = "yazi", -- yazi | lua
		yazi_load_event = "@projects-load", -- event name when loading projects in `yazi` method
		lua_save_path = "", -- path of saved file in `lua` method, comment out or assign explicitly
		-- default value:
		-- windows: "%APPDATA%/yazi/state/projects.json"
		-- unix: "~/.local/state/yazi/projects.json"
	},
	last = {
		update_after_save = true,
		update_after_load = true,
		update_before_quit = false,
		load_after_start = false,
	},
	merge = {
		event = "projects-merge",
		quit_after_merge = false,
	},
	notify = {
		enable = true,
		title = "Projects",
		timeout = 3,
		level = "info",
	},
})

require("zoxide"):setup({
	update_db = true,
})

require("full-border"):setup({
	-- "rounded" or "plain" (replaces the deprecated `type` option)
	set = "rounded",
})

require("git"):setup({
	-- Order of status signs showing in the linemode
	order = 1500,
})

function Entity:squashfs()
	local child = Command("unsquashfs")
		:args({ "-l", tostring(self.file.url) })
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()

	if not child then
		return
	end

	local limit = self.area.h
	local lines = ""
	local count = 0

	for line in child:read_line() do
		-- Skip the header info unsquashfs prints
		if not line:match("^Parallel") and not line:match("^nodes") then
			lines = lines .. line .. "\n"
			count = count + 1
		end
		if count >= limit then
			break
		end
	end

	child:wait()
	ya.preview_show(self, ui.Text(lines):wrap(ui.Text.WRAP_ANY))
end

-- Faster MIME detection (no file(1) per file: big win in Yocto build/tmp trees),
-- with Yocto/BitBake types taught to it. Unknown types still fall back to file(1).
require("mime-ext.local"):setup({
	with_exts = {
		bb = "text/x-bitbake",
		bbappend = "text/x-bitbake",
		bbclass = "text/x-bitbake",
		inc = "text/x-bitbake",
		wks = "text/plain",
		wic = "application/octet-stream",
		sdimg = "application/octet-stream",
		manifest = "text/plain",
	},
	fallback_file1 = true,
})
