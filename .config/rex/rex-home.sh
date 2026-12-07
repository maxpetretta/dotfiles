#!/bin/sh
# Create the "home" Rex session at login, replacing tmux-home.sh.
# com.max.rex-home runs this once Rex (a login item) has started its server.
# Rex restores sessions after a reboot but not the commands they ran, so a
# restored "home" comes back without Claude remote control and is replaced.
# Bootstrap installs Rex.app; older installs are Rex Beta.app.
REX="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
[ -x "$REX" ] || REX="/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"

# Claude remote control runs in this loop, so it restarts when it exits
LOOP='while true; do "$HOME/.local/bin/claude" remote-control --name "$(hostname -s)"; sleep 15; done'

# Wait up to 2 minutes for the app's server; never start a second one
tries=0
until "$REX" --autostart=false ls >/dev/null 2>&1; do
  tries=$((tries + 1))
  if [ "$tries" -ge 60 ]; then
    echo "rex-home: Rex server not reachable, giving up" >&2
    exit 1
  fi
  sleep 2
done

if pgrep -f 'while true; do .*claude.* remote-control --name' >/dev/null; then
  echo "rex-home: remote control loop already running"
  exit 0
fi

if "$REX" --autostart=false ls | awk 'NR > 1 { print $1 }' | grep -qx home; then
  echo "rex-home: replacing home session restored without remote control"
  "$REX" --autostart=false kill home || exit 1
fi

# Claude remote control runs in the first tab
"$REX" --autostart=false new home -c "$HOME/dev" --window claude-rc --shell=none -- \
  /bin/sh -c "$LOOP" ||
  exit 1
# The fish shell follows in the second tab and is active
"$REX" --autostart=false window new -s home -c "$HOME" shell
