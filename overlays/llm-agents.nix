# Use the packages as built by the flake, so that they match its binary cache.
{ llm-agents }:

final: _prev: {
  inherit (llm-agents.packages.${final.stdenv.hostPlatform.system})
    antigravity-cli
    claude-code
    codex
    ;
}
