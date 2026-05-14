# Neovim cheatsheet

## Git

Daily hunk flow:

| Key | Action |
| --- | --- |
| `]c` | next hunk |
| `[c` | previous hunk |
| `<leader>gp` | preview hunk |
| `<leader>gs` | stage hunk / visual selection |
| `<leader>gr` | reset hunk / visual selection |
| `<leader>gu` | undo staged hunk |
| `<leader>gS` | stage whole buffer |
| `<leader>gR` | reset whole buffer |

Command center / larger views:

| Key | Action |
| --- | --- |
| `<leader>gg` | Fugitive git status (`:Git`) |
| `<leader>gv` | open Diffview |
| `<leader>gq` | close Diffview |
| `<leader>gh` | current file history |
| `<leader>gH` | repo history |
| `<leader>gb` | blame current line |
| `<leader>gd` | diff current file |

Merge conflicts:

| Key | Action |
| --- | --- |
| `]x` | next conflict |
| `[x` | previous conflict |
| `<leader>co` | choose ours |
| `<leader>ct` | choose theirs |
| `<leader>ca` | choose both/all |
| `dx` | choose none / delete conflict region |

Rules:

- Small change in current file → Gitsigns.
- Git command/status/commit/push/pull → Fugitive.
- Big diff, history, merge conflicts → Diffview.

## Orgmode

Core workflow:

| Key | Action |
| --- | --- |
| `<leader>oc` | capture task/thought |
| `<leader>oa` | open agenda |
| `<leader>ot` | next TODO state |
| `<leader>oT` | previous TODO state |
| `<leader>os` | schedule task |
| `<leader>od` | set deadline |
| `<leader>or` | refile task |
| `<leader>op` | go to parent heading |

Navigation in org files:

| Key | Action |
| --- | --- |
| `]]` | next same-level heading |
| `[[` | previous same-level heading |
| `}` | next visible heading |
| `{` | previous visible heading |
| `g{` | parent heading |

