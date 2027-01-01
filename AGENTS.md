# AGENTS.md

## 1. Project Overview

This repository (`JavaliMZ/setup_kali`) automates the setup of a personal Kali Linux penetration-testing workstation.

The goal is to turn a **minimal Kali Linux installation into a fully configured, ready-to-use workstation** for professional security assessments.

Each installation targets a separate, disposable VM dedicated to an individual client engagement. The VM is configured once, used during the engagement, and discarded afterwards.

The project must prioritize:
- Reliability and reproducibility.
- Fast and fully automated installation.
- Minimal unnecessary complexity.
- Preservation of existing personal tools and configurations.
- Easy maintenance and troubleshooting.

Do not turn this project into a general-purpose Linux installer.

## 2. Target Environment

Strictly support:

- Kali Linux only.
- Minimal Kali installation as the starting point.
- XFCE desktop environment.
- i3 window manager integrated into the XFCE session.
- LightDM display manager.
- Default installation user: `kali`.
- Virtual machines only.

Do not add support for Ubuntu, Debian, Arch Linux, or other distributions.

The installer must verify the operating system and virtualization environment before making system changes.

## 3. Core Development Rules

### 3.1 Preserve existing functionality

The current `setup.sh` and repository files are the baseline.

Before modifying anything:
1. Inspect the complete repository.
2. Understand the purpose of every existing script and configuration.
3. Identify dependencies between components.
4. Preserve existing tools, aliases, shortcuts, layouts, and personal preferences.

Do not remove or replace existing functionality simply because another implementation looks cleaner.

Remove something only when:
- It is explicitly excluded by the requirements below.
- It is demonstrably obsolete.
- It is redundant or unnecessary.
- Its removal does not break another component.

When uncertain, preserve it.

### 3.2 Explicit exclusions

Do not install:

- Burp Suite (already installed on the host).
- Text editors or IDEs.
- Obsidian or other note-taking applications.
- General productivity applications.
- Unnecessary desktop applications.

Do not install applications simply because they are commonly included in penetration-testing distributions.

Personal configuration files may be retained when useful, even if the corresponding application is not installed by this project.

### 3.3 No unnecessary changes

Avoid:
- Unnecessary abstractions.
- Excessive dependencies.
- Complicated frameworks.
- Overengineering.
- Cosmetic refactoring without practical benefits.
- Duplicated functionality.
- Unrequested features.

Prefer simple Bash scripts and standard Kali utilities.

## 4. Installation Requirements

The installation must be:

- Fully automatic.
- Non-interactive.
- Idempotent.
- Modular.
- Safe to execute more than once.

No interactive questions, menus, or manual confirmation prompts.

### 4.1 Idempotency

Running the installer multiple times must not:
- Duplicate configuration entries.
- Append repeated repository settings.
- Create duplicate startup entries.
- Corrupt existing configurations.
- Reinstall or rebuild components unnecessarily.
- Overwrite unrelated user data.

Check whether a component is already installed or configured before changing it.

Use deterministic configuration files and atomic writes where appropriate.

### 4.2 Error handling

Implement hybrid error handling:

- Critical failures must stop the installation.
- Non-critical failures must be recorded and installation must continue.
- Display a clear summary at the end.
- Identify successful, failed, and skipped components.
- Return a non-zero exit status if any required component failed.

Do not silently ignore errors.

Use meaningful logging and readable terminal output.

### 4.3 Installation and updates

The initial setup must install and configure the workstation without performing an unnecessary full system upgrade.

Provide a separate update command that updates:
- APT packages.
- Go-installed tools.
- Python/pipx applications.
- Other supported installed tools.
- Nuclei templates, where appropriate.

The update operation must be independent of the initial setup.

## 5. Software Installation Strategy

Use the following priority:

1. APT: prefer official Kali repositories whenever a suitable package exists.
2. Go: use Go installation for tools distributed through Go modules.
3. pipx: use for standalone Python CLI applications.
4. GitHub: use official upstream repositories when no suitable alternative exists.

Do not install Python applications globally with `pip`.

For GitHub installations:
- Prefer official upstream repositories.
- Pin versions or commits when practical and appropriate.
- Avoid downloading and executing arbitrary scripts without inspection.
- Handle download and installation failures.
- Do not require GitHub authentication.

Git may be used during installation when required. The resulting VM must not depend on a Git workflow.

Never perform `git push`, create commits, or publish VM data.

## 6. Required Tool Categories

The workstation is intended for professional penetration testing and security assessments.

Maintain and organize tools around these areas:

### Web Application Security
- Reconnaissance.
- DNS and subdomain enumeration.
- HTTP analysis.
- Content discovery.
- Web vulnerability testing.
- Fuzzing.
- Nuclei and its templates.
- TLS and certificate inspection.

