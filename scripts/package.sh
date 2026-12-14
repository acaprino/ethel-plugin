#!/usr/bin/env bash
# Packs the skill for the chat apps into dist/: ethel-skill.zip (Claude "Upload skill", ChatGPT Skills) and
# ethel-plugin.zip (Claude "Upload plugin": the skill alone, since the chat apps take the server as a connector).
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
rm -rf dist && mkdir dist
out="$PWD/dist"

cp -r plugins/ethel/skills/ethel "$work/ethel"
(cd "$work" && zip -qr "$out/ethel-skill.zip" ethel)

mkdir -p "$work/plugin/.claude-plugin" "$work/plugin/skills"
cp -r plugins/ethel/skills/ethel "$work/plugin/skills/ethel"
cat > "$work/plugin/.claude-plugin/plugin.json" <<'JSON'
{
  "name": "ethel",
  "description": "Read and change your Ethel tasks from Claude: a skill for the tools of your Ethel server's MCP endpoint, which you add as a custom connector",
  "author": { "name": "acaprino" },
  "repository": "https://github.com/acaprino/ethel-plugin"
}
JSON
(cd "$work/plugin" && zip -qr "$out/ethel-plugin.zip" .claude-plugin skills)

# Self-check: each archive holds exactly what its uploader expects.
unzip -l "$out/ethel-skill.zip" | grep -q ' ethel/SKILL.md$'
unzip -l "$out/ethel-plugin.zip" | grep -q ' .claude-plugin/plugin.json$'
unzip -l "$out/ethel-plugin.zip" | grep -q ' skills/ethel/SKILL.md$'
echo "dist/ethel-skill.zip dist/ethel-plugin.zip"
