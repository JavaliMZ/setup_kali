#!/bin/bash

# Optional tool packages. The selection file contains tool names, one per line.
# Lines beginning with # and section headers such as [web] are ignored.

optional_tool_is_selected() {
  local wanted="$1"
  local file="$2"
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" || "$line" == \#* || "$line" == \[* ]] && continue
    [[ "$line" == "$wanted" ]] && return 0
  done < "$file"
  return 1
}

install_optional_tools() {
  local file="$1"
  local apt_tools=()
  local go_tools=()
  local pipx_tools=()

  optional_tool_is_selected subfinder "$file" && go_tools+=("github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest")
  optional_tool_is_selected httpx "$file" && go_tools+=("github.com/projectdiscovery/httpx/cmd/httpx@latest")
  optional_tool_is_selected katana "$file" && go_tools+=("github.com/projectdiscovery/katana/cmd/katana@latest")
  optional_tool_is_selected ffuf "$file" && apt_tools+=("ffuf")
  optional_tool_is_selected dirsearch "$file" && pipx_tools+=("git+https://github.com/maurosoria/dirsearch.git")
  optional_tool_is_selected nuclei "$file" && go_tools+=("github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest")
  optional_tool_is_selected sqlmap "$file" && apt_tools+=("sqlmap")
  optional_tool_is_selected git-dumper "$file" && pipx_tools+=("git+https://github.com/arthaud/git-dumper.git")
  optional_tool_is_selected sourcemapper "$file" && pipx_tools+=("git+https://github.com/denandz/sourcemapper.git")
  optional_tool_is_selected jsluice "$file" && go_tools+=("github.com/BishopFox/jsluice/cmd/jsluice@latest")
  optional_tool_is_selected recollapse "$file" && pipx_tools+=("git+https://github.com/0xacb/recollapse.git")
  optional_tool_is_selected interactsh "$file" && go_tools+=("github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest")

  optional_tool_is_selected impacket "$file" && pipx_tools+=("git+https://github.com/fortra/impacket.git")
  optional_tool_is_selected netexec "$file" && apt_tools+=("netexec")
  optional_tool_is_selected bloodhound "$file" && apt_tools+=("bloodhound")
  optional_tool_is_selected evil-winrm "$file" && apt_tools+=("evil-winrm")
  optional_tool_is_selected certipy "$file" && pipx_tools+=("git+https://github.com/ly4k/Certipy.git")
  optional_tool_is_selected responder "$file" && apt_tools+=("responder")
  optional_tool_is_selected adidnsdump "$file" && pipx_tools+=("git+https://github.com/dirkjanm/adidnsdump.git")
  optional_tool_is_selected coercer "$file" && pipx_tools+=("git+https://github.com/p0dalirius/Coercer.git")
  optional_tool_is_selected krbrelayx "$file" && pipx_tools+=("git+https://github.com/dirkjanm/krbrelayx.git")
  optional_tool_is_selected manspider "$file" && pipx_tools+=("git+https://github.com/blacklanternsecurity/MANSPIDER.git")
  optional_tool_is_selected sccmhunter "$file" && pipx_tools+=("git+https://github.com/garrettfoster13/sccmhunter.git")

  optional_tool_is_selected amass "$file" && apt_tools+=("amass")
  optional_tool_is_selected dnsrecon "$file" && apt_tools+=("dnsrecon")
  optional_tool_is_selected theharvester "$file" && apt_tools+=("theharvester")
  optional_tool_is_selected sherlock "$file" && pipx_tools+=("sherlock-project")
  optional_tool_is_selected maigret "$file" && pipx_tools+=("maigret")
  optional_tool_is_selected spiderfoot "$file" && apt_tools+=("spiderfoot")

  optional_tool_is_selected aircrack-ng "$file" && apt_tools+=("aircrack-ng")
  optional_tool_is_selected wifite "$file" && apt_tools+=("wifite")
  optional_tool_is_selected reaver "$file" && apt_tools+=("reaver")
  optional_tool_is_selected hcxdumptool "$file" && apt_tools+=("hcxdumptool")
  optional_tool_is_selected hcxtools "$file" && apt_tools+=("hcxtools")
  optional_tool_is_selected bettercap "$file" && apt_tools+=("bettercap")

  if ((${#apt_tools[@]})); then
    if sudo -E apt-get install -y "${apt_tools[@]}"; then
      success "optional-apt-tools"
    else
      fail "optional-apt-tools"
      NONCRITICAL_FAILED=1
    fi
  fi

  if command -v go >/dev/null 2>&1; then
    for module in "${go_tools[@]}"; do
      local name="${module%%/*}"
      name="${module##*/}"
      name="${name%%@*}"
      if go install -v "$module"; then
        success "go:$name"
      else
        fail "go:$name"
        NONCRITICAL_FAILED=1
      fi
    done
  fi

  if command -v pipx >/dev/null 2>&1; then
    pipx ensurepath >/dev/null 2>&1 || true
    for package in "${pipx_tools[@]}"; do
      local name="$package"
      name="${name##*/}"
      name="${name%.git}"
      if pipx list --short 2>/dev/null | grep -Fqx "$name" || pipx install "$package"; then
        success "pipx:$name"
      else
        fail "pipx:$name"
        NONCRITICAL_FAILED=1
      fi
    done
  fi
}
