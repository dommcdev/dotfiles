# Agent guidelines for these dotfiles

Personal dotfiles + Ansible setup for Arch (primary), Fedora, Ubuntu, and macOS.
See `ansible/notes.md` for Ansible-specific notes.

## The #1 rule: simple and clean beats clever

Write the most boring, obvious version that works. If a change feels like it
needs a clever expression, a cleanup task, or a fallback, stop and ask whether
it's actually needed. It almost never is.

### What a bad first attempt looked like

An earlier attempt at "migrate GUI apps to Linux Homebrew casks + add OBS,
Amberol, Firefox, Remmina, FreeRDP" was overengineered and had to be redone.
It included:

- **Backwards-compat cleanup:** a shell task that grepped and deleted
  leftover launchers from the old Zed installer. Not wanted. If the install
  method changes, just change it.
- **Version branching:** `"{{ 'freerdp-x11' if distribution_major_version >= 26 else 'freerdp3-x11' }}"`.
  Assume current distro releases (Ubuntu/Debian 26+). Just write `freerdp-x11`.
- **Convoluted Jinja instead of plain lists:**
  `name: "{{ common_pkgs + (['org.onlyoffice...'] if is_arch else extra_pkgs) }}"`
  replaced a clear per-OS dict. Keep the existing per-`os_family` list
  pattern.
- **Unneeded global overrides:** a `module_defaults` block in `main.yml` to set
  the `homebrew_cask` path, even though other tasks already use
  `homebrew_cask` on Linux without it.
- **Duplicated environment setup:** hardcoding Linuxbrew `PATH` and
  `HOMEBREW_CASK_OPTS` in `scripts/update`, duplicating `zsh/zshenv`.
  The fix was to run the script through zsh in the systemd unit
  (`ExecStart=/usr/bin/zsh -c .../scripts/update`) so `zshenv` stays the
  single source of truth.
- **Scope creep:** a Python script that pulled OpenCode Desktop settings out
  of its SQLite DB, scrubbed fields, and wrote JSON. It was only one-way and
  added moving parts. If a todo item has no clean solution, say so and leave
  it on the todo list. Don't build a half-solution.

### What the good version looks like

- One task per install method, each with a plain per-distro list:
  native packages → Flatpaks → Homebrew casks (Ubuntu/Fedora) → casks (macOS).
- Brief comments only where something is non-obvious, e.g.
  `# apt's firefox is a snap wrapper`.
- No conditionals beyond `is_arch` / `is_ubuntu` / `is_fedora` / `is_macos`
  / `is_headless` / inventory flags.
- Net diff is small and reads like the rest of the repo.

## Preferences

- **No backwards compatibility.** No migrations, no cleanup of old installs,
  no fallbacks for old distro versions.
- **Assume latest distro releases.** Ubuntu/Debian is 26+.
- **Package source preference (non-Arch):** Homebrew cask (if a real Linux
  build exists) > distro package > Flathub. Avoid custom repos, COPRs and
  `curl | sh` installers when a cask exists. Homebrew lists Linux variations
  for some macOS-only casks (e.g. `obs`, `discord`), so check that the Linux URL
  is actually a Linux build.
- **Arch:** official repos / CachyOS repos first, then AUR.
- **Follow existing patterns.** Look at neighboring task files before
  inventing structure. Don't create a new task file for 2–3 tasks; put them
  in an existing one (e.g. `ansible/tasks/misc.yml`).

## Before finishing

- `ansible-playbook ansible/main.yml --syntax-check` (run from `ansible/`)
- `bash -n` on any edited shell script
- Reread your diff and cut anything that isn't strictly needed.
