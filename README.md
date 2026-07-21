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

- `beam`: Convert a PDF into a PowerPoint presentation.

  ```bash
  beam --input_pdf slides.pdf --output_pptx slides.pptx
  ```

- `compyltex`: Compile a LaTeX document with `pdflatex` or LuaLaTeX.

  ```bash
  compyltex paper.tex
  compyltex --lua paper.tex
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
- `toggle_colors`: Switch the configured desktop theme between light and dark.
  All file paths are relative to `$HOME`.
- `volumectl`: Adjust or mute the default PipeWire audio sink.
- `wyspr`: Record dictation, transcribe it, and deliver the result to the
  clipboard or focused application.
- `uncertainty.py`: Python helpers for estimating statistical uncertainties.

Run any utility with `--help` for its complete argument list. `wyspr` supports
`record` and `status` subcommands.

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
