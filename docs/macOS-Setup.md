# macOS preview

Install Python 3.9+ from python.org, sign in to your cloud desktop client, and extract the repository to a permanent local folder. In Terminal, change into its macos directory.

Run:

    python3 canvas_sync.py --setup

Enter your Canvas HTTPS origin and the existing local cloud root. Follow the prompt to create a generic password in Keychain Access named CanvasSync with your numeric user ID as the account. Never put the token in a shell command or chat. Keychain may prompt for access; unattended access depends on your Keychain configuration.

After verifying downloaded files, run:

    python3 install_schedule.py

This installs a user LaunchAgent with login and six-hour triggers. To stop it:

    launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/org.canvassync.agent.plist

Delete that plist to uninstall the schedule. Revoke the token in Canvas and delete the Keychain item to remove credentials. Renew by updating the Keychain item and rerunning setup. Logs and configuration are in ~/Library/Application Support/CanvasSync. Do not share them.

This implementation is a preview, not live-tested on macOS. It requires an accessible unlocked Keychain and cloud client. External resource link cataloging is less complete than Windows. Individual endpoint and attachment failures are handled, but some filesystem or unexpected response errors can stop a run.
