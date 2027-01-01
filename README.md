# setup_kali

Automates a Kali Linux XFCE+i3 penetration-testing workstation in a virtual machine.

## Installation

Clone or download this repository, review `tools.conf`, comment out optional tools that you do not want, and run:

```bash
sudo apt install -y git
git clone https://github.com/JavaliMZ/setup_kali.git
cd setup_kali
bash setup.sh
```

The installer verifies that it is running on Kali Linux inside a VM. It uses no interactive menus and can be repeated safely.

## Tool selection

Optional tools are declared in [`tools.conf`](tools.conf). Sections cover Web, Active Directory, OSINT and Wi-Fi:

```text
[web]
subfinder
# httpx
```

To keep a tool, leave its line enabled. To skip a tool, add `#` at the beginning of its line. An alternative selection file can be used with:

```bash
bash setup.sh --tools-file /path/to/tools.conf
```

The original selection is saved at `~/.config/setup_kali/tools.conf`.

## Updates

```bash
bash update.sh
```

This updates APT packages, Go tools, pipx applications and Nuclei templates independently of the initial setup.
