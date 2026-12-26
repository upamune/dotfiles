{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    defaultKeymap = "emacs";
    enableCompletion = true;
    completionInit = "autoload -Uz compinit && compinit -i";
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      path = "$HOME/.local/state/zsh/history";
      size = 50000;
      save = 50000;
      share = true;
      ignoreAllDups = true;
      ignoreSpace = true;
    };
    setOptions = [
      "AUTO_CD"
      "INTERACTIVE_COMMENTS"
      "NO_BEEP"
      "HIST_REDUCE_BLANKS"
    ];

    # 非対話シェルやエージェントはエディタ・ページャ・入力待ちを避ける。
    envExtra = lib.mkAfter ''
      typeset -U path
      # nix develop や mise exec が先頭に置いた PATH は保持する。
      if (( ! $path[(Ie)${config.home.profileDirectory}/bin] )); then
        path=("${config.home.profileDirectory}/bin" $path)
      fi
      if [[ -o interactive && -t 0 && -t 1 &&
            -z ''${AI_AGENT-}''${CI-}''${CLAUDECODE-}''${CURSOR_AGENT-}''${GEMINI_CLI-} &&
            -z ''${CODEX_CI-}''${CODEX_SANDBOX-}''${CODEX_THREAD_ID-} ]]; then
        typeset -g _dotfiles_human=1
        export EDITOR=${lib.getExe pkgs.neovim} VISUAL=${lib.getExe pkgs.neovim}
        export PAGER=${lib.getExe pkgs.less}
      else
        typeset -g _dotfiles_human=0
        NOSYSZSHRC=1
        export EDITOR=false VISUAL=false GIT_EDITOR=false GIT_SEQUENCE_EDITOR=false
        export PAGER=cat GIT_PAGER=cat MANPAGER=cat GH_PAGER=cat
        export GIT_TERMINAL_PROMPT=0 GH_PROMPT_DISABLED=1
      fi
    '';

    initContent = lib.mkMerge [
      # Home Manager が追加する全プラグインと補完より先に判定する。
      (lib.mkOrder 1 "[[ \${_dotfiles_human-} == 1 ]] || return 0")
      ''
        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
        WORDCHARS=""
      ''
      (lib.mkOrder 2000 ''
        if [[ -r "$HOME/.config/zsh/local.zsh" ]]; then
          source "$HOME/.config/zsh/local.zsh"
        fi
      '')
    ];
  };
}
