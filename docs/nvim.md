# Neovim Configuration

Based on [NvChad v2.5](https://github.com/NvChad/NvChad) with the **chadracula** theme. Browse themes with `:Telescope themes`.

## Keybindings

| Key | Mode | Action |
|-----|------|--------|
| `Space + e` | Normal | Toggle file explorer |

### Search (`Space + s`)

| Key | Action |
|-----|--------|
| `Space + sg` | Grep (cwd) |
| `Space + sb` | Fuzzy find in current buffer |
| `Space + sf` | Find files |
| `Space + sh` | Help tags |
| `Space + sk` | Keymaps |
| `Space + sm` | Marks |
| `Space + sr` | Resume last search |
| `Space + sw` | Grep word under cursor |
| `Space + s"` | Registers |
| `Space + sd` | Diagnostics |
| `Space + ss` | Document symbols (LSP) |
| `Space + sS` | Workspace symbols (LSP) |

### Supermaven (AI Completion)

| Key | Action |
|-----|--------|
| `Ctrl + k` | Accept suggestion |
| `Ctrl + j` | Accept word |

## Plugins

| Plugin | Purpose |
|--------|---------|
| **nvim-tree** | File explorer sidebar, opens on startup |
| **supermaven** | AI code completion |
| **conform.nvim** | Code formatting (stylua, ktlint, rustfmt, ruff, air) |
| **nvim-lspconfig** | LSP support (HTML, CSS, Rust, Kotlin, XML, Svelte, Python) |
| **nvim-treesitter** | Syntax highlighting (vim, lua, vimdoc, html, css, rust, kotlin, java, xml, markdown, svelte, js, ts, python) |
| **nvim-surround** | Surround text with brackets, quotes, tags, etc. |

## Editor Settings

- **Indentation**: 4 spaces (tabs expanded)
- **Word wrap**: Enabled with line break
- **Cursor line**: Full line + number highlight

## Rust

- **LSP**: rust-analyzer with clippy on save and auto-import organization
- **Formatter**: rustfmt (format on save via conform.nvim)
- **Indentation**: Uses treesitter-based indentation (`after/indent/rust.lua`) instead of the built-in cindent. The default `indent/rust.vim` falls back to `cindent`, which is a C indenter and misindents code after Rust structs (no trailing `;` like C requires), causing wrong indentation in subsequent `impl` blocks.
- **Run**: `F5` saves, builds the current file with `rustc -g` (debug) and runs it in a bottom split (single files, not Cargo projects)
- Config: `configs/rust.lua`

## Kotlin

- **LSP**: kotlin-language-server (diagnostics, completion, go-to-definition)
- **Formatter / Linter**: ktlint (format on save via conform.nvim, style checking)
- Config: `configs/kotlin.lua`

## Python

- **LSP**: pyright with automatic venv detection (looks for `.venv` in project root)
- **Formatter**: ruff (format on save via conform.nvim)
- Config: `configs/python.lua`
- **Install**: `pyright` and `ruff` are installed via `uv tool install` by
  `install-packages.sh`. Both must be on `PATH` or nvim silently no-ops on
  diagnostics and format-on-save.

## Surround (nvim-surround)

| Key | Action |
|-----|--------|
| `ys{motion}{char}` | Add surround (e.g. `ysiw"` wraps word in quotes) |
| `ds{char}` | Delete surround (e.g. `ds"` removes quotes) |
| `cs{old}{new}` | Change surround (e.g. `cs"'` changes `"` to `'`) |
| `S{char}` | Surround selection (visual mode) |

## File Explorer

nvim-tree opens automatically on startup and can be toggled with `Space + e`.

## Markdown → Typst

`.typ` buffers use the same preview and the same keys (`lua/mdpreview.lua`), compiling the buffer directly instead of going through pandoc.

Markdown is rendered through Typst, never LaTeX: `pandoc -d paper` (defaults in
`configs/pandoc/paper.yaml`, math filter `typst-math.lua`) turns the buffer into a
hidden `.name.preview.typ`, previewed with `tinymist`. `$...$` is **Typst math**
(`a_(i j)`, `times`, `sum_(k = 1)^m`).

| Key (markdown buffer) | Action |
|---|---|
| `<leader>mp` | live preview in a new browser window, updates as you type and scrolls to the text you are editing (via tinymist's control port, needs `node`); compile errors show as a warning |
| `<leader>mt` | live preview as a buffer in a vertical split (listed in the tabufline like any file); redraws as you type and jumps to the page of the text you are editing; press again to close it, or to re-show it if hidden. Page keys as in PDFs below |
| `<leader>me` | export `name.pdf` next to the note |

Framed blocks use pandoc fenced divs (`typst-boxes.lua`): `::: box` ... `:::` draws a bordered square
(`::: {.box title="Definición"}` adds a bold title), `::: nota` a shaded block with a left bar. Math,
lists, etc. work inside.

Raw Typst goes in a ```` ```{=typst} ```` block. Math and those blocks are tinted in the buffer.

## PDFs

Opening a `*.pdf` (`nvim file.pdf`, `:e`, the file tree) shows it in a normal buffer
(`lua/pdfview.lua`), inside nvim, in kitty. Every page is an image transmitted to kitty once and
drawn through unicode placeholders (the technique `snacks.image` and image.nvim use): the buffer
holds one line per terminal row of each page, stacked with a blank row between pages, so **nvim
itself scrolls, clips and pans it** with no per-scroll rendering. `pdftoppm` rasterises the pages
near the window ahead of time (three jobs in parallel, a quick low-resolution pass first and then
the sharp one) and pages far away are dropped again. Needs `poppler` and a kitty-graphics terminal;
it lives in the tabufline, opens in the window the file tree targets and reloads when the file changes.

Keys: scroll with the wheel and `<Down>`/`<Up>` (three lines, counts work); `k`/`j` jump to the next/previous page,
`<C-d>`/`<C-u>`/`<C-f>`/`<C-b>`/`<PageDown>`/`<PageUp>` and `gg`/`G` as in any buffer;
`+`/`-`/`<C-ScrollWheel>` zoom around the middle of the window, `0` fit width, `h`/`l`/arrows (or the
horizontal wheel) pan while zoomed, `q` close. Zoom tops out where the strip reaches 297 cells (the
protocol's limit): about 2.4x in a 120-column window. The page in the middle of the window (and
zoom) is in the window bar. In the `<leader>mt` preview the view only jumps when the text you edit
is on another page, and pages are replaced in place as they re-render.

Splitting a PDF (`:vsplit`, `:split`, `<C-w>v`...) opens a second, independent viewer of it at the same page and
zoom. It is not listed in the tabufline and goes away when its window closes or shows another buffer; if the
original is closed first (`q`), the split takes its place.

Search and links (also in the `<leader>mt` preview): `/` searches the text (case-insensitive,
`pdftotext -bbox`), highlights every hit on the page, `n`/`N` next/previous hit, `<Esc>` clears;
the window bar shows `/query 3/12`. Internal links (index, cross-references) and URLs are read
with `qpdf --json`: hovering one turns it blue (painted onto the page from its clean raster, no re-render), click it with the
mouse, or `f` to pick from the links on the page; `<C-o>`
or `<BS>` returns to where you were. Markdown anchors work as in pandoc: `[Intro](#intro)` points
at the heading `# Intro`.
