import plistlib
from pathlib import Path
import subprocess
import sys

label="org.canvassync.agent"
home=Path.home()
state=home/"Library/Application Support/CanvasSync"
state.mkdir(parents=True,exist_ok=True)
agents=home/"Library/LaunchAgents"
agents.mkdir(exist_ok=True)
target=agents/(label+".plist")
domain="gui/"+str(__import__("os").getuid())
subprocess.run(["launchctl","bootout",domain,str(target)],capture_output=True)
with target.open("wb") as f:
    plistlib.dump({"Label":label,"ProgramArguments":[sys.executable,str(Path(__file__).with_name("canvas_sync.py").resolve())],"RunAtLoad":True,"StartInterval":21600,"StandardOutPath":str(state/"sync.log"),"StandardErrorPath":str(state/"errors.log")},f)
subprocess.run(["launchctl","bootstrap",domain,str(target)],check=True)
