# Security Policy

## Supported Versions

Only the latest commit on `main` receives security updates. There are no
maintained release branches.

## Reporting a Vulnerability

**Do not open a public issue for a security vulnerability.**

Send details to the repository maintainer through GitHub's private vulnerability
reporting:

1. Go to <https://github.com/vuhuudo/virtual-paradise/security/advisories/new>
2. Describe the issue, the affected component, and reproduction steps
3. Expect an acknowledgement within 7 days

If private reporting is unavailable, contact the maintainer directly via the
email listed on their GitHub profile.

## Scope

Security concerns in this repository include:

- **Installer/uninstaller**: shell scripts that run with optional `sudo`
  privileges — command injection, path traversal, privilege escalation. With
  sudo they install packages and write only `/etc/shells`, the login shell,
  fan-control udev rules and Omarchy's own splash/login commands, and remove
  the 2.x bar copy in `/usr/share/omarchy/shell/plugins/<user>.island-bar/`
- **shell.json edits**: the layout rules and the 2.x cleanup rewrite
  `~/.config/omarchy/shell.json` — writes outside it, or a file left unreadable
- **Systemd units**: user and system services — sandboxing, file permissions
- **Credentials**: any hardcoded secrets, tokens or passwords in the codebase

Out of scope:

- Vulnerabilities in Omarchy, Hyprland, Quickshell or Arch Linux (report
  those upstream)
- Issues that require the user to disable security features (e.g., running the
  installer as root without `SUDO_USER`)

## Response Timeline

| Step | Target |
| :--- | :--- |
| Acknowledgement | 7 days |
| Initial assessment | 14 days |
| Fix or mitigation | 30 days |
| Public disclosure | After fix is released |
