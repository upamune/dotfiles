"""生成された起動ファイルを一時 HOME でテストする。"""

import os
import pty
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

AGENT = """
[[ $EDITOR == false && $GIT_EDITOR == false && $GIT_SEQUENCE_EDITOR == false ]] &&
[[ $PAGER == cat && $GIT_PAGER == cat && $GH_PAGER == cat ]] &&
[[ $GIT_TERMINAL_PROMPT == 0 && $GH_PROMPT_DISABLED == 1 ]] &&
(( ! $+aliases[gs] && ! $+aliases[local_only] && ! $+functions[gr] )) &&
(( ! $+functions[compdef] && ! $+functions[mise] )) &&
[[ -z ${HISTFILE-} ]]
"""
HUMAN = """
[[ -x $EDITOR && $EDITOR == */bin/nvim && -x $PAGER ]] &&
(( $+aliases[gs] && $+aliases[local_only] && $+functions[gr] )) &&
(( $+functions[compdef] && $+functions[mise] )) &&
[[ $(bindkey '^G') == *select-ghq-repository ]]
"""
COMMON = """
for cmd in cd rm cp mv ls cat; do
  (( ! $+aliases[$cmd] && ! $+functions[$cmd] )) || exit 10
done
for cmd in rg fd jq yq git gh mise; do
  (( $+commands[$cmd] )) || exit 11
done
"""


def check(home, flags, expected, *, tty=False, marker=None):
    print(f"zsh {flags} tty={tty} marker={marker}", flush=True)
    bin_dir = generation / "home-path/bin"
    command = [str(bin_dir / "zsh"), "-d", flags, COMMON + expected]
    env = {
        "HOME": str(home),
        "PATH": f"{bin_dir}:{os.environ['PATH']}",
        "TERM": "xterm-256color",
        # ホストの /etc/zshenv と実際のホームを指す session-vars.sh を読み込まない。
        "__HM_SESS_VARS_SOURCED": "1",
        "__ETC_ZSHENV_SOURCED": "1",
    }
    if marker:
        env[marker] = "1"

    master, slave = pty.openpty() if tty else (None, subprocess.DEVNULL)
    try:
        result = subprocess.run(
            command,
            env=env,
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


generation = Path(sys.argv[1]).resolve()
files = generation / "home-files"
with TemporaryDirectory() as tmp:
    home = Path(tmp)
    for name in [".zshenv", ".zprofile", ".zshrc"]:
        (home / name).symlink_to(files / name)
    (home / ".config/zsh").mkdir(parents=True)
    (home / ".config/zsh/local.zsh").write_text("alias local_only=true\n")
    for name in ["mise", "git", "atuin"]:
        (home / ".config" / name).symlink_to(files / ".config" / name)

    check(home, "-c", AGENT)
    check(home, "-lc", AGENT)
    check(home, "-ic", AGENT)
    check(home, "-c", AGENT, tty=True)
    check(home, "-lic", HUMAN, tty=True)
    for marker in (
        "AI_AGENT", "CI", "CLAUDECODE", "CURSOR_AGENT", "GEMINI_CLI",
        "CODEX_CI", "CODEX_SANDBOX", "CODEX_THREAD_ID",
    ):
        check(home, "-lic", AGENT, tty=True, marker=marker)