### Active Directory
- Active Directory enumeration.
- LDAP and SMB interaction.
- Kerberos assessment.
- ADCS assessment.
- Windows network protocols.
- BloodHound-compatible collection and analysis tools where appropriate.

### Network Security
- Network discovery.
- Port scanning.
- Packet analysis dependencies.
- SMB and other network protocol utilities.
- Network enumeration.
- Supporting transfer and listener utilities.

### OSINT
- Domain and infrastructure intelligence.
- DNS intelligence.
- Public information gathering.
- Supporting reconnaissance utilities.

Do not add tools merely to increase the tool count.

Prefer one reliable tool per purpose unless there is a clear reason to keep alternatives.

## 7. Existing Components That Must Be Reviewed and Preserved

The current installer includes the following components. Treat them as the baseline and verify their dependencies and installation methods before changing them.

### APT packages

Existing package list:

- git
- nala
- libpcap-dev
- pipx
- i3
- alacritty
- picom
- rofi
- python3-i3ipc
- podman
- feh
- seclists
- golang
- fzf
- moreutils
- jq
- xclip
- massdns
- netexec
- nmap
- html2text
- htop
- bat
- python3-impacket
- goshs
- isc-dhcp-client

Additional packages may be required to support the existing configurations and desktop shortcuts.

Audit dependencies before deciding whether a package is unnecessary.

### Go tools

Preserve:
- ProjectDiscovery PDTM.
- check-tls-cert.
- smap.
- Nuclei tools managed through PDTM.

### Python tools

Preserve:
- `JavaliMZ/javali_tools`.
- `JavaliMZ/pylog`.

Install Python CLI applications through pipx.

### Personal configurations

Preserve and review:

- `.zshrc_javali`
- `.tmux.conf`
- `.nanorc` (configuration only; do not install Nano solely for it)
- `alacritty.toml`
- `config` (i3 configuration)
- `alternating_layouts.py`
- `wallpaper.jpg`

Preserve personal aliases, shell behavior, terminal preferences, i3 shortcuts, and custom layouts.

### Nuclei templates

Preserve the custom templates from:

`https://github.com/JavaliMZ/nuclei-templates`

Ensure installation is repeatable and does not create duplicated or nested template directories.

Keep personal templates separate from upstream templates.

### Podman

Preserve Podman and its Docker-compatible image registry configuration.

Registry configuration must be managed idempotently. Never append duplicate entries to system configuration files.

## 8. Desktop Environment: XFCE + i3

The intended desktop is XFCE with i3 acting as the window manager.

Do not replace XFCE with a standalone i3 desktop.

### Requirements

- Keep XFCE as the desktop session.
- Use i3 instead of `xfwm4`.
- Keep the XFCE panel (`xfce4-panel`).
- Preserve the existing i3 configuration and shortcuts.
- Keep Alacritty, Picom and Rofi integration.
- Preserve the custom alternating layouts script.
- Configure Portuguese keyboard layout (`pt`).

### XFCE shortcuts

Remove conflicting XFCE keyboard shortcuts so i3 controls window-management shortcuts.

This includes:
- XFCE window-manager shortcuts.
- XFCE global/application shortcuts that conflict with i3.

Do not blindly remove unrelated XFCE configuration.

The operation must be repeatable.

### Session integration

Investigate and implement a reliable XFCE+i3 integration.

Ensure:
- `i3` starts as the session window manager.
- `xfwm4` does not start alongside i3.
- `xfdesktop` does not interfere with the intended desktop behavior.
- The XFCE panel continues working.
- The session starts correctly after LightDM autologin.
- Restarting or logging into the session does not create duplicate processes.

Use supported XFCE configuration mechanisms and verify behavior on current Kali.

Use the EndeavourOS XFCE+i3 tutorial as a reference, adapting it to Kali rather than copying distribution-specific commands:

https://forum.endeavouros.com/t/tutorial-easy-setup-endeavour-xfce-i3-tiling-window-manager/13171

## 9. LightDM and Session Behavior

Preserve the existing LightDM configuration.

Current intended behavior:

- `lightdm-gtk-greeter`.
- Automatic login for user `kali`.
- Zero-second autologin timeout.
- No password prompt during normal VM startup.

Preserve the existing XFCE power configuration:

- Disable the screensaver.
- Disable automatic screen locking.
- Disable automatic AC suspension.
- Disable automatic hibernation.
- Disable display power management and automatic blanking on AC.

Do not introduce unrelated display-manager customization.

## 10. Firefox Local Dashboard

Create a local Firefox homepage/dashboard inside this repository.

Reference project:

https://github.com/haccer/hacking-lab

