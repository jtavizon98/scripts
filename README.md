# Personal Scripts

Small command-line utilities and desktop helpers for a Linux workstation.

## Installation

Clone the repository at `~/.scripts` so scripts can find their supporting
shared suspend helper, then add it to `PATH`:

```bash
git clone https://github.com/jtavizon98/scripts.git ~/.scripts
echo 'export PATH="$HOME/.scripts:$PATH"' >> ~/.bashrc
```

Reload the shell or start a new terminal. The scripts expect the external
commands used by their desktop environment, such as `notify-send`, `dunstify`,
`playerctl`, `wpctl`, `xbacklight`, `grim`, `slurp`, `swappy`, and `systemctl`.

## Utilities

- `ariadne`: Record which node a multiplexed SSH alias landed on and which tmux
  sessions were left there, so an interrupted session can be found again. Hosts
  are discovered from the SSH configuration. See the Ariadne section below.

  ```bash
  ariadne                            # overview of every known host
  ariadne show lab-server            # where the last session was left
  ariadne connect lab-server --last  # reattach to the recorded node
  ```

- `beam`: Convert a PDF into a PowerPoint presentation.

  ```bash
  beam --input_pdf slides.pdf --output_pptx slides.pptx
  ```

- `compyltex`: Compile a LaTeX document with `pdflatex` or LuaLaTeX.

  ```bash
  compyltex paper.tex
  compyltex --lua paper.tex
  ```

- `e18nodes`: Report free memory, load and user count on the E18 interactive
  nodes, so a node is chosen from measurement rather than habit. Probes run in
  parallel and an unreachable node is reported instead of stalling the table.

  ```bash
  e18nodes            # table of every node
  e18nodes -n 28      # mark which nodes have at least 28 GB available
  ```

- `hermes`: Mount and manage known SSHFS locations. Host aliases and remote
  paths are configured in `~/.config/hermes/config.json` (see
  `config.example.json` for the format). Bash completions are in
  `completions/hermes.bash` and query `hermes` itself to stay in sync with the
  config.

  ```bash
  # Create config from the example:
  cp config.example.json ~/.config/hermes/config.json
  chmod 600 ~/.config/hermes/config.json
  # Edit to add your own hosts and directories.

  hermes bring --host_alias my-desktop --local_path ~/mnt/projects
  hermes list
  hermes drop --local_path ~/mnt/projects
  ```

- `notifylib.py`: Shared notification and sound helpers. It can also send a
  notification directly for shell scripts:

  ```bash
  python3 notifylib.py volumectl 'Volume: 50%' --value 50
  ```

- `notify-spotify`: Display notifications for Spotify metadata changes.
- `pylight`: Adjust X11 display brightness.
- `screenshot`: Capture and annotate a screenshot with `grim`, `slurp`, and
  `swappy`.
- `suspend`: Lock the screen, pause media, mute audio, and suspend the system.
- `toggle-touchpad.py`: Toggle the touchpad on X11 or Wayland.
- `toggle_colors [dark|light]`: Switch the desktop between Catppuccin Macchiato
  (Mocha for terminals, deliberately) and Latte, or apply one mode. It writes only untracked theme files that the
  tracked configs include (listed in the dotfiles README), plus the generated
  `themes/powermenu-colors.rasi`; run `toggle_colors dark` once on a new
  machine. Applications with native terminal or system-theme detection are
  intentionally not managed by this script.
- `tzync`: Copy or synchronize explicitly configured local directories to an
  rclone remote. Copying never deletes remote files; synchronization always
  shows a dry-run diff and requires interactive confirmation.
- `volumectl`: Adjust or mute the default PipeWire audio sink.
- `wyspr` has moved to its standalone repository at `~/.software/wyspr`.
- `uncertainty.py`: Python helpers for estimating statistical uncertainties.

Run any utility with `--help` for its complete argument list.

## Ariadne

`ariadne` keeps the thread back to the host and node where work was left. It
reuses an existing control master for its probes, so it never triggers an extra
authentication prompt.

