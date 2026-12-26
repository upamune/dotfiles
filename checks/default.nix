{
  pkgs,
  generation,
  src,
}:
{
  shell = pkgs.runCommand "check-zsh" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python ${./shell.py} ${generation}
    touch "$out"
  '';

  lint =
    pkgs.runCommand "check-source"
      {
        nativeBuildInputs = with pkgs; [
          actionlint
          deadnix
          nixfmt
          shellcheck
          statix
        ];
      }
      ''
        cd ${src}
        find . -name '*.nix' -exec nixfmt --check {} +
        deadnix --fail .
        statix check .
        shellcheck .githooks/pre-commit
        actionlint .github/workflows/*.yml
        touch "$out"
      '';
}
