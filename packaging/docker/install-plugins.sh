#!/bin/bash
set -e

mkdir -p "${GF_PATHS_PLUGINS:?}"

# On startup Grafana migrates GF_INSTALL_PLUGINS to preinstall_sync unless the CLI is forced.
if [[ ${1:-} == --startup && ${GF_INSTALL_PLUGINS_FORCE:-} != true ]]; then
  unset GF_INSTALL_PLUGINS
fi
if [[ -n ${GF_INSTALL_PLUGINS:-} ]]; then
  echo "GF_INSTALL_PLUGINS is deprecated. Use GF_PLUGINS_PREINSTALL or GF_PLUGINS_PREINSTALL_SYNC instead." >&2
  IFS=, read -ra plugins <<< "$GF_INSTALL_PLUGINS"
  for plugin in "${plugins[@]}"; do
    options=(--pluginsDir "$GF_PATHS_PLUGINS")
    if [[ $plugin == *';'* ]]; then
      options=(--pluginUrl "${plugin%%;*}" "${options[@]}")
      args=("${plugin#*;}")
    else
      # The marketplace syntax is an ID optionally followed by a space and a version.
      read -ra args <<< "$plugin"
    fi
    # Offline edge installations still need to start with their installed plugins.
    if ! grafana cli "${options[@]}" plugins install "${args[@]}" && [[ ${1:-} != --startup ]]; then
      exit 1
    fi
  done
fi

if [[ -z ${NORTECH_GITHUB_TOKEN:-} && -r /run/secrets/NORTECH_GITHUB_TOKEN ]]; then
  NORTECH_GITHUB_TOKEN=$(< /run/secrets/NORTECH_GITHUB_TOKEN)
fi
if [[ -z ${NORTECH_PLUGINS:-} || -z ${NORTECH_GITHUB_TOKEN:-} ]]; then
  exit 0
fi

staging=$(mktemp -d "$GF_PATHS_PLUGINS/.nortech-XXXXXX")
trap 'rm -rf -- "$staging"' EXIT
IFS=, read -ra plugins <<< "$NORTECH_PLUGINS"
for plugin in "${plugins[@]}"; do
  if [[ ! $plugin =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ ]]; then
    echo "Invalid plugin ID: $plugin" >&2
    exit 1
  fi
  echo "Downloading $plugin from GitHub"
  repo="https://api.github.com/repos/Nortech-ai/$plugin"
  auth="Authorization: Bearer $NORTECH_GITHUB_TOKEN"
  # The repository may have been renamed. Its release response has canonical asset URLs.
  release=$(curl -fsSL -H "$auth" "$repo/releases/latest")
  asset=$(jq -er '[.assets[] | select(.name | endswith(".zip"))][0].url' <<< "$release")
  curl -fsSL -H "$auth" -H "Accept: application/octet-stream" "$asset" -o "$staging/plugin.zip"

  # Extract first so a failed download or corrupt archive leaves the installed plugin intact.
  unzip -qo "$staging/plugin.zip" "$plugin/*" -d "$staging"
  if ! jq -e --arg plugin "$plugin" '.id == $plugin' "$staging/$plugin/plugin.json" >/dev/null; then
    echo "Release manifest does not match the requested plugin $plugin." >&2
    exit 1
  fi
  rm -rf -- "$GF_PATHS_PLUGINS/$plugin"
  mv -- "$staging/$plugin" "$GF_PATHS_PLUGINS/"
done
