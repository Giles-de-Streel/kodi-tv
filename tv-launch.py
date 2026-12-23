# Run by Kodi (RunScript): starts tv-open without Kodi leaving full screen.
import os, subprocess, sys
env = {k: v for k, v in os.environ.items() if not k.startswith("PYTHON") and k != "LD_LIBRARY_PATH"}
with open(os.path.expanduser("~/.cache/tv-open.log"), "w") as log:
    subprocess.Popen([os.path.expanduser("~/.local/bin/tv-open"), sys.argv[1]], env=env,
                     stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True)