Use it as inspiration for the design and organization, not as a reason to copy the entire project.

### Requirements

- Modern, clean and visually appealing interface.
- Dark theme.
- Useful penetration-testing shortcuts.
- Organized categories for Web, Active Directory, Network and OSINT.
- Useful documentation and reference links.
- Locally hosted assets.
- No mandatory external APIs or remote assets.
- Must open and work without internet access.

External links may be included as shortcuts, but the dashboard itself must function offline.

Configure Firefox to open the local dashboard as its homepage and startup page.

Do not install browser extensions or additional applications unless explicitly required.

Respect the reference project's license and intellectual property. Prefer an original implementation.

## 11. Configuration Management

Use regular file copies rather than symlinks.

The repository is the source of configuration files, not a live configuration directory.

The VM is disposable and does not need to synchronize its configuration with GitHub after installation.

Requirements:
- Copy files to their correct locations.
- Create required directories.
- Set appropriate permissions.
- Back up existing files before replacing them.
- Avoid replacing unrelated files.
- Keep configuration files organized in the repository.

Do not introduce a complex dotfiles manager.

## 12. Project Structure

Keep the project modular but simple.

A possible structure:

```text
setup_kali/
├── AGENTS.md
├── README.md
├── setup.sh
├── update.sh
├── scripts/
│   ├── common.sh
│   ├── packages.sh
│   ├── tools.sh
│   ├── configurations.sh
│   ├── desktop.sh
│   └── dashboard.sh
├── configs/
│   ├── i3/
│   ├── alacritty/
│   ├── shell/
│   └── tmux/
└── dashboard/
    ├── index.html
    ├── assets/
    ├── css/
    └── js/
```

This is a suggested structure, not a mandatory layout.

Do not create a separate script for every trivial operation.

Keep shared functions centralized and avoid duplicated logic.

## 13. Testing and Validation

Every change must be validated before considering it complete.

At minimum:

### Static validation
- Run `bash -n` on all Bash scripts.
- Use ShellCheck where available.
- Verify executable permissions.
- Validate configuration file syntax where possible.
- Check URLs and download paths.
- Verify that all referenced files exist.

### Installation validation
- Test on a clean minimal Kali VM.
- Verify that the installer runs without interaction.
- Verify critical and non-critical failure handling.
- Run the installer a second time and confirm idempotency.
- Verify that configuration backups work.

### Desktop validation
- Verify LightDM autologin.
- Verify XFCE+i3 session startup.
- Verify that only i3 manages windows.
- Verify that the XFCE panel remains functional.
- Verify that XFCE shortcuts no longer conflict.
- Test important i3 shortcuts.
- Verify keyboard layout, terminal, Rofi and Picom.

### Dashboard validation
- Open the dashboard locally in Firefox.
- Disable network connectivity and verify that it still renders correctly.
- Check that local assets load.
- Verify that navigation and links work.

Do not claim successful testing unless it was actually performed.

If a test requires a graphical VM and is unavailable, clearly document it as not tested.

## 14. Implementation Priorities

Work in this order:

1. Audit the existing repository and identify current problems.
2. Fix critical installation and error-handling issues.
3. Implement idempotent installation logic.
4. Organize the installer into simple modules.
5. Preserve and validate existing tools and personal configurations.
6. Implement XFCE+i3 integration and shortcut cleanup.
7. Implement the Firefox dashboard.
8. Add a separate update command.
9. Update the README with installation and usage instructions.
10. Validate the complete setup on a clean Kali minimal VM.

Do not rewrite everything before understanding the existing implementation.

## 15. Definition of Done

The project is complete when:

- A clean minimal Kali VM can be configured automatically.
- The installer requires no interactive input.
- Existing personal tools and configurations are preserved.
- Explicitly excluded applications are not installed.
- Installation is idempotent.
- Critical failures stop execution.
- Non-critical failures are reported without unnecessarily stopping execution.
- XFCE+i3 works as intended.
- LightDM autologin works as intended.
- Firefox opens the local offline dashboard.
- Updates can be performed separately.
- Scripts pass static validation.
- README instructions match the actual implementation.

## 16. Agent Operating Instructions

Work autonomously.

Do not ask the user questions about decisions already defined in this document or information already available in the repository.

When a technical decision is necessary:
1. Inspect the current implementation.
2. Research the most appropriate supported solution.
3. Prefer simple and reliable approaches.
4. Implement the solution.
5. Test it.
6. Document any remaining limitations.

Do not stop after producing a plan. Implement the changes.

Do not make unrelated changes, publish commits, push to GitHub, or require GitHub authentication.

The priority is a reliable, reproducible Kali penetration-testing VM setup — not architectural perfection.
