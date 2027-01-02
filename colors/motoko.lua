-- Motoko: KDE Breeze Dark backgrounds with cool, Nordic-derived text and syntax colours.
-- Standalone: needs no plugins. The editor itself has no background, so the terminal's
-- shows through.
--
-- To change a colour everywhere, edit the palette (`p`). To change one thing, edit its
-- highlight group below; `:Inspect` names the groups under the cursor.
--
-- The text colours and most group definitions come from nordic.nvim
-- (https://github.com/AlexvZyl/nordic.nvim), used under its licence:
--
-- MIT License
--
-- Copyright (c) 2023 Alexander van Zyl
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.

---Mix two "#rrggbb" colours: 1 is all `fg`, 0 is all `bg`.
local function blend(fg, bg, amount)
	local out = "#"
	for i = 2, 6, 2 do
		local a, b = tonumber(fg:sub(i, i + 1), 16), tonumber(bg:sub(i, i + 1), 16)
		out = out .. ("%02X"):format(math.floor(amount * a + (1 - amount) * b + 0.5))
	end
	return out
end

local p = {
	none = "NONE", -- transparent

	-- Backgrounds (KDE Breeze Dark)
	view = "#1B1E20", -- not painted, but the diff colours are mixed from it
	view_alt = "#232629", -- inline code, Telescope prompt
	window = "#2A2E32", -- statusline, tabline, floating windows, cursor line, selection
	button = "#31363B", -- diagnostic virtual text, Telescope preview line

	-- Grays, darkest first
	gray_dark = "#3B4252",
	gray_mid = "#434C5E",
	gray = "#4C566A", -- comments
	gray_light = "#60728A",

	-- Text
	text = "#C0C8D8",
	text_bright = "#D8DEE9",

	-- Colours
	blue_dark = "#5E81AC",
	blue = "#81A1C1",
	blue_light = "#88C0D0",
	cyan = "#8FBCBB",
	green = "#A3BE8C",
	green_bright = "#B1C89D",
	yellow = "#EBCB8B",
	yellow_bright = "#EFD49F",
	yellow_dim = "#E7C173",
	orange = "#D08770",
	orange_bright = "#D79784",
	red = "#BF616A",
	red_bright = "#C5727A",
	magenta = "#B48EAD",
	magenta_bright = "#BE9DB8",
	hot_pink = "#FF69B4", -- Kirara's pink, in memory of the gyaru who used to live in this config
}

-- Diff backgrounds: a tint of each colour over the Breeze background.
p.diff_add = blend(p.green, p.view, 0.2)
p.diff_delete = blend(p.red, p.view, 0.2)
p.diff_change = blend(p.blue, p.view, 0.05)
p.diff_text = blend(p.blue_light, p.view, 0.2)

local groups = {
	-- Editor
	ColorColumn = { bg = p.window },
	Conceal = { fg = p.gray_mid },
	Cursor = { fg = p.window, bg = p.text },
	lCursor = { fg = p.window },
	CursorIM = { fg = p.window },
	CursorColumn = { bg = p.window },
	CursorLine = { bg = p.window },
	CursorLineNr = { fg = blend(p.text, p.gray_light, 0.9), bold = true }, -- the current line
	CursorLineSign = {},
	Directory = { fg = p.blue },
	EndOfBuffer = { fg = p.gray_dark },
	ErrorMsg = { fg = p.red_bright },
	VertSplit = { fg = p.window },
	WinSeparator = { fg = p.window, bg = p.none },
	Folded = { fg = p.text, bg = p.gray_dark },
	FoldColumn = { bg = p.gray_dark, fg = p.text },
	SignColumn = { bg = p.none, fg = p.gray_dark },
	Substitute = { bg = p.red, fg = p.window },
	-- Line numbers: raise the amount towards 1 for brighter, lower it for dimmer.
	LineNr = { fg = blend(p.text, p.gray_dark, 0.4) },
	MatchParen = { underline = true, bold = true, sp = p.text_bright },
	ModeMsg = { fg = p.text, bold = true },
	MsgArea = { fg = p.text },
	MoreMsg = { fg = p.blue },
	NonText = { fg = p.gray },
	Normal = { fg = p.text, bg = p.none }, -- use bg = p.view for a solid background
	NormalNC = { fg = p.text, bg = p.none },
	NormalFloat = { fg = p.text, bg = p.window },
	FloatBorder = { fg = p.window, bg = p.window },
	FloatTitle = { fg = p.yellow },
	Pmenu = { bg = p.window },
	PmenuSel = { bg = p.gray_dark },
	PmenuSbar = { bg = p.gray_dark },
	PmenuThumb = { bg = p.gray_dark, fg = p.gray_dark },
	Question = { fg = p.blue_light },
	QuickFixLine = { bg = p.window, bold = true },
	Search = { bg = p.window, fg = p.yellow_bright, bold = true, underline = true },
	IncSearch = { bg = p.yellow, fg = p.window, bold = true },
	YankFlash = { bg = p.hot_pink, fg = p.view, bold = true }, -- see lua/config/autocmds.lua
	CurSearch = { link = "IncSearch" },
	SpecialKey = { fg = p.gray_light },
	SpellBad = { sp = p.red_bright, undercurl = true },
	SpellCap = { sp = p.yellow, undercurl = true },
	SpellLocal = { sp = p.blue_light, undercurl = true },
	SpellRare = { sp = p.green_bright, undercurl = true },
	StatusLine = { fg = p.gray_dark, bg = p.window },
	StatusLineNC = { fg = p.gray, bg = p.window },
	TabLine = { bg = p.window, fg = p.text },
	TabLineFill = { bg = p.window, fg = p.none },
	TabLineSel = { fg = p.text_bright, bg = p.none },
	Title = { fg = p.text_bright, bold = true },
	Visual = { bg = p.window },
	VisualNOS = { bg = p.window },
	WarningMsg = { fg = p.yellow },
	Whitespace = { fg = p.gray },
	WildMenu = { bg = p.window },
	WinBar = { bg = p.none, fg = p.gray_light },
	WinBarNC = { bg = p.none, fg = p.gray },

	-- Syntax
	Constant = { fg = p.magenta_bright },
	Number = { link = "Constant" },
	Boolean = { link = "Number" },
	Float = { link = "Number" },
	None = { fg = p.none, bg = p.none },
	String = { fg = p.green },
	Character = { fg = p.green },
	Variable = { fg = p.text },
	Namespace = { fg = p.yellow_dim },
	Field = { fg = p.cyan },
	Builtin = { fg = p.blue_dark },
	Identifier = { fg = p.text },
	Function = { fg = p.blue_light },
	Keyword = { fg = p.orange },
	Statement = { link = "Keyword" },
	Conditional = { link = "Keyword" },
	Repeat = { link = "Keyword" },
	Label = { link = "Keyword" },
	Operator = { fg = p.text },
	Macro = { fg = p.red },
	Exception = { link = "Macro" },
	PreProc = { link = "Macro" },
	Include = { link = "Macro" },
	Define = { link = "Macro" },
	PreCondit = { link = "Macro" },
	Type = { fg = p.yellow },
	StorageClass = { link = "Keyword" },
	Structure = { link = "Type" },
	Typedef = { link = "Type" },
	Special = { fg = p.blue },
	Delimiter = { fg = p.gray_light },
	Underlined = { underline = true },
	Bold = { bold = true },
	Italic = { italic = true },
	Ignore = { fg = p.gray_dark },
	Error = { fg = p.red_bright },
	Todo = { bg = p.yellow_dim, fg = p.window },
	Note = { fg = p.window, bg = p.blue_light },
	qfLineNr = { fg = p.gray },
	qfFileName = { fg = p.blue },
	htmlH1 = { fg = p.yellow, bold = true },
	htmlH2 = { fg = p.orange },
	Link = { fg = p.blue, underline = true },
	CodeBlock = { bg = p.window, fg = p.text },
	markdownHeadingDelimiter = { link = "htmlH1" },
	markdownCode = { link = "CodeBlock" },
	markdownCodeBlock = { link = "CodeBlock" },
	markdownH1 = { link = "htmlH1" },
	markdownH2 = { link = "htmlH2" },
	markdownLinkText = { link = "Link" },
	helpCommand = { bg = p.window, fg = p.blue },
	Comment = { fg = p.gray, italic = true },

	-- Diffs
	DiffAdd = { bg = p.diff_add, bold = true },
	DiffChange = { bg = p.diff_change },
	DiffDelete = { bg = p.diff_delete, bold = true },
	DiffText = { bg = p.diff_text, bold = true },
	diffAdded = { fg = p.green },
	diffRemoved = { fg = p.red },
	diffChanged = { fg = p.blue },
	diffOldFile = { fg = p.text },
	diffNewFile = { fg = p.green },
	diffFile = { fg = p.text },
	diffLine = {},
	diffIndexLine = {},

	-- Language servers and diagnostics
	debugPC = { bg = p.none },
	debugBreakpoint = { fg = p.red_bright },
	-- Other uses of the symbol under the cursor: unpainted, as in Nordic.
	LspReferenceText = {},
	LspReferenceRead = {},
	LspReferenceWrite = {},
	DiagnosticError = { fg = p.red_bright },
	DiagnosticWarn = { fg = p.yellow },
	DiagnosticInfo = { fg = p.blue_light },
	DiagnosticHint = { fg = p.green_bright },
	DiagnosticVirtualTextError = { bg = p.button, fg = p.red_bright, bold = true },
	DiagnosticVirtualTextWarn = { bg = p.button, fg = p.yellow },
	DiagnosticVirtualTextWarning = { bg = p.button, fg = p.yellow },
	DiagnosticVirtualTextInfo = { bg = p.button, fg = p.blue_light },
	DiagnosticVirtualTextHint = { bg = p.button, fg = p.green_bright },
	DiagnosticUnderlineError = { undercurl = true, sp = p.red_bright },
	DiagnosticUnderlineWarn = { undercurl = true, sp = p.yellow },
	DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue_light },
	DiagnosticUnderlineHint = { undercurl = true, sp = p.green_bright },
	DiagnosticText = { bg = p.window },
	LspSignatureActiveParameter = { bg = p.window, underline = true, bold = true },
	-- Inlay hints, in Kirara's pink so they never look like code. Lower the amount for softer.
	LspInlayHint = { fg = blend(p.hot_pink, p.view, 1) },
	LspCodeLens = { fg = p.gray },
	LspInfoBorder = { link = "FloatBorder" },

	-- Tree-sitter
	["@comment"] = { link = "Comment" },
	["@comment.documentation"] = { link = "Comment" },
	["@comment.note"] = { fg = p.green_bright },
	["@comment.error"] = { fg = p.red_bright },
	["@comment.hint"] = { fg = p.green_bright },
	["@comment.info"] = { fg = p.blue_light },
	["@comment.warning"] = { fg = p.yellow },
	["@comment.todo"] = { link = "Todo" },
	["@operator"] = { link = "Operator" },
	["@punctuation.delimiter"] = { link = "Delimiter" },
	["@punctuation.bracket"] = { link = "@operator" },
	["@punctuation.special"] = { link = "Macro" },
	["@punctuation.special.markdown"] = { fg = p.orange, bold = true },
	["@string"] = { link = "String" },
	["@string.documentation"] = { link = "String" },
	["@string.escape"] = { fg = p.magenta_bright },
	["@constructor"] = { link = "Function" },
	["@parameter"] = { fg = p.text, italic = true },
	["@keyword"] = { link = "Keyword" },
	["@keyword.conditional"] = { link = "Conditional" },
	["@keyword.coroutine"] = { link = "Macro" },
	["@keyword.debug"] = { link = "Debug" },
	["@keyword.directive"] = { link = "PreProc" },
	["@keyword.directive.define"] = { link = "Define" },
	["@keyword.exception"] = { link = "Exception" },
	["@keyword.export"] = { link = "Keyword" },
	["@keyword.function"] = { link = "Keyword" },
	["@keyword.import"] = { link = "Include" },
	["@keyword.operator"] = { link = "Keyword" },
	["@keyword.repeat"] = { link = "Repeat" },
	["@keyword.return"] = { link = "Keyword" },
	["@keyword.storage"] = { link = "StorageClass" },
	["@label"] = { link = "Keyword" },
	["@type.builtin"] = { link = "Type" },
	["@field"] = { link = "Field" },
	["@property"] = { link = "Field" },
	["@variable"] = { link = "Variable" },
	["@variable.builtin"] = { link = "Builtin" },
	["@variable.member"] = { link = "Field" },
	["@markup"] = { link = "@none" },
	["@markup.environment"] = { link = "Macro" },
	["@markup.environment.name"] = { link = "Type" },
	["@markup.heading"] = { link = "Title" },
	["@markup.heading.1"] = { fg = p.yellow, bold = true },
	["@markup.heading.2"] = { fg = p.orange, bold = true },
	["@markup.heading.3"] = { fg = p.magenta, bold = true },
	["@markup.heading.4"] = { fg = p.green },
	["@markup.heading.5"] = { fg = p.blue_light, italic = true },
	["@markup.heading.6"] = { fg = p.cyan, italic = true },
	["@markup.italic"] = { italic = true },
	["@markup.list"] = { link = "@operator" },
	["@markup.list.checked"] = { link = "Field" },
	["@markup.list.markdown"] = { fg = p.yellow, bold = true },
	["@markup.list.unchecked"] = { fg = p.text },
	["@markup.link"] = { fg = p.cyan },
	["@markup.link.label"] = { link = "SpecialChar" },
	["@markup.link.label.symbol"] = { link = "Identifier" },
	["@markup.link.url"] = { link = "Underlined" },
	["@markup.math"] = { link = "Special" },
	["@markup.raw"] = { link = "String" },
	["@markup.raw.markdown_inline"] = { bg = p.view_alt, fg = p.text },
	["@markup.strong"] = { bold = true },
	["@markup.strikethrough"] = { strikethrough = true },
	["@markup.underline"] = { underline = true },
	["@tag.tsx"] = { fg = p.blue },
	["@constructor.tsx"] = { fg = p.blue },
	["@tag.delimiter.tsx"] = { fg = p.blue },
	["@annotation"] = { link = "PreProc" },
	["@diff.plus"] = { link = "DiffAdd" },
	["@diff.minus"] = { link = "DiffDelete" },
	["@diff.delta"] = { link = "DiffChange" },
	["@character"] = { link = "Character" },
	["@character.special"] = { link = "SpecialChar" },
	["@string.special"] = { fg = p.yellow },
	["@tag"] = { fg = p.blue },
	["@tag.delimiter"] = { fg = p.text },
	["@tag.attribute"] = { fg = p.yellow },
	["@constant"] = { link = "Constant" },
	["@number"] = { link = "Constant" },
	["@boolean"] = { link = "Constant" },
	["@constant.macro"] = { link = "Constant" },
	["@constant.builtin"] = { link = "Constant" },
	["@class"] = { link = "Keyword" },
	["@include"] = { link = "Include" },
	["@module"] = { fg = p.yellow },
	["@module.builtin"] = { link = "Builtin" },
	["@attribute"] = { link = "Macro" },
	["@function.macro"] = { link = "Macro" },
	["@define"] = { link = "Macro" },
	["@function"] = { link = "Function" },
	["@method"] = { link = "Function" },
	["@function.call"] = { link = "Function" },
	["@function.builtin"] = { link = "Function" },
	["@property.cpp"] = { fg = p.cyan },
	["@namespace"] = { fg = p.yellow_dim },
	["@type"] = { link = "Type" },
	["@type.definition"] = { link = "Type" },
	["@type.qualifier"] = { link = "Keyword" },
	["@none"] = { link = "None" },

	-- Language server semantic tokens
	["@lsp.type.interface.typescriptreact"] = { link = "Type" },
	["@lsp.type.boolean"] = { link = "Boolean" },
	["@lsp.type.builtinType"] = { link = "Type" },
	["@lsp.type.comment"] = { link = "Comment" },
	["@lsp.type.enum"] = { link = "Type" },
	["@lsp.type.enumMember"] = { link = "Field" },
	["@lsp.type.escapeSequence"] = { link = "@string.escape" },
	["@lsp.type.formatSpecifier"] = { link = "@punctuation.special" },
	["@lsp.type.interface"] = { link = "Keyword" },
	["@lsp.type.keyword"] = { link = "Keyword" },
	["@lsp.type.namespace"] = { link = "Namespace" },
	["@lsp.type.number"] = { link = "Number" },
	["@lsp.type.operator"] = { link = "@operator" },
	["@lsp.type.parameter"] = { link = "@parameter" },
	["@lsp.type.property"] = { link = "@property" },
	["@lsp.type.selfKeyword"] = { link = "Builtin" },
	["@lsp.type.string.rust"] = { link = "String" },
	["@lsp.type.typeAlias"] = { link = "Type" },
	["@lsp.type.unresolvedReference"] = { undercurl = true, sp = p.red_bright },
	["@lsp.type.variable"] = {},
	["@lsp.typemod.class.defaultLibrary"] = { link = "Type" },
	["@lsp.typemod.enum.defaultLibrary"] = { link = "Type" },
	["@lsp.typemod.enumMember.defaultLibrary"] = { link = "Constant" },
	["@lsp.typemod.function.defaultLibrary"] = { link = "Function" },
	["@lsp.typemod.keyword.async"] = { link = "Macro" },
	["@lsp.typemod.macro.defaultLibrary"] = { link = "Macro" },
	["@lsp.typemod.method.defaultLibrary"] = { link = "Function" },
	["@lsp.typemod.operator.injected"] = { link = "Operator" },
	["@lsp.typemod.string.injected"] = { link = "String" },
	["@lsp.typemod.type.defaultLibrary"] = { link = "Type" },
	["@lsp.typemod.variable.defaultLibrary"] = { link = "Builtin" },
	["@lsp.typemod.variable.injected"] = { link = "Variable" },
	["@lsp.typemod.variable.globalScope"] = { link = "Macro" },

	-- Tree-sitter context (sticky scroll)
	TreesitterContext = { bg = p.window },
	TreesitterContextLineNumber = { fg = p.button, bg = p.window },

	-- Gitsigns
	GitSignsAdd = { fg = p.green, bg = p.none },
	GitSignsChange = { fg = p.blue, bg = p.none },
	GitSignsDelete = { fg = p.red, bg = p.none },
	GitSignsAddPreview = { link = "GitSignsAdd" },
	GitSignsDeletePreview = { link = "GitSignsDelete" },

	-- Diffview
	DiffviewNormal = { bg = p.none, fg = p.text },
	DiffviewStatusLine = { bg = p.window },
	DiffviewFilePanelTitle = { fg = p.orange, bold = true },
	DiffviewFolderSign = { fg = p.yellow_dim },
	DiffviewFolderName = { bg = p.none, fg = p.blue },

	-- Telescope
	TelescopeNormal = { bg = p.window },
	TelescopePromptNormal = { bg = p.view_alt },
	TelescopeResultsNormal = { bg = p.window },
	TelescopePreviewNormal = { bg = p.window },
	TelescopePreviewLine = { bg = p.button },
	TelescopeSelection = { bg = p.window, fg = p.yellow_bright },
	TelescopeSelectionCaret = { fg = p.yellow_bright, bg = p.window, bold = true },
	TelescopePreviewTitle = { bg = p.blue_light, fg = p.window, bold = true },
	TelescopeResultsTitle = { bg = p.orange, fg = p.window, bold = true },
	TelescopePromptTitle = { bg = p.orange, fg = p.window, bold = true },
	TelescopeTitle = { bg = p.orange, fg = p.window, bold = true },
	TelescopeBorder = { fg = p.window, bg = p.window },
	TelescopePromptBorder = { bg = p.view_alt, fg = p.window },
	TelescopeResultsBorder = { bg = p.window, fg = p.window },
	TelescopePreviewBorder = { bg = p.window, fg = p.window },
	TelescopeMatching = { fg = p.orange, bold = true },
	TelescopePromptPrefix = { bg = p.view_alt, fg = p.orange_bright },
	TelescopeMultiIcon = { fg = p.yellow_bright, bg = p.window, bold = true },
	TelescopeMultiSelection = { bg = p.window },

	-- which-key
	WhichKey = { fg = p.yellow },
	WhichKeyFloat = { bg = p.window },
	WhichKeyDesc = { fg = p.text },
	WhichKeyGroup = { fg = p.orange_bright, bold = true },
	WhichKeyBorder = { fg = p.window, bg = p.window },
	WhichKeyValue = {},
}

vim.cmd("highlight clear")
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "motoko"

for name, spec in pairs(groups) do
	vim.api.nvim_set_hl(0, name, spec)
end
