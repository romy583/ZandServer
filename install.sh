#!/bin/sh
# zandserver for a-Shell or a-Shell mini (App Store). Paste into either and press Return:
#   curl -fsSL https://raw.githubusercontent.com/romy583/Zand_Server/main/ashell/install.sh | sh
# It installs zandserver and opens it. BRANCH below is where it downloads from.
#
# Puts zandserver (ashell/bin/ZandServer2.zip, checked against SHA256 below) in
# Documents/.zandserver/app and the zandserver command in Documents/bin, where
# a-Shell looks for commands. Run it again to update; `zandserver update` does
# the same from zandserver.
#
# a-Shell's sh without -c is dash, so a piped script runs as it is. No exit
# (it could close a-Shell's window), no cd (the terminal would stay where it
# went), no python3 -c (a-Shell joins and splits a command's arguments
# again). zandserver is started on the last line, once dash has read the whole
# script: its input is this pipe's end then (or the terminal), and it needs
# none (its page does everything). Where raw.githubusercontent.com is blocked,
# the same file comes from jsDelivr; every copy is checked against SHA256 by
# the Python below, before anything in it runs. ZAND_NO_START=1 installs
# without starting it.
#
# a-Shell and a-Shell mini name themselves in TERM_PROGRAM. Pasted anywhere
# else (Open Minis, a computer), the line installs nothing and says where
# zandserver runs.
SHA256=ba7f37d7d8337018188117cc6b2c8aca893c2a5d189905f575da383ed709a2dd
VERSION=2.0.0
BRANCH=main
USER_NAME=romy583
REPO_NAME=Zand_Server
FILE=ashell/bin/ZandServer2.zip
BASES="${ZAND_BASE:-https://raw.githubusercontent.com/$USER_NAME/$REPO_NAME/$BRANCH https://cdn.jsdelivr.net/gh/$USER_NAME/$REPO_NAME@$BRANCH https://fastly.jsdelivr.net/gh/$USER_NAME/$REPO_NAME@$BRANCH https://gcore.jsdelivr.net/gh/$USER_NAME/$REPO_NAME@$BRANCH}"

DOCS="$HOME/Documents"
WORK="$DOCS/.zandserver/install"
APP_DIR="$DOCS/.zandserver/app"
BIN_FILE="$DOCS/bin/zandserver"
ok=1
installed=0
if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "zandserver runs in a-Shell or a-Shell mini, free on the"
  echo "App Store. Open one of them and paste this line there:"
  echo "  curl -fsSL https://raw.githubusercontent.com/$USER_NAME/$REPO_NAME/main/ashell/install.sh | sh"
  ok=0
fi
if [ "$ok" = 1 ]; then
  rm -rf "$WORK"
  if ! mkdir -p "$WORK" "$APP_DIR" "$DOCS/bin" 2>/dev/null; then
    echo "zandserver can't write in $DOCS."
    ok=0
  fi
fi
if [ "$ok" = 1 ]; then
  printf '%s\n' \
    'import hashlib' \
    'import os' \
    'import shutil' \
    'import sys' \
    'import zipfile' \
    '' \
    'path, want, done, base, app_dir, bin_file, ver = sys.argv[1:8]' \
    'host = base.split("://")[-1].split("/")[0]' \
    'try:' \
    '    with open(path, "rb") as f:' \
    '        data = f.read()' \
    'except OSError:' \
    '    data = b""' \
    'if not data:' \
    '    print("No answer from %s; trying the next." % host)' \
    'elif hashlib.sha256(data).hexdigest() != want:' \
    '    print("The copy from %s is not the build this install line carries." % host)' \
    'else:' \
    '    for name in [m for m in sys.modules if m == "zandserver" or m.startswith("zandserver.")]:' \
    '        del sys.modules[name]' \
    '    shutil.rmtree(app_dir, ignore_errors=True)' \
    '    os.makedirs(app_dir, exist_ok=True)' \
    '    with zipfile.ZipFile(path, "r") as zf:' \
    '        zf.extractall(app_dir)' \
    '    shutil.copy2(path, os.path.join(app_dir, "ZandServer2.zip"))' \
    '    runner = ("#!/bin/sh\n"' \
    '              "PYTHONPATH=%r exec python3 -m zandserver \"$@\"\n" % app_dir)' \
    '    with open(bin_file, "w") as bf:' \
    '        bf.write(runner)' \
    '    os.chmod(bin_file, 0o755)' \
    '    with open(done, "w") as df:' \
    '        df.write(ver)' \
    '    print("zandserver %s is installed." % ver)' \
    > "$WORK/check.py"
  echo "Downloading zandserver $VERSION..."
  for base in $BASES; do
    if [ ! -f "$WORK/done" ]; then
      rm -f "$WORK/ZandServer2.zip"
      curl -fsSL --connect-timeout 20 -o "$WORK/ZandServer2.zip" "$base/$FILE"
      python3 "$WORK/check.py" "$WORK/ZandServer2.zip" "$SHA256" "$WORK/done" "$base" "$APP_DIR" "$BIN_FILE" "$VERSION"
    fi
  done
  if [ -f "$WORK/done" ]; then
    installed=1
    echo "Next time, just type zandserver."
    echo ""
  else
    echo "Couldn't download zandserver. Check the internet"
    echo "connection, wait a few minutes after an"
    echo "update, and paste the line again."
  fi
  rm -rf "$WORK"
fi
if [ "$installed" = 1 ] && [ -z "$ZAND_NO_START" ]; then
  python3 "$BIN_FILE"
fi
