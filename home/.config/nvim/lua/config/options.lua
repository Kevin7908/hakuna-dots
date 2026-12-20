-- Editor options. See :help option-list, or :help 'number' for a single one.
local opt = vim.opt

-- Line numbers
opt.number = true          -- show the current line number
opt.relativenumber = true  -- other lines show their distance (useful for 5j, 3k...)

-- Indentation
opt.expandtab = true       -- Tab inserts spaces
opt.shiftwidth = 4         -- spaces per indent level
opt.tabstop = 4            -- width of a real tab character
opt.smartindent = true     -- indent new lines based on the code

-- Search
opt.ignorecase = true      -- case-insensitive search...
opt.smartcase = true       -- ...unless the pattern has uppercase letters

-- Interface
opt.mouse = "a"            -- mouse in every mode
opt.cursorline = true      -- highlight the current line
opt.signcolumn = "yes"     -- always reserve the left column (errors, git) so text doesn't jump
opt.scrolloff = 8          -- keep 8 lines visible above/below the cursor
opt.wrap = false           -- long lines don't wrap
opt.splitright = true      -- vertical splits open on the right
opt.splitbelow = true      -- horizontal splits open below

-- Behaviour
opt.clipboard = "unnamedplus" -- share the system clipboard (uses wl-clipboard)
opt.undofile = true           -- keep undo history after closing a file
opt.confirm = true            -- ask to save instead of failing on :q with changes
opt.updatetime = 250          -- faster CursorHold events (used later by LSP and git)
