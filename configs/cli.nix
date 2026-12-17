{
  inputs,
  pkgs,
  ...
}: {
  environment.systemPackages =
  (with pkgs; [
  ])
  ++
  (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    antigravity-cli
    claude-code
    codex
    herdr-app
    hermes-agent
    omp
    opencode2
  ]);
}
