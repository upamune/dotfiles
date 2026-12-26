"""生成された起動ファイルを一時 HOME でテストする。"""

import os
import pty
import subprocess
import sys
from pathlib import Path

generation = Path(sys.argv[1])
home = Path.cwd() / "home"
home.mkdir()
for name in [".zshenv", ".zprofile", ".zshrc"]:
    (home / name).symlink_to(generation / "home-files" / name)
(home / ".config/zsh").mkdir(parents=True)
(home / ".config/zsh/local.zsh").write_text("alias local_only=true\n")
for name in ["mise", "git", "atuin"]:
    (home / ".config" / name).symlink_to(generation / "home-files/.config" / name)

bin_dir = generation / "home-path/bin"
env = {
    "HOME": str(home),
    "PATH": f"{bin_dir}:{os.environ['PATH']}",
    "TERM": "xterm-256color",
    # 実際のホームを参照する session-vars.sh とホストの /etc/zshenv を隔離する。
    "__HM_SESS_VARS_SOURCED": "1",
    "__ETC_ZSHENV_SOURCED": "1",
}

agent = """
[[ $EDITOR == false && $GIT_EDITOR == false && $GIT_SEQUENCE_EDITOR == false ]] &&
[[ $PAGER == cat && $GIT_PAGER == cat && $GH_PAGER == cat ]] &&
[[ $GIT_TERMINAL_PROMPT == 0 && $GH_PROMPT_DISABLED == 1 ]] &&
(( ! $+aliases[gs] && ! $+aliases[local_only] && ! $+functions[gr] )) &&
(( ! $+functions[compdef] && ! $+functions[mise] )) &&
[[ -z ${HISTFILE-} ]]
"""
human = """
[[ -x $EDITOR && $EDITOR == */bin/nvim && -x $PAGER ]] &&
(( $+aliases[gs] && $+aliases[local_only] && $+functions[gr] )) &&
(( $+functions[compdef] && $+functions[mise] )) &&
[[ $(bindkey '^G') == *select-ghq-repository ]]
"""
common = """
for cmd in cd rm cp mv ls cat; do
  (( ! $+aliases[$cmd] && ! $+functions[$cmd] )) || exit 10
done
for cmd in rg fd jq yq git gh mise; do
  (( $+commands[$cmd] )) || exit 11
done
"""


def check(flags, *, tty=False, marker=None):
    print(f"zsh {flags} tty={tty} marker={marker}", flush=True)
    mode = human if tty and "i" in flags and not marker else agent
    command = [str(bin_dir / "zsh"), "-d", flags, common + mode]
    master, slave = pty.openpty() if tty else (None, subprocess.DEVNULL)
    try:
        result = subprocess.run(
            command,
            env=env | ({marker: "1"} if marker else {}),
            cwd=home,
            stdin=slave,
            stdout=slave if tty else subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=15,
            text=True,
        )
        if result.returncode or result.stderr or result.stdout:
            raise SystemExit(f"exit={result.returncode} {result.stdout or ''}{result.stderr}")
    finally:
        if tty:
            os.close(master)
            os.close(slave)


check("-c")
check("-lc")
check("-ic")
check("-c", tty=True)
for marker in ["CODEX_THREAD_ID", "CLAUDECODE", "AI_AGENT", "CI", None]:
    check("-lic", tty=True, marker=marker)
