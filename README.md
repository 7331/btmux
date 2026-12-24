<div align="center">

# btmux

**tmux for agents, written in [Blood](https://github.com/anomalyco/blood).**

</div>

Start a program in the background, type into it, read its screen, and see whether it's still alive. btmux takes the
same commands and flags as tmux 3.5a and gives the same output, messages and exit codes, so a script written for
tmux works as it is.

```sh
btmux new-session -d -s api 'npm run dev'
btmux capture-pane -p -t api -S -40
btmux send-keys -t api C-c
btmux list-panes -a -F '#{session_name} #{pane_current_command} #{pane_dead}'
```

## What it does

| Command | Flags |
|---|---|
| `new-session` | `-d -s -n -c -x -y` |
| `new-window` | `-d -t -n -c` |
| `respawn-pane` | `-k -c -t` |
| `send-keys` | `-t -l` |
| `capture-pane` | `-p -t -S -E -J -e` |
| `display-message` | `-p -t -F` |
| `list-sessions`, `list-windows`, `list-panes` | `-F`, `-t`, `-a`, `-s` |
| `has-session`, `kill-session`, `kill-server` | `-t` |
| `set-option`, `show-options` | `-g -w -p -t -u -v -q` |

The options are `remain-on-exit`, `history-limit` and `automatic-rename`. Short names (`ls`, `neww`) and beginnings
(`list-p`) work too. A tmux command or flag that isn't here ends with an error that names it.

## What's different from tmux

- You can't attach to a session or split a window.
- It has its own sockets in `/tmp/btmux-UID/`, so it runs next to tmux and never touches your tmux sessions.
- Programs inside find `BTMUX` and `BTMUX_PANE` instead of `TMUX` and `TMUX_PANE`.
- A pane keeps 50,000 lines of history instead of 2,000.
- It doesn't read `~/.tmux.conf`.

## Build it

You need Linux, Blood 0.0.22 and clang 19.

```sh
mkdir -p build && BLOOD_CC=/usr/bin/clang-19 blood build btmux.main -o build/btmux
```

## Code

```
main.blood     runs the client or the server
client/        sends your command to the server and starts one when there is none
server/        one loop that serves every client and every pane
commands/      finds the command you typed, reads its flags and words its errors
sessions/      sessions, and what -t means
windows/       windows, their names and their layout
panes/         programs, their screens, and reading those back
keys/          the bytes behind Enter, C-c and Up
formats/       #{session_name} and everything else in -F
options/       the three options and where they are kept
```

`./check.sh` checks, builds and tests everything. The tests run the same commands through the real tmux 3.5a and
through btmux, and expect the same answer.
