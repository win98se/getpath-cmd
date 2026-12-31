# getpath-cmd
[简体中文](README.zh-Hans.md) · [正體中文](README.zh-Hant.md)

Type `getpath` and a file or folder name in Command Prompt to **print its absolute path and copy it to the clipboard** — no trailing newline when you paste.

This project is conceptually derived from [getpath](https://github.com/doggy8088/getpath) by Will 保哥 (doggy8088). It keeps the same command-line behavior as a pure batch implementation for Windows cmd.exe — no PowerShell, no installer, no runtime dependencies.

## Files

| File | Purpose |
| --- | --- |
| `getpath.cmd` | The CLI itself. Pure batch (`cmd.exe`); never launches PowerShell. |
| `gp.cmd` | Alias for `getpath.cmd`: typing `gp` runs `getpath`. |

## Install

Portable — no installer required:

1. Download the repository as a ZIP and extract it anywhere you like (for example `C:\Tools\getpath-cmd`).
2. Add that folder to your user `PATH`: *Settings → System → About → Advanced system settings → Environment Variables*, edit `Path`, and add the folder.
3. Open a new Command Prompt window.

Alternatively, copy just `getpath.cmd` and `gp.cmd` into any folder already on your `PATH`.

## Usage

```bat
getpath .
getpath "會議紀錄 12 月.md"
getpath -n README.md
getpath -- "--help"
getpath --help
gp README.md
```

| Option | Meaning |
| --- | --- |
| `-n`, `--no-copy`, `/n`, `/no-copy` | Print the path only; do not touch the clipboard. |
| `--` | Treat the next argument as a literal path (for names like `-n` or `--help`). |
| `-h`, `--help`, `/?`, `/h`, `/help` | Show usage. (`/` forms are cmd-style aliases.) |

Exactly one existing path is accepted per invocation; options may appear before or after the path (`--` still ends option parsing). Flag names are case-insensitive (`-N`, `--NO-COPY`, `/H` all work). Arguments containing `*` or `?` are rejected: they are illegal in Windows file names, and `if exist` would otherwise treat them as wildcards.

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Path (or help) printed. Also returned when the path is valid but copying failed. |
| `1` | Path does not exist or cannot be resolved. |
| `2` | Missing path, empty path, or wrong number of arguments. |

### Path resolution

Paths are normalized with `pushd`/`%CD%`, which resolves `.` and `..` and preserves the logical (typed) path. Junctions and symlinks are **not** resolved — the printed path keeps the link name.

### cmd.exe caveats

- cmd.exe expands `%` itself: a file literally named `100%.txt` must be typed as `getpath "100%%.txt"` — the same rule applies to every batch tool.
- If you call `getpath` from your own `.bat`/`.cmd` files, prefer calling it directly rather than through `call`, because `call` performs an extra round of `%` expansion — and `call getpath.cmd /?` shows `call`'s own help instead of getpath's.
- Batch files are parsed in the system ANSI codepage (e.g. GBK/CP936 on Simplified Chinese Windows, BIG5/CP950 on Traditional Chinese Windows). Interactive use handles Unicode names fine; only batch files that embed non-ASCII names need to be saved in that codepage.

### Clipboard

Copying uses `clip.exe` (built into Windows): `cmd /u` emits the path as UTF-16LE on stdin, so Unicode names paste correctly. If `clip.exe` is unavailable, the path is still printed, a warning goes to stderr, and the exit code stays `0`.

## License

MIT — see [LICENSE](LICENSE). This repository is a derivative work of [getpath](https://github.com/doggy8088/getpath); original concept and implementation © 2026 Will 保哥.
