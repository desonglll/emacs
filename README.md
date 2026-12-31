# Emacs configuration

A small, Doom-style configuration using straight.el for package management.

## Installation

Use GNU Emacs 30 or newer and Git. The first launch needs network access to
bootstrap Straight and download the Emacs packages. Dired uses GNU `ls`.
File and text search use `fd` and `rg`. Install the external tools for the
languages you work with from [Language support](#language-support).

### macOS

```sh
brew install --cask emacs-app
brew install git coreutils fd ripgrep
```

Homebrew's `coreutils` provides `gls`, which this configuration selects
automatically. If you already have a suitable Emacs app, install the CLI tools
only. For Tree-sitter grammar builds, install the Xcode Command Line Tools with
`xcode-select --install`.

### Linux

```sh
# Debian / Ubuntu
sudo apt update
sudo apt install emacs-gtk git coreutils fd-find ripgrep

# Arch Linux
sudo pacman -S --needed emacs git coreutils fd ripgrep
```

Check `emacs --version`. If your distro ships a release older than 30, choose a
newer build from the [GNU Emacs download options](https://www.gnu.org/software/emacs/download.html).
Debian and Ubuntu install the search binary as `fdfind`.
If `fd` is missing, create a link and make sure `~/.local/bin` is on `PATH`.

```sh
mkdir -p ~/.local/bin
ln -s "$(command -v fdfind)" ~/.local/bin/fd
```

Tree-sitter grammar builds need a C/C++ compiler, available through
`build-essential` on Debian/Ubuntu or `base-devel` on Arch.
See [fd installation](https://github.com/sharkdp/fd#installation).

### Windows

For WSL 2, install Emacs and all external tools inside the same Linux
distribution and follow the Linux steps there. WSLg can run the graphical
Emacs build. See [Microsoft's WSL GUI setup](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps).

For native Windows, install [GNU Emacs](https://www.gnu.org/software/emacs/download.html#windows)
and [Git for Windows](https://gitforwindows.org/). Use Windows builds of
[`fd`](https://github.com/sharkdp/fd#installation) and
[`rg`](https://github.com/BurntSushi/ripgrep#installation) and add them to your
user `PATH`. Dired's listing options require GNU `ls.exe`, available in
[MSYS2 coreutils](https://packages.msys2.org/packages/coreutils).
Enable it in `local.el` and adjust the path if MSYS2 is installed elsewhere.

```elisp
(setq ls-lisp-use-insert-directory-program t
      insert-directory-program "C:/msys64/usr/bin/ls.exe")
```

Clone the configuration into `~/.emacs.d` as seen by Windows Emacs. Use
`C-x d ~/` to find that home directory. Run the Node setup from Git Bash with
Windows Node.js on `PATH`. Building Tree-sitter grammars also requires
`gcc` and `g++` on `PATH`, available from the
[MSYS2 UCRT64 toolchain](https://www.msys2.org/docs/environments/).
Repository runtime checks were performed on macOS.
[GNU Emacs on Windows](https://www.gnu.org/software/emacs/manual/html_node/emacs/Windows-HOME.html).

### First launch

On macOS and Linux, run the following from a shell. If an existing init file
takes precedence, back it up before switching configurations.
[How Emacs finds your init file](https://www.gnu.org/software/emacs/manual/html_node/emacs/Find-Init.html).

```sh
git clone https://github.com/desonglll/emacs.git "${XDG_CONFIG_HOME:-$HOME/.config}/emacs"
```

Open Emacs once to let Straight bootstrap. For Tree-sitter modes, use an
Emacs build with Tree-sitter support and run
`M-x my-install-language-grammars` to build the pinned parsers.

## Structure

- `early-init.el`: startup and frame initialization.
- `init.el`: state paths and deterministic load order.
- `packages.el`: the only file that installs straight.el packages.
- `plugins/`: automatically loaded third-party package configuration, grouped by
  feature with complex packages in dedicated files.
- `straight-versions.el`: reproducible straight.el package revisions.
- `config.el`: native Emacs behavior, state, macOS, fonts, and Tree-sitter.
- `modules/buffer-performance.el`: shared size limit for automatic editing extras.
- `modules/frame-title.el`: concise window titles with cached project labels.
- `modules/window-layout.el`: shared bottom panels for help and diagnostics.
- `modules/file-actions.el`: copy file paths and reveal files in Finder.
- `modules/workspace-state.el`: manually restore and atomically save workspace snapshots.
- `modules/buffer-management.el`: workspace-safe cleanup and project-grouped Ibuffer.
- `modules/directory-search.el`: asynchronous `fd-cd` through Consult.
- `modules/language-tools.el`: discover language tools and report missing binaries.
- `modules/lsp-compat.el`: TypeScript and Vue server compatibility.
- `modules/kotlin-lsp.el`: JetBrains Kotlin language server client.
- `modules/theme-selection.el`: switch color themes and remember the selection.
- `tools/language-tools/`: pinned npm manifest and lockfile for language tools.
- `plugins/terminal.el`: project-scoped Ghostel bottom-panel sessions and Eat fallback settings.
- `plugins/ghostel.el`: Ghostel terminal commands and native module storage.
- `plugins/dired.el`: asynchronous Git status for Dired and Dirvish.
- `plugins/diagnostics.el`: Flycheck diagnostics, error lists, and checking policy.
- `modules/rc.el`: personal interactive commands.
- `modules/keymaps.el`: global key bindings.
- `local.el`: optional machine-specific settings; ignored by Git.

Downloaded packages and generated state live under the checkout. Persistent
state and the local Node tool bundle are grouped in `var/`.

To keep `~/.emacs.d` as your startup directory with the checkout at the
default XDG path, link the startup files after backing up any existing files:

```sh
mkdir -p ~/.emacs.d
ln -s ../.config/emacs/early-init.el ~/.emacs.d/early-init.el
ln -s ../.config/emacs/init.el ~/.emacs.d/init.el
```

Declare every new package in `packages.el`:

```elisp
(package! example-package)
```

Use an explicit recipe for a package from a specific Git repository:

```elisp
(package! example-package
  :type git :host github :repo "owner/repository")
```

Configure packages in a suitable file under `plugins/` with `my-use-package!`.
Files are loaded automatically in filename order. This macro always sets
`:straight nil`, so package configuration cannot install packages:

```elisp
(my-use-package! example-package
  :commands example-command)
```

Run `M-x straight-freeze-versions` after changing packages to update the
reproducible lockfile.

## Completion

Vertico displays minibuffer candidates and Orderless matches space-separated
search terms. Prescient learns recent and frequent selections to sort Vertico
and Company candidates. Selectrum and selectrum-prescient are not used.

Marginalia uses the active minibuffer or selected window as a width fallback
when the completion buffer has no visible window. This prevents the
`wrong-type-argument number-or-marker-p nil` error while keeping annotations.

`C-x b` shows buffers from the current Perspective workspace. Type `b SPC`
to include buffers from all workspaces, or `f SPC` for global recent files.
`C-c w s` switches/creates a workspace; `C-c w r` renames it. The modeline
shows the current workspace name, including after switching or renaming it.

Restart Emacs after changing the configuration. Use `M-x` as usual, and use
`M-TAB` or `M-x company-complete` to trigger in-buffer completion manually.
Company also offers automatic completion after two characters. Use
`M-x prescient-forget` to forget an individual candidate.

Prescient saves its history to `prescient-save.el` under `my-state-directory`.
Orderless remains responsible for matching, Company does not apply an extra
length-based sort, and `my-recentf` retains its most-recently-used ordering.

## Appearance

Use `C-c u t` or `M-x my-select-theme` to switch themes. The choice is saved
in `var/custom.el` and restored at the next startup. Terminal shortcuts under
`C-c t` retain their existing bindings.
The picker and confirmation use English: `Theme: ` and `Theme switched: nord`.

| Theme | Style |
| --- | --- |
| `gruber-darker` | Original muted charcoal interface (default) |
| `nord` | Official Nord theme, with arctic blue-gray colors |
| `gruvbox-dark-medium` | Retro groove dark theme, default contrast |
| `gruvbox-dark-soft` | Retro groove dark theme, softer background contrast |
| `gruvbox-dark-hard` | Retro groove dark theme, higher background contrast |
| `gruvbox-light-medium` | Retro groove light theme, default contrast |
| `gruvbox-light-soft` | Retro groove light theme, softer background contrast |
| `gruvbox-light-hard` | Retro groove light theme, higher background contrast |
| `doom-one` | One Dark, with balanced syntax colors |
| `doom-nord` | Cool blue-gray dark theme |
| `doom-gruvbox` | Warm, earthy dark theme |
| `doom-tokyo-night` | Blue-purple dark theme |
| `modus-vivendi` | High-contrast dark theme, bundled with Emacs |
| `modus-operandi` | High-contrast light theme, bundled with Emacs |

The Doom variants come from [Doom Themes](https://github.com/doomemacs/themes).
`nord` comes from the official [Nord Emacs](https://github.com/nordtheme/emacs)
repository. Select `nord` with `C-c u t` to use that implementation.
The `gruvbox-*` variants come from
[Gruvbox for Emacs](https://github.com/greduan/emacs-theme-gruvbox)
(`gruvbox-theme`, with `autothemer`). Select any variant with `C-c u t`.
Verified on 2026-11-05 with Emacs 30.2: all three theme-selection checks passed,
including Nord activation, removal of Gruber-specific colors when switching,
saved preferences, and terminal shortcut preservation.

Verified on 2026-10-27 with Emacs 30.2: all seven focused theme/completion
checks passed, including switching every listed theme and reloading the saved
preference. A fresh batch startup with Modus Operandi also preserved terminal
bindings and loaded completion faces without Gruber's dark backgrounds.

`plugins/appearance.el` keeps Gruber Darker's shared interface colors in
`my-ui-palette`, scoped to the `my-gruber-ui` companion theme. Switching away
disables those colors, allowing each theme to style selections, sidebars,
modelines, and terminal colors. Fonts remain Iosevka Term SS15 at 16 pt with Sarasa
Term SC for Chinese. Frames have 10 px of inner padding, 8 px fringes, and
subtle 1 px window dividers. Source and text buffers get 0.1 line spacing;
terminal grids retain their normal spacing.

With Gruber Darker, Company and Vertico share a muted selection color.
Nerd Icons adds monochrome file and buffer icons to completion alongside
Marginalia annotations. The
Doom Modeline emphasizes the file, cursor position, Git branch, and Flycheck
diagnostic count, while retaining input method and process indicators.
Long branch names are abbreviated to a 24-character budget; narrow windows
also use Doom Modeline's compact layout.
Project and branch labels use muted blue-gray, with amber for unsaved/warning
indicators and muted red for conflicts/errors. The selected window has a
lighter charcoal modeline and an accent bar; other windows use a darker
background and softer, regular-weight text. Filename backgrounds blend into
the surrounding modeline.

Treemacs, Dirvish, Dired, and Imenu List share muted directory colors and a
consistent selection background. Treemacs and Imenu List use about 18% of the
frame width, capped at 32 columns; they adapt when the frame width changes.
Treemacs follows the current file after a short idle delay. Search
highlights distinguish the active match in amber from other matches in a
subtle background. Selection, matching parentheses, and Flycheck diagnostics
use the same palette. ANSI and Eat's standard 16 terminal colors are also
coordinated; programs that emit explicit RGB colors retain their own colors.

Window titles show a filename or a short sidebar label followed by the project
name, such as `init.el · emacs` or `Terminal · emacs`. Project labels are cached
when entering a buffer, so redisplay does not run project detection.

Indent Bars adds faint guides in programming buffers with a stronger current
indent level. macOS uses character bars for compatibility with Emacs 30's NS
build (see the [upstream compatibility notes](https://github.com/jdtsmith/indent-bars#compatibility));
other graphical builds use thin stipple bars. Pulsar briefly highlights
the destination after navigation, including Consult, Imenu, and Xref jumps.
Org Modern styles headings, lists, checkboxes, TODO labels, tables, and agenda
entries, using the Org version bundled with Emacs.

Restart Emacs to activate the complete setup. If icons appear as boxes, run
`M-x nerd-icons-install-fonts` once and restart. To disable an effect temporarily,
use `M-x indent-bars-mode`, `M-x pulsar-global-mode`, or `M-x org-modern-mode`.

Treemacs (`s-e`) initializes an empty workspace from the current project, or
the current directory outside a project. This also recovers a blank sidebar
left by cancelling the initial directory prompt. Existing workspace projects
and the normal show/hide toggle are preserved; `C-u s-e` selects a workspace.
In an already-running session, `M-x treemacs-add-and-display-current-project`
can populate the empty sidebar immediately.

Verified on 2026-10-15 with Emacs 30.2: batch startup, terminal modeline
rendering, completion icon generation, selection colors after theme reload,
code/Org hooks, unchanged Org text, terminal spacing isolation, and full branch
labels with active/inactive modeline styling after switching between split
windows. The latest colors have not yet been checked in a graphical screenshot.

## Startup and file performance

The configuration and its checks use `if-let*` and `when-let*`, avoiding the
older macros' deprecation warnings on Emacs 31.

`early-init.el` loads the built-in `warnings` library before configuring
`warning-suppress-log-types`, which is not preloaded in Emacs 31.1. It suppresses
missing `lexical-binding` cookie warnings from older packages, including the
Gruber Darker and Nord themes, without changing their binding semantics.

Gruber Darker's legacy nil foreground/background values are normalized to
`unspecified` before applying its faces, including after theme reloads and
when deferred packages load. Other face attributes keep their original values.
The theme and annotation regressions are covered by `tests/startup-ui-tests.el`.
`tests/theme-selection-tests.el` covers switching, saved preferences, and terminal
shortcut preservation. Use these files in the focused test command below.

Straight checks package changes on saves instead of scanning every checkout
at startup. After editing a package outside Emacs, run `M-x straight-check-all`
to detect and rebuild modified packages. This tradeoff follows
[Straight's startup guidance](https://github.com/radian-software/straight.el#my-init-time-got-slower).
Yasnippet registers its bundled collection before initialization, avoiding a
second directory scan while retaining just-in-time snippet loading.

Format-All loads and checks formatter executables on the first save, including
formatting that save. Later saves use its normal hook. Manually disabling
`format-all-mode` also cancels pending automatic setup. The first save may
therefore take longer than later saves.
Java and Rust instead format through their language server, preserving project
formatter settings and the Cargo edition; automatic formatting waits until the
server is ready. `C-c t f` toggles either backend; project locals can opt out.

EditorConfig is enabled. There is no global trailing-whitespace deletion:
Markdown's two-space line breaks are preserved. A project's `.editorconfig`
can opt into trimming with `trim_trailing_whitespace = true`, with an override
for `[*.md]` where needed. Formatters use project configuration files, and a
nearby `node_modules/.bin` takes priority for tools such as Prettier.

Line numbers are enabled for code and configuration files. Prose, Org, help,
terminals, and directory listings stay free of line numbers; prose and Org use
visual wrapping without inserting line breaks into the file.

Buffers larger than 2 MiB skip automatic LSP, format-on-save, indentation
guides, Org Modern, line numbers, TODO highlighting, Git gutter updates, and
automatic Company popups. Syntax highlighting and manual completion remain
available. The size check runs before major-mode hooks; adjust
`my-large-buffer-threshold` in `local.el` to change the limit for newly opened
buffers. `lsp` and `indent-bars-mode` can still be started manually;
manual region/buffer formatting also remains available.

Company waits 0.15 seconds of idle time; its toggle uses the same setting.
Diff-Hl waits 0.8 seconds before refreshing while typing, and GPTel
autocomplete debug logging is disabled. Runtime GC remains at 16 MiB.

On this Mac with Emacs 30.2, three fresh batch processes with warm package
caches measured a median 1.11 seconds for configuration plus startup hooks,
0.35 seconds to open the first small Emacs Lisp file, and 0.064 seconds to
open a subsequent 2.4 MiB Emacs Lisp file. These are configuration/file-open
measurements, not GUI launch times, and exclude language-server startup.

Focused regression checks cover large-buffer exclusions, normal-buffer
behavior, snippet availability, completion toggling, and formatting on the
first and later saves:

```sh
emacs -Q --batch \
  --eval '(setq debug-on-error t use-package-expand-minimally t)' \
  -l early-init.el -l init.el \
  --eval "(progn (run-hooks 'after-init-hook 'emacs-startup-hook) (straight--transaction-finalize) (setq kill-emacs-hook nil))" \
  -l tests/buffer-performance-tests.el -f ert-run-tests-batch-and-exit
```

## Editing and help

Emacs starts with a fresh workspace. Workspaces are never automatically
restored at startup or saved on exit. `C-c w C-s` manually saves file buffers
and window layouts atomically to `var/workspaces.el`, keeping the previous
snapshot as `.bak`. `C-c w C-l` explicitly restores a snapshot. Manual
saving or restoration does not enable automatic persistence. Unsaved text
and running terminal processes are not serialized.

`C-x C-b` / `C-c b` open project-grouped Ibuffer. `fd-cd` searches directories
asynchronously. See [workflow controls](docs/workflows.md) for cleanup safety,
formatting switches, snapshot handling, and focused checks.

Native Dired is the default directory browser. `M-<f2>` runs `dired-jump`,
opening the current file's directory with point on that file, or moving to
the parent directory when already in Dired. `C-x C-f` on a directory also
opens native Dired. Listings show file details and put directories first;
`(` toggles details. Standard bindings apply: `RET` opens, `^` goes up,
`m` marks, `u` unmarks, `C` copies, `R` renames/moves, and `d` then `x`
deletes marked files. With two directory windows, copy/move prompts suggest
the other directory as the destination. Use `C-f` / `C-b` to move within
a filename, `C-SPC` to start a selection, and `M-w` to copy it.
Dragging from Finder into a Dired listing opens files in Emacs and directories
in Dired.

Dirvish remains available explicitly through `M-x dirvish`, with `C-c C-p`
for previews and `?` for its menu. Its global Dired override is disabled.
Restart Emacs to replace any existing Dirvish buffers with native listings.

Dired and Dirvish show Git changes in the left gutter: green for added or
untracked files, blue-gray for modified files, and red on directories containing
deleted files. Directories aggregate changes in their descendants; mixed
changes use blue-gray. Ignored and unchanged files have no marker. The colors
come from the same palette as the in-file Diff-Hl gutter. Dirvish reserves an
8 px left fringe so the markers fit.

Status refreshes asynchronously after saving a file, returning to a directory
window, or pressing `g` to refresh the listing. External changes are picked up
when returning or refreshing; there is no polling timer or per-file Git log
lookup. These temporary status processes can be cancelled without prompting.
Remote directories skip these scans. Focused checks are in
`tests/dired-tests.el` and include nested folders, staged/untracked/ignored
files, save/commit refreshes, and Dirvish rendering.

Emacs 30's built-in Which-Key shows available keys after a prefix such as
`C-c p` or `C-c l`. Winner restores window layouts with `C-c <left>` and
`C-c <right>`; Repeat mode lets supported commands repeat with a single key.
Prefix groups use English labels such as `Files`, `Workspace`, `Diagnostics`,
and `Terminal / Toggles`; the latter also retains the existing TODO and
whitespace commands.

Help, Flycheck diagnostic lists, grep results, and compilation output use the
same bottom panel slot as Eat, at about 30% of frame height. They preserve the
editor's split windows and any hidden terminal process. `q` closes/restores
the auxiliary view using Emacs's normal window history. `M-g f` searches
Flycheck diagnostics with preview; `M-g e` searches compilation errors.
`C-c d b` / `C-c d p` opens the buffer/project diagnostic list. Definition and
reference results use Consult through Xref, retaining `M-.`, `M-?`, and `M-,`.

`C-c f y` copies the absolute path of the current file or Dired entry;
`C-c f Y` copies its project-relative path. `C-c f o` reveals a local file in
Finder. `C-c f R` uses Emacs's native `rename-visited-file`, updating the visited
filename and frame title while preserving unsaved edits.

Use `C-=` to expand a selection with Expreg, and `C-M-=` to contract it.
Expreg uses Tree-sitter when available. `C-x u` opens Vundo's visual undo
history: use `f`/`b` to move forward/backward, `n`/`p` to switch branches,
`RET` to keep the selected state, or `q` to return to the original state.

Helpful handles `C-h f`, `C-h v`, `C-h k`, and `C-h x` for functions,
variables, keys, and commands. The official `yasnippet-snippets` collection
loads with Yasnippet; use `M-x yas-insert-snippet` to choose a template or
`M-x yas-describe-tables` to see snippets for the current mode.

To edit search results across files, start `C-c f g` (Consult ripgrep),
then press `C-. E` to export the results through Embark. In the exported
buffer, press `C-c C-p` to edit, then `C-c C-e` to apply changes to the file
buffers. Review and save them with `C-x s`; `C-c C-k` cancels Wgrep editing.
Wgrep does not save files automatically. For semantic symbol renaming,
use `M-x lsp-rename` instead.

Use `C-c e` to start Iedit on the symbol at point, or select text first to
match that text. To limit editing to a block, start Iedit, select the block,
then press `C-c e` again. Changes to one occurrence are mirrored to the
others; press `C-c e` with no active region to finish. `C-;` remains bound
to Embark. TODO and FIXME comments are highlighted in programming and text
buffers (Org keeps its own TODO highlighting): `C-c t n` / `C-c t p` jump
forward / backward, and `C-c t o` lists the current buffer's markers.

## Terminal, HTTP requests, and project environments

`C-c t g` or `M-x ghostel` opens a Ghostel terminal powered by libghostty.
`C-u C-c t g` creates another session; `M-x ghostel-project` opens one in the
current project root. `M-x ghostel-list-buffers` selects among Ghostel sessions.
Use `C-c C-t` for copy mode and `C-c C-j` to resume terminal input. `M-w` or
Command-C copies selected output, and Command-V pastes. Ghostel buffers are
included in Ibuffer's terminal group and protected by workspace cleanup.

Ghostel requires Emacs dynamic module support. The pinned package uses the
matching prebuilt module, stored in `var/ghostel/`; first use on a new machine
downloads it automatically. No local Zig build is needed. Its shell integration
tracks the current directory without adding commands to shell startup files.
See the [Ghostel manual](https://dakra.github.io/ghostel/) for other input modes
and optional extensions.

Verified on 2026-11-05 with Emacs 30.2 and Ghostel 0.60.0: the Apple Silicon
native module loaded successfully, and both checks in `tests/ghostel-tests.el`
passed using real local shells. They covered input/output, colored text, copying,
terminal key bindings/grouping, clean terminal layout, and zsh directory tracking.

`C-c t t` toggles a Ghostel panel along the bottom, using about 30% of the frame
height. The panel reuses the most recent live Ghostel terminal for the current
project, starting in its root directory; outside a project it uses the current
directory. Sessions are identified by the full root path, so projects with
the same name remain separate. Hiding the panel preserves the shell and any
running jobs and returns focus to the editor. Switching projects can replace
the visible panel while keeping the previous project's session running.

Use `C-u C-c t t` to create another Ghostel session for the current project.
`C-c t s` selects a project terminal, with its process status and shell
directory shown alongside its name; `C-u C-c t s` lists all projects.
Inside a terminal, `C-c t r` renames the session without changing its project.
Finished sessions remain selectable for reading their output
(`ghostel-kill-buffer-on-exit` is `nil`); selecting one does not restart the
shell. The panel toggle reuses a live session or starts a new one when none is
running.
`C-c t g` opens a full-window Ghostel session, and `M-x eat` remains available
if you explicitly need Eat. In Ghostel, `C-c C-t` enters copy mode, `C-c C-e`
enters Emacs mode, and `C-c C-j` resumes semi-char terminal input; `C-c t t`,
`C-c t s`, and `C-c t r` stay available in these modes. Terminal buffers have
no line numbers, extra line spacing, current-line overlay, or automatic Company
popup.

Select output with the mouse, then use `M-w` or `s-c` (Command-C) to copy.
These bindings work in semi-char mode as well as Emacs mode; copied Chinese
text is stripped of Eat's invisible grid padding. For keyboard selection,
enter Emacs mode with `C-c C-e`, select and copy, then use `C-c C-j` to resume
terminal input. `C-y` or Command-V pastes in semi-char mode; `C-c C-c` sends
the terminal interrupt. `C-l` goes to the shell for normal clear/redraw.

On macOS, the first Eat load compiles `eat.ti` with `/usr/bin/tic` into
`var/eat-terminfo/` and supplies that directory through `TERMINFO` to new
shells. The bundled 32-bit entries are incompatible with Apple's older
ncurses: they caused `eat-truecolor: unknown terminal type`, broken clear/
redraw, and extra `?` characters around the zsh prompt's `➜` / `✗` symbols.
The native entries preserve Eat's terminal capabilities and fix the prompt
without changing fonts. They are rebuilt only if missing or older than the
source; package files remain untouched. Restart Emacs and start a new Eat
session to apply this to the shell environment.

The package recipe includes its terminfo and shell integration files. For
directory tracking, command status markers, and prompt navigation, add this
guarded snippet to the end of `~/.zshrc` (already installed on this Mac):

```sh
if [[ -n "${EAT_SHELL_INTEGRATION_DIR:-}" && -r "$EAT_SHELL_INTEGRATION_DIR/zsh" ]]; then
  source "$EAT_SHELL_INTEGRATION_DIR/zsh"
fi
```

It is active only inside Eat; start a new terminal session after adding it.
`C-c C-p` and `C-c C-n` move between shell prompts. After `cd`, file-opening
commands in the terminal buffer use the shell's updated directory. The
terminal's project identity stays unchanged, so it can still be found by
the panel shortcut. The prior local zsh configuration was backed up under
`var/backups/zshrc-before-eat-*` before appending the integration block.

Verified on 2026-10-15 with isolated Emacs 30.2 processes: panel sizing and
focus restoration, live-process reuse after hiding, same-name project
isolation, extra sessions, directory tracking, and command exit status.
The follow-up checks also cover Unicode copying without sending shell input,
all four native terminfo entries, the cache, `/usr/bin/clear`, and actual
`C-l` input with `TERM=eat-truecolor`. A separate real-zsh comparison reproduced
the `?➜` / `?✗` prompt with the bundled entries and clean symbols with native
entries.
An additional check started the actual configured zsh and confirmed automatic
shell integration with Treemacs and the terminal panel visible together.
Run the focused checks with the startup command above, replacing its test
file with `tests/terminal-tests.el`. Graphical appearance still needs visual
confirmation in the normal Emacs window.

Workflow checks in `tests/workflow-tests.el` cover workspace filtering and
modeline updates, auxiliary-window focus, file rename/path handling, and
Finder command arguments (without opening Finder). The terminal and Dired
checks also cover session selection/renaming, finished-session output,
shared-panel reuse, and Git markers across preview toggles. Run these three
focused files with `-l tests/workflow-tests.el -l tests/dired-tests.el
-l tests/terminal-tests.el` before `-f ert-run-tests-batch-and-exit`.

Verb uses Org files for HTTP requests. For example, save this in an `.org`
file and put point in the request before pressing `C-c C-r C-r`:

```org
* Local health check :verb:
GET http://localhost:8080/health
Accept: application/json
```

`C-c C-r C-r` sends the request and displays its response; `C-c C-r C-e`
exports the request, including to curl. These bindings are local to Org mode.

Envrc loads per-project environments using the external `direnv` executable.
Install it with `brew install direnv` on macOS or `sudo pacman -S direnv`
on Arch Linux. In a project, create an `.envrc`, for example:

```sh
export APP_ENV=development
PATH_add bin
```

Review the file, then use `C-c E a` (`envrc-allow`) from a project buffer
to authorize it. Repeat this after changing `.envrc`. Use `C-c E r` to
reload the environment, or `C-c E d` to revoke authorization. Environments
are buffer-local; Envrc starts late during initialization so newly launched
project tools can use the appropriate environment. Restart an existing LSP
workspace after changing its toolchain or environment.

## PDF reading

PDF Tools uses the backend at `var/pdf-tools/epdfinfo`, outside downloaded
package files so rebuilding Straight packages does not remove it.
Install the build dependencies for your system after Straight has bootstrapped.
See [PDF Tools installation](https://github.com/vedang/pdf-tools#installation)
for other distributions and native Windows.

```sh
# macOS
brew install pkgconf poppler autoconf automake

# Debian / Ubuntu, including WSL
sudo apt install build-essential pkg-config autoconf automake libpng-dev \
  libpoppler-dev libpoppler-glib-dev zlib1g-dev
```

On macOS or Linux, build the backend from the configuration root:

```sh
mkdir -p var/pdf-tools
pdf_backend_dir="$(pwd)/var/pdf-tools"
(cd straight/repos/pdf-tools/server && ./autobuild -D -i "$pdf_backend_dir")
```

Open a `.pdf` file normally to use PDF View. If you installed `epdfinfo`
elsewhere, set `pdf-info-epdfinfo-program` to its full path in `local.el`.
`M-x my-language-tools-check` reports the configured path and whether it is
executable.

Verified on 2026-11-10 with Emacs 31.1 and Poppler 26.08.0: backend startup,
reading a six-page test PDF, text extraction, and 600-pixel PNG rendering passed.

## Language support

Opening a local source file starts the matching language server after project
settings and Envrc have loaded. Completion uses Company/CAPF, navigation uses
Xref, and diagnostics use Flycheck. Flymake is disabled when Flycheck takes
over a buffer. Files assigned to LSP wait for their server to enable Flycheck,
avoiding duplicate standalone checks during initialization. Other supported
local files use Flycheck directly; large and remote files skip automatic checks.
Inline diagnostics appear below the current line and after the code on other
lines. `M-x flycheck-annotate-mode` toggles this display for the current buffer.
Missing tools produce a message instead of
an install prompt; `M-x my-language-tools-check` reports the available paths.

| Files | Mode | Language server | Format on save |
| --- | --- | --- | --- |
| Go | go-ts-mode | `gopls` | `gofmt` from Go |
| Java | java-ts-mode | `jdtls` | JDTLS |
| Kotlin / Kotlin scripts | kotlin-mode | `kotlin-lsp` | `ktlint` |
| Rust | rust-ts-mode | `rust-analyzer` | Rust Analyzer with `rustfmt` |
| Zig / ZON | zig-mode | `zls` | `zig fmt` |
| Jai | jai-mode | `jails` | — |
| Lua | lua-ts-mode / lua-mode | `lua-language-server` | — |
| C / C++ | c-ts-mode / c++-ts-mode | `clangd` | `clang-format` |
| Python | python-ts-mode | `pyright-langserver` | `black` |
| Dockerfile | dockerfile-ts-mode | — | `dockerfmt` |
| JS / TS / TSX | native Tree-sitter modes | `typescript-language-server` | `prettier` |
| Vue 3 SFC | web-mode | `vue-language-server` + `typescript-language-server` | `prettier` |
| HTML / CSS / SCSS / JSON | built-in modes | — | `prettier` |
| YAML | yaml-ts-mode | `yaml-language-server` | `prettier` |
| TOML | toml-ts-mode | `taplo` | `taplo fmt` |
| XML / XSD / XSLT / RNG | nxml-mode | — | `xmllint` also checks syntax |
| sh / Bash | bash-ts-mode | `bash-language-server` with `shellcheck` | `shfmt` |
| Markdown | markdown-mode / gfm-mode | `marksman` | `prettier` |
| Swift | swift-mode / swift-ts-mode | `sourcekit-lsp` from Swift | `swiftformat` |
| Typst | typst-ts-mode | `tinymist` | — |

Traditional modes remain as fallbacks where available. Protobuf has a
dedicated mode. Bash LSP runs in Bash buffers. Typst supports manual formatting
through Tinymist.

### Install the language tools

The pinned Node bundle installs TypeScript, Vue, YAML, and Bash language
servers, the Vue TypeScript plugin, and Prettier under `var/language-tools`.
Install Node.js 22.22.2 or newer and npm, then run this from the checkout.
[Node.js downloads](https://nodejs.org/en/download).

```sh
./scripts/setup-language-tools
```

Install the remaining tools for the languages you use. These examples can be
run one line at a time.

**macOS**

```sh
brew install llvm
brew install go
brew install jdtls
brew install --cask kotlin-lsp
brew install ktlint
brew install zig zls lua-language-server
brew install pyright black
brew install taplo shfmt shellcheck marksman dockerfmt
brew install swiftformat tinymist
```

`clangd` may already be available through the Xcode Command Line Tools. If
using Homebrew LLVM, add `$(brew --prefix llvm)/bin` to your login shell's
`PATH`. macOS provides `/usr/bin/xmllint`. For Swift, install an
[Xcode or Swift toolchain](https://www.swift.org/install/macos/) that supplies
`sourcekit-lsp`.

**Debian / Ubuntu, including WSL**

```sh
sudo apt install clangd clang-format
sudo apt install shellcheck shfmt
sudo apt install libxml2-utils
sudo apt install python3 pipx
pipx install black
npm install -g pyright
```

On other Linux distributions, use their package manager or the upstream
releases for the tools in the table. For Windows outside WSL, use native
Windows releases and make the executables visible to Windows Emacs. The
[language setup guide](docs/languages.md#external-tool-installers) links the
upstream installers for Go, Rust, Java, Kotlin, Zig, and the remaining tools.

After installing tools, run `M-x my-language-tools-check` for the paths Emacs
resolves. To check an individual tool, evaluate `(executable-find "xmllint")`
with `M-:`, replacing `xmllint` with the expected executable name.

This bundle pins TypeScript 6.0.3 because typescript-language-server requires
its tsserver API. Compatible project TypeScript versions take precedence;
projects using the TypeScript 7 native compiler use this fallback for editing.
Vue's request forwarding accepts both the older nested messages and Volar
3.3's flat messages. The current Vue tooling targets Vue 3.

Tree-sitter sources and file associations live in `config.el`, and LSP
routing lives in `plugins/lsp.el`. See [Language setup](docs/languages.md)
for project settings and focused checks.

## Key bindings

- `C-x g`: Magit status.
- `M-<f2>`: native Dired, jumping to the current file or parent directory.
- `C-:` or `s-\`: Avy jump.
- `C-c f f`: find files with Consult and fd.
- `C-c f g`: search text with Consult and ripgrep.
- `C-c f y` / `C-c f Y`: copy absolute / project-relative file path.
- `C-c f o` / `C-c f R`: reveal in Finder / rename the visited file.
- `M-g f` / `M-g e`: search Flycheck diagnostics / compilation errors.
- `C-c d b` / `C-c d p`: show buffer / project diagnostics.
- `C-M-\`: format the active region or buffer.
- `M-.` / `M-,` / `M-?`: definition / back / references.
- `C-c l r r` / `C-c l a a`: semantic rename / code actions.
- `C-c w C-s` / `C-c w C-l`: save / restore a workspace snapshot.
- `C-c p`: Projectile commands.
- `C-c w`: Perspective workspace commands.
- `C-c c f` / `C-c c k`: Cape file / keyword completion.
- `C-c t w`: toggle whitespace display.
- `C-c t z`: toggle a centered, distraction-free Zen editing layout.
- `C-c u t`: select a color theme and remember it for the next startup.
- `C-c <left>` / `C-c <right>`: restore / redo window layouts.
- `C-=` / `C-M-=`: expand / contract the selection.
- `C->` / `C-<`: add the next / previous matching occurrence as a cursor.
- `C-c m a` / `C-c m l`: add all matches / add a cursor to each selected line.
- `C-x u`: visual undo history.
- `C-c e`: toggle simultaneous editing with Iedit.
- `C-c t t`: show / hide the current project's terminal panel.
- `C-c t g`: open Ghostel; with a prefix, create another session.
- `C-u C-c t t`: create another project terminal session.
- `C-c t s` / `C-c t r`: select / rename a terminal; prefix selects all projects.
- `C-c t n` / `C-c t p` / `C-c t o`: next / previous / list TODO markers.
- `C-c E a` / `C-c E r` / `C-c E d`: allow / reload / deny a project environment.
- `C-c C-r C-r`: send the HTTP request at point in an Org buffer.
- `C-h f` / `C-h v` / `C-h k` / `C-h x`: enhanced help.
- `s-i`: Imenu List.
- `s-e`: Treemacs.
- `M-o`: Ace Window.

On macOS, Command is Super and Option is Meta.
