# SBox - A sandbox command runner

This is a simple wrapper script around
[bubblewrap](https://github.com/containers/bubblewrap) that lets you easily run
commands sandboxed with some minimal readonly access to necessary directories
on a per-command basis. For example, if you run `sbox vim file.txt`, it will
have readonly access to `~/.vimrc`, but will not have access to `~/.ssh`. If
you run `sbox ssh example.com`, it will have access to `~/.ssh` and not
`~/.vimrc`.

`sbox` will always have read-write access to the *current* directory.

## LLMs

One intended use case is for sandboxing coding agents. You shouldn't have to
trust the company that makes the coding agent to not snoop around in your
`~/.ssh` directory or read the code in other repositories. So, you can prevent
that happening using `sbox claude`, etc. to limit the agents to only working in
the current directory, while still allowing some basic readonly access to other
parts of your filesystem like `/usr/local/bin`, etc.

## Configuration

Configuration lives in `${XDG_CONFIG_HOME:-~/.config}/sbox/`. `make install`
copies the defaults from `config/` there without overwriting any files you have
already edited. (If that directory doesn't exist, `sbox` uses the `config/`
directory next to the script.)

- `default` is applied to every command.
- `commands/NAME` is applied when running `NAME`. A trailing version number is
  ignored, so `sbox python3.12` falls back to `commands/python`.

Each line is a directive:

| Directive        | Meaning                                                  |
|------------------|----------------------------------------------------------|
| `r PATH`         | Read-only bind (skipped if it doesn't exist)             |
| `rw PATH`        | Read-write bind (skipped if it doesn't exist)            |
| `tmpfs PATH`     | Empty, writable tmpfs                                    |
| `rpath VAR [DEFAULT]`  | Read-only bind each path in colon-separated `$VAR` (or `DEFAULT` if it is unset or empty) |
| `rwpath VAR [DEFAULT]` | Like `rpath`, but read-write |
| `env VAR`        | Pass `$VAR` through if it is set                         |
| `env VAR=VALUE`  | Set `VAR` inside the sandbox                             |
| `include NAME`   | Also load `commands/NAME`                                |

For example, `~/.config/sbox/commands/foo`:

```
# Settings for foo
r ~/.config/foo
rw ~/.cache/foo
env FOO_HOME
include git
```

Paths and defaults may start with `~`; `env` values are used literally.
Mounts are applied in order (`default` first, then `commands/NAME`), so later
lines go on top of earlier ones.
Lines starting with `#` are comments.
