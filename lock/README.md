# ThinkPad Lock · optional visual patch

For Omarchy **4.6.1** only. The patch changes LockView.qml. This repository does not ship Omarchy's authentication service. The clone command copies and activates your installed service, which then becomes a local copy. It will need review and replacement after upstream changes.

Install the main menu first. Review [the patch](view.patch) and [the visual overlay](ThinkFace.qml). Run from the repository root in an unlocked session. Skip these steps if you already use a lock clone or need a different version.

```bash
(
  set -eu
  target="$HOME/.config/omarchy/plugins/$USER.lock"
  test ! -e "$target"
  patch --dry-run --fuzz=0 -p0 -d /usr/share/omarchy/shell/plugins/lock < lock/view.patch
  omarchy plugin clone omarchy.lock
  cp lock/KeyboardLayoutModel.js lock/ThinkFace.qml "$target/"
  patch --fuzz=0 -p0 -d "$target" < lock/view.patch
  ~/.local/bin/thinkpad-lock-style auto
  omarchy restart shell
)
```

After the shell restarts, check `omarchy-shell lock status` and run `~/.local/bin/thinkpad-lock-style preview`. Confirm that the password field appears and the password service is available. The preview is visual only. Keep the original service if you cannot verify the result.

To restore the stock service while unlocked:

```bash
~/.local/bin/thinkpad-lock-style minimal
omarchy plugin disable "$USER.lock"
omarchy restart shell
```

The disabled clone remains in your plugins directory. Verify that the stock lock is enabled before removing or replacing that directory.
