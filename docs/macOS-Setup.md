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

## Token troubleshooting
If setup cannot retrieve a nonempty Keychain password or Canvas returns 401, choose c at the recovery prompt. Copy the actual generated token in Canvas after the prompt appears, return to Terminal and press Enter without pasting. Setup validates the clipboard token against the configured Canvas origin, updates Keychain, checks the saved value and clears the clipboard. This optional fallback briefly passes the token in local process arguments; use only on a trusted Mac. The manual Keychain method remains available.

To check whether a credential is empty without revealing it:

    security find-generic-password -s CanvasSync -a "$(id -u)" -w | wc -c

A result of 1 indicates an empty value plus newline. Never share tokens or screenshots showing them. A 401 means authentication failed; a 403 means access was forbidden. Endpoint-specific errors during synchronization need not stop other downloads.

The first Widener macOS trial authenticated successfully and reported 90 local files for its first processed course after clipboard-based credential recovery. Full sync, cloud upload and scheduled execution were not yet verified. The integrated recovery flow is newly implemented and not yet live-tested.
