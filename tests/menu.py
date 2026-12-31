"""Drive the real installer in a pseudo-terminal with an empty home."""
import fcntl
import os
from pathlib import Path
import pty
import select
import struct
import subprocess
import tempfile
import termios

INSTALL = Path(__file__).resolve().parents[1] / "install"


def menu(keys, *args, size=(24, 80), answers=b""):
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", *size, 0, 0))
    original = termios.tcgetattr(slave)

    def until(marker):
        data = b""
        while marker not in data:
            assert select.select([master], [], [], 5)[0], data
            data += os.read(master, 4096)
        return data

    proc = subprocess.Popen([INSTALL, *args], stdin=slave, stderr=slave, stdout=subprocess.PIPE)
    try:
        first = until(b"q/Esc Cancel")
        assert b"5 of 11 selected" in first
        os.write(master, keys)
        screens = until(b"\x1b[?1049l")
        assert b"\x1b[?25h" in screens
        if answers:
            os.write(master, answers)
        output, _ = proc.communicate(timeout=5)
        assert proc.returncode == 0 and termios.tcgetattr(slave) == original
        return output
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait()
        os.close(master)
        os.close(slave)


with tempfile.TemporaryDirectory() as home:
    os.environ.update(HOME=home, XDG_CONFIG_HOME=home + "/.config", GIT_CONFIG_NOSYSTEM="1")
    default = subprocess.check_output([INSTALL, "--list", "git", "vim", "tmux", "bin", "shell"])
    assert menu(b"\r", "-i", "--list-paths") == default
    assert menu(b"ad\r", "--menu", "--list") == default
    assert menu(b"a\r", "-i", "--list") == subprocess.check_output([INSTALL, "--list"])
    plan = subprocess.check_output([INSTALL, "--dry-run", "git", "bin", "shell"])
    assert menu(b"\x1b[B j \r", "-i", "--dry-run") == plan
    tmux = subprocess.check_output([INSTALL, "--list", "tmux-bin"])
    assert menu(b"aa\x1b[A \r", "-i", "--list", size=(12, 40)) == tmux
    for cancel in (b"q", b"\x1b", b"aa\r"):
        assert menu(cancel, "-i", "--no-plugins") == b""
    assert not list(Path(home).iterdir())
    menu(b"aajk \r", "--menu", "--no-plugins", answers=b"Test User\ntest@example.org\n\n")
    assert subprocess.check_output([INSTALL, "git", "--check"]).endswith(b"All checks passed.\n")
    assert subprocess.check_output(["git", "config", "--file", home + "/.gitconfig-local",
                                    "user.email"]).strip() == b"test@example.org"
    assert not (Path(home) / ".vimrc").is_symlink()
    print("Interactive module selection and terminal restoration passed.")
