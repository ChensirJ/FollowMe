#!/bin/zsh
set -eu
cd "${0:A:h}"
[[ "$(node -v)" == v22.23.5 && "$(node -p process.arch)" == arm64 ]] || { echo 'Use Node.js 22.23.5 arm64'; exit 1; }
nodebin=$(node -p process.execPath)
license="${nodebin:h:h}/LICENSE"
[[ -f "$license" ]] || { echo 'Use the official Node distribution with LICENSE'; exit 1; }
npm ci --prefix MCP --ignore-scripts --no-fund --no-audit
mkdir -p Runtime
cp "$nodebin" Runtime/node
cp "$license" Runtime/Node-LICENSE
ditto MCP/node_modules/chrome-devtools-mcp Runtime/server