The problem it solves is round-robin DNS. A shared login alias resolves to a
different node on every connection, while tmux sessions and long-running jobs
are node-local. Connection multiplexing pins the node only while the master
lives, and powering off the laptop kills the master regardless of
`ControlPersist`. Without a record, the next day's connection lands on an
arbitrary node and the previous session is effectively lost.

```bash
ariadne                            # overview of every known host
ariadne show lab-server            # where the last session was left
ariadne record lab-server          # refresh the record before shutting down
ariadne record                     # sweep: record every host with a live master
ariadne record all                 # the same sweep, spelled out
ariadne connect lab-server         # authenticate once, record, attach
ariadne connect lab-server --last  # attach directly to the recorded node
```

A sweep only probes hosts that already have a live control master. Probing a
host without one makes `ssh` open a fresh connection, which blocks on the TCP
timeout for anything currently unreachable, so an unfiltered sweep would stall
for minutes on a host that is merely away. Hosts without a live master are left
untouched, keeping their previous record intact. The sweep exits non-zero when
no host was live.

Nothing is hardcoded. Hosts are discovered by reading `~/.ssh/config` and
`/etc/ssh/ssh_config`, following `Include` directives, and a host is trackable
when `ssh -G` reports a `ControlPath` for it. Aliases that come from `Match`
patterns rather than literal `Host` lines cannot be enumerated, so any host that
already has a record is listed too. `ARIADNE_HOST` sets an optional default
alias for `show` and `connect`; `record` ignores it, because a bare `record`
sweeps every host and so already covers it.

`show` and `list` read only the local log and check the control socket, so they
work offline and never open a connection. Records are appended to
`${XDG_STATE_HOME:-~/.local/state}/ariadne/<alias>.log` as timestamp, node, and
comma-separated tmux session names.

`connect --last` overrides only the hostname and keeps the alias, so `User`,
`ProxyJump`, and the rest of its configuration still apply. Connecting to
`user@node` directly would drop `ProxyJump` on gateway-protected hosts and
hang.

To enable Bash completion, source the completion file from your shell setup:

```bash
source ~/.scripts/completions/ariadne.bash
```

## Tzync

Install and configure [rclone](https://rclone.org/) first. Then create tzync's
private configuration from the example:

```bash
mkdir -p ~/.config/tzync
cp ~/.scripts/tzync.example.json ~/.config/tzync/config.json
```

Edit the named profiles so that each maps one exact local directory to one
directory on the configured remote. Global and per-profile `exclude` arrays
accept rclone exclude patterns. Tzync does not store rclone credentials.

```bash
tzync list
tzync diff university-thesis
tzync copy formal-banking
tzync sync
tzync sync formal-banking university-thesis
```

`copy` uploads additions and replacements immediately but leaves remote-only
files untouched. `sync` is a one-way mirror: it may delete remote-only files,
so it refuses non-interactive use, previews every change, and requires typing
`sync` before it starts. With no profile arguments, `diff`, `copy`, and `sync`
show a numbered multi-selection prompt. The preview markers are `+` for upload,
`*` for replacement, `-` for deletion, and `!` for an error.

To enable Bash completion, source the completion file from your shell setup:

```bash
source ~/.scripts/completions/tzync.bash
```

## Powermenu

`powermenu` is a Rofi-based session and power control menu. Its palette follows
the light/dark mode selected by `toggle_colors`.

## Notifications

Python utilities use `notifylib.py` for consistent application names,
replacement IDs, urgency, progress values, icons, and optional sounds. Add a
new application name to `NOTIFICATION_IDS` before using it with `notify_send`.

## Archived

The `archive/` directory contains `Rune` and `morpheus`, older utilities that
are retained for reference but are no longer part of the active script set.
They have been sanitised to use portable shebangs and generic placeholder
paths; a local `paths` module is required to resolve directories at runtime.

## License

These scripts are shared as a commons. You are free to study, adapt, and
redistribute them. Please preserve attribution and share substantial
improvements under the same terms.

Licensed under the GNU General Public License version 3.
