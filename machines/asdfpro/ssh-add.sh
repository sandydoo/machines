# Load keychain SSH keys into the macOS ssh-agent at GUI login, and
# publish a stable ~/.ssh/agent.sock symlink to it.
#
# The Listeners socket exists before com.openssh.ssh-agent has started,
# so a [ -S ] check passes while ssh-add still gets "Connection refused"
# and the one-shot job exits 1. Wait until the agent actually answers:
# ssh-add -l exits 2 when it cannot connect, 0/1 when reachable
# (with/without identities).

# Use Apple's ssh-add by absolute path: --apple-load-keychain and
# --apple-use-keychain exist only in Apple's fork, not in upstream
# OpenSSH (e.g. nixpkgs openssh, if it ever shadows PATH again).
ssh_add=/usr/bin/ssh-add

if [ -z "${SSH_AUTH_SOCK:-}" ]; then
  echo "ssh-add: SSH_AUTH_SOCK is not set" >&2
  exit 1
fi

attempts=0
ready=0
while [ $attempts -lt 30 ]; do
  rc=0
  "$ssh_add" -l >/dev/null 2>&1 || rc=$?
  if [ "$rc" -ne 2 ]; then
    ready=1
    break
  fi
  attempts=$((attempts + 1))
  /bin/sleep 2
done
if [ "$ready" -ne 1 ]; then
  echo "ssh-add: agent at $SSH_AUTH_SOCK did not become reachable" >&2
  exit 1
fi

/bin/mkdir -p "$HOME/.ssh"
/bin/ln -sfn "$SSH_AUTH_SOCK" "$HOME/.ssh/agent.sock"

# Retry briefly: securityd/keychain may still be settling at login.
attempts=0
while [ $attempts -lt 10 ]; do
  if "$ssh_add" --apple-load-keychain --apple-use-keychain; then
    exit 0
  fi
  attempts=$((attempts + 1))
  /bin/sleep 2
done
echo "ssh-add: failed to load keychain keys" >&2
exit 1
