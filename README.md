# Dotfiles

## Doom Emacs for web development

Copy the files in [`doom/`](doom/) into your Doom user directory (`DOOMDIR`).
On Linux, macOS run these commands in the same environment
where you run Doom. Use the npm global prefix for that environment.

```sh
npm install --global typescript@7 oxlint oxfmt \
  @tailwindcss/language-server vscode-langservers-extracted yaml-language-server
doom sync --env
```

Make sure Node and npm's global executable directory (`$(npm prefix -g)/bin` in
these environments) are on `PATH` before syncing.
Restart Emacs after syncing. Allow Doom to install any missing Tree-sitter grammars
when opening files for the first time.

- **TypeScript, JavaScript and React** use Doom's Tree-sitter modes and Corfu
  completion. The native TypeScript server runs `tsc --lsp --stdio` from the
  project's npm TypeScript 7+ install, with the shared npm install available
  for projects without a local TypeScript dependency. Install `@types/node`
  and React's types in projects that use them.
- **Tailwind CSS** uses the project's installed `tailwindcss`. Tailwind v3
  uses its config file and v4 uses a CSS entrypoint importing Tailwind.
  The Tailwind server runs alongside TypeScript and the HTML/CSS servers.
- **Oxlint and Oxfmt** prefer project-local binaries. Oxlint reports
  diagnostics and offers fixes through LSP. Apheleia runs Oxfmt on save and
  through `SPC c f`, using the actual filename to resolve project settings.
- **Magit and Forge** open with `SPC g g` and `SPC g '` respectively.
  Set up credentials for your host as described in the
  [Forge manual](https://docs.magit.vc/forge/Initial-Setup.html), then add the
  repository from Magit with `M-x forge-add-repository`.

## Doom keyboard shortcuts

Press `Esc` to enter Evil Normal mode. `SPC` means Space, and keys
listed with spaces are pressed in sequence. Uppercase letters use Shift.
`C-x` means Ctrl+x, and `M-x` is usually Alt+x. Pause after a prefix
such as `SPC c` to see its available commands in Which Key.

### Files, projects and running code

| Shortcut | Action |
| --- | --- |
| `SPC SPC` or `SPC p f` | Find a file by name in the current project. |
| `SPC /` | Search for text across the project. Press Enter to open a result. |
| `SPC p p` | Switch to a known project. |
| `SPC .` | Open a file by path. |
| `SPC ,` | Switch between open buffers. |
| `SPC f s` or `C-x C-s` | Save the buffer. Oxfmt runs on save for supported files. |
| `SPC o t` | Toggle Vterm to run commands such as `pnpm dev`. |
| `SPC c c` | Run a command in the compilation buffer, such as `pnpm exec tsc --noEmit`. |
| `SPC c C` | Repeat the last compilation command. |
| `SPC o r` | Open the Node.js REPL in another window from a JS or TS buffer. |
| `SPC c s` | Send the selected region or buffer to the REPL. Send JavaScript to the Node.js REPL. |

### TypeScript, React, Tailwind and Oxc

Place the cursor on a symbol before using navigation or rename commands.

| Shortcut | Action |
| --- | --- |
| `SPC c d` | Jump to the symbol's definition. |
| `SPC c t` | Jump to its type definition. |
| `SPC c D` or `SPC c R` | Find references. `SPC c R` is the custom LSP binding. |
| `SPC c r` | Rename a symbol and update references known to the language server. |
| `SPC c k` | Look up documentation for the symbol. |
| `SPC c j` | Search the current LSP workspace for symbols. |
| `SPC c o` | Organize imports. |
| `SPC c x` | List diagnostics, including TypeScript and Oxlint messages. |
| `SPC c a` | Show available code actions at point, including quick fixes. |
| `SPC c f` | Format the buffer or selected region with Oxfmt in supported files. |
| `SPC c l` | Open the LSP command menu. |

In Insert mode, type something like `process.` or start a Tailwind
class inside `className`. In the Corfu popup, use `C-n` and `C-p` to
move between candidates and Enter to accept the selected candidate.

Use `M-x lsp-describe-session` to see connected servers or
`M-x lsp-workspace-restart` to restart the current buffer's workspace.

### Magit and Forge

| Shortcut | Action |
| --- | --- |
| `SPC g g` | Open Magit status. |
| `SPC g /` | Open the Magit command menu. |
| `SPC g b` | Switch branches. |
| `SPC g s` | Stage the hunk at point from the file buffer. |
| `SPC g S` / `SPC g U` | Stage or unstage the whole current file. |
| `SPC g L` | Show the current file's Git history. |
| `SPC g B` | Show Git blame for the current file. |
| `SPC g '` | Open the Forge command menu. |

In Magit status, use Tab to expand a file or hunk, `s` to stage it,
and `u` to unstage it. Press `c c` to commit, write the message,
and finish with `C-c C-c` or cancel with `C-c C-k`. Press uppercase
`P` for the push menu or uppercase `F` for the pull menu.

After authenticating and adding the repository to Forge, use
`M-x forge-list-issues` and `M-x forge-list-pullreqs` to browse topics.
Use `M-x forge-create-issue` or `M-x forge-create-pullreq` to start a new one.

Press `C-h b` to list bindings for the current buffer. Press `C-h k`
and then a key sequence to see which command it runs.

## Go and Rust

Install Go, then install the Go language server and Delve:

```sh
go install golang.org/x/tools/gopls@latest
go install github.com/go-delve/delve/cmd/dlv@latest
rustup component add rust-src rust-analyzer rustfmt clippy
doom sync --env
```

Include your Go bin directory (`GOBIN` or `$(go env GOPATH)/bin`) and
`~/.cargo/bin` on PATH before syncing. Open Go files in a project with a
`go.mod` or `go.work`, and Rust files in a Cargo project. Doom starts
`gopls` or `rust-analyzer` automatically. Go uses `gofmt` on save.
Rust uses `rust-analyzer` to format with the project's edition when attached
and runs Clippy for diagnostics. The LSP shortcuts above work in both languages.

| Action | Go | Rust |
| --- | --- | --- |
| Run | `SPC m b r` | `SPC m b r` |
| Build | `SPC m b b` | `SPC m b b` |
| Run all tests | `SPC m t a` | `SPC m t a` |
| Run test at point | `SPC m t s` | `SPC m t t` |
| Debug | `M-x dape`, select `dlv` | Run `cargo build`, then use `M-x dape` with `rust-gdb :program "target/debug/your-binary"` |

The Rust debugger requires GDB 14.1+ with DAP support. Set a breakpoint with
`M-x dape-breakpoint-toggle` before starting a session.
