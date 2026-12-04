#!/usr/bin/env bash
set -euo pipefail

# GitHub tag globs do not validate a complete version or the workspace package name.
number='(0|[1-9][0-9]*)'
identifier='[0-9A-Za-z-]+'
prerelease="($number|[0-9]*[A-Za-z-][0-9A-Za-z-]*)"
version_pattern="${number}[.]${number}[.]${number}(-$prerelease([.]$prerelease)*)?([+]$identifier([.]$identifier)*)?"
if [[ ! $GITHUB_REF_NAME =~ ^(([a-z][a-z0-9_]*)-)?v($version_pattern)$ ]]; then
  echo "Expected a version tag or a package version tag." >&2
  exit 1
fi
package_name=${BASH_REMATCH[2]}
tag_version=${BASH_REMATCH[3]}
if [[ -n $package_name ]]; then
  ruby -ryaml -e '
    manifest, name, version = ARGV
    package = YAML.safe_load(File.read(manifest))
    abort "Tag does not match the package name and version." unless
      package["name"] == name && package["version"] == version
  ' "packages/$package_name/pubspec.yaml" "$package_name" "$tag_version"
fi

: "${PUB_CREDENTIALS:?PUB_CREDENTIALS_JSON is required}"
umask 077
XDG_CONFIG_HOME="$(mktemp -d "$RUNNER_TEMP/pub-config.XXXXXXXX")"
export XDG_CONFIG_HOME
trap 'rm -rf -- "$XDG_CONFIG_HOME"' EXIT
mkdir "$XDG_CONFIG_HOME/dart"
if ! printf '%s' "$PUB_CREDENTIALS" | jq -e 'type == "object" and (.accessToken | type == "string" and length > 0)' >/dev/null 2>&1; then
  echo "PUB_CREDENTIALS_JSON must contain valid pub credentials." >&2
  exit 1
fi
printf '%s' "$PUB_CREDENTIALS" > "$XDG_CONFIG_HOME/dart/pub-credentials.json"
unset PUB_CREDENTIALS

dart run melos publish --sdk-path "$FLUTTER_ROOT" --no-dry-run --yes --no-git-tag-version
