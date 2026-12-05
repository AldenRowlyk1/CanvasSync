# CanvasSync

Local, read-only Canvas LMS course-material synchronization for Windows. Windows and macOS preview implementations, with configurable Canvas HTTPS origins. ERAU is the Windows default.

Canvas → PowerShell or Python → OneDrive → optional AI assistant connection.

CanvasSync is AI-platform-independent: no AI account is required to synchronize files.

## Start here: installation guides

- [Windows: download files, create C:\\CanvasSync, find OneDrive and configure setup](docs/Windows-Setup.md)
- [macOS: download files, create a CanvasSync folder, find OneDrive and configure setup](docs/macOS-Setup.md)

The CanvasSync folder holds the scripts locally. The separate Canvas Course Materials folder is created automatically inside your chosen cloud root.

## Windows quick start

### 1. Download and extract the scripts

1. Open https://github.com/AldenRowlyk1/CanvasSync and choose **Code → Download ZIP**.
2. In File Explorer, open Downloads, right-click CanvasSync-main.zip and select **Extract All**.
3. Open the extracted CanvasSync-main folder, then its **windows** subfolder.
4. In File Explorer, open This PC → Local Disk (C:). Create a folder named **CanvasSync**. If you cannot create a folder there, use a permanent folder under your user profile instead.
5. Copy **CanvasSync.ps1** and **InstallSchedule.ps1** from the extracted windows subfolder into C:\CanvasSync. These are local copies, not uploads to Canvas or GitHub. Do not copy tokens or configuration files.
6. Confirm both files are directly inside C:\CanvasSync, not inside another nested folder.

### 2. Install OneDrive and find your own path

Install the OneDrive desktop client if needed and sign in with your school account. Open File Explorer and select your university OneDrive in the sidebar. Click the address bar (Ctrl+L) and copy the full local folder path. Alternatively, in PowerShell run:

```powershell
Get-ChildItem -LiteralPath $env:USERPROFILE -Directory -Filter 'OneDrive*' | Select-Object -ExpandProperty FullName
```

Example: C:\Users\YourName\OneDrive - Your University. Select the correct school folder, not a personal account or web URL. Confirm it exists and is syncing. CanvasSync creates the Canvas Course Materials subfolder automatically; do not create it or use it as the root input. Keep the scripts outside OneDrive.

### 3. Create a Canvas token

If school policy permits, sign in to Canvas, open Account → Settings → Approved Integrations → New Access Token. Use CanvasSync – Personal course material synchronization as the purpose and choose an allowed expiration date. Copy the actual generated token only when ready to enter it. Never share it. If approval is required, wait for approval. Note your Canvas HTTPS origin (for example https://erau.instructure.com), without dashboard or course paths.

### 4. Run setup

To open Windows PowerShell:

1. Click the Windows Start button or press the Windows key.
2. Type **Windows PowerShell** into the search box.
3. Click **Windows PowerShell** (not PowerShell ISE or Command Prompt). A normal window is sufficient; administrator access is not normally required.
4. Alternatively, press Windows+R, type `powershell`, and press Enter.

Run the following commands individually, pressing Enter after each one (adjust the directory if you chose a different location):

```powershell
cd C:\CanvasSync
```

```powershell
Get-ChildItem
```

```powershell
Unblock-File .\CanvasSync.ps1
```

```powershell
Unblock-File .\InstallSchedule.ps1
```

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Once the setup command runs, follow the prompts in Terminal or PowerShell. When asked for the Canvas website, use the following example.

**Example: finding your Canvas URL**

Open any course in Canvas and look at the browser address bar. For example, a course URL might be `https://yourschool.instructure.com/courses/123456` (illustrative course ID).

Enter only the website origin in CanvasSync:

```text
https://yourschool.instructure.com
```

Do not include `/courses/123456`, `/dashboard`, or `/api/v1`. Keep `https://`. Replace `yourschool` with your actual university's Canvas domain. This is a placeholder, not a working school URL. Some universities use custom domains; copy the actual origin from your browser. CanvasSync discovers your accessible courses automatically; you do not need to enter individual course URLs.

Review scripts before unblocking. Enter your Canvas origin (blank for ERAU), your actual OneDrive root and the token at the hidden prompt. Copy the token after the prompt appears so copying commands does not overwrite it. Setup starts the initial sync. Wait for the prompt to return, inspect Canvas Course Materials in OneDrive and verify files appear in OneDrive on the web.

### 5. Optional: enable automatic synchronization

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\InstallSchedule.ps1
```

```powershell
Get-ScheduledTaskInfo -TaskName "ERAU Canvas Sync"
```

The task name is retained for compatibility even at other universities. Optionally connect your school SharePoint account in ChatGPT if permitted and verify retrieval of a known lecture.


## macOS

See [macOS setup](docs/macOS-Setup.md) for the Python and Keychain implementation.

## Connect CanvasSync to ChatGPT (optional)

CanvasSync downloads files to OneDrive; it does not automatically connect your ChatGPT account. After the initial sync, verify that Canvas Course Materials appears in OneDrive on the web.

1. Sign in to ChatGPT at https://chatgpt.com.
2. Open your profile menu → Settings → Plugins (also called Apps or Connectors in some interfaces). You may also find the plugin directory in the sidebar.
3. Search for **Microsoft SharePoint** and select it.
4. Click Connect and sign in with the same university Microsoft account used in OneDrive.
5. Review the requested permissions and authorize access if your university permits it. If administrator approval is required, contact university IT.
6. Start a chat and select Microsoft SharePoint from the available plugins/tools if needed.
7. Test the connection with a prompt such as:

   > Search my Canvas Course Materials folder in SharePoint for a lecture PDF from [course name]. Open the file, summarize its contents, and cite the source.

Verify that ChatGPT actually reads the document, not just its filename. Newly uploaded files may take time to become searchable. Plugin availability depends on your ChatGPT account, workspace settings and university policies. Never share your Canvas token with ChatGPT. Connecting SharePoint is optional, and automatic synchronization is not required for this connection.

## Other AI assistants (optional)

The same synchronized files can be used with other assistants that have authorized Microsoft cloud access. No additional CanvasSync installation is needed.

| Assistant | Integration | Validation |
| --- | --- | --- |
| ChatGPT | Microsoft SharePoint plugin | Verified on ERAU |
| Claude | Microsoft 365 connector (OneDrive and SharePoint) | Vendor-documented; not yet tested with CanvasSync |
| Microsoft 365 Copilot | Copilot in OneDrive / SharePoint | Vendor-documented; not yet tested with CanvasSync |
| Gemini Enterprise | Microsoft OneDrive and SharePoint connectors | Vendor-documented; not yet tested with CanvasSync |

### Claude

Open Claude → Customize → Connectors → Microsoft 365 → Add. Choose your work or school account and sign in with the same account used for OneDrive. School accounts require Microsoft Entra administrator consent before connecting. Use document search/read permissions; write access is not needed for studying. Ask Claude to find and summarize a known lecture in Canvas Course Materials.

[Official Claude connection guide](https://support.claude.com/en/articles/15183774-connect-to-microsoft-365)

### Microsoft 365 Copilot

Sign in to OneDrive on the web with your school account, open Canvas Course Materials, select a supported document and use Copilot to ask questions or summarize it. A qualifying Microsoft 365 Copilot license is required.

[Official Copilot in OneDrive guide](https://support.microsoft.com/en-us/onedrive/get-started-with-copilot-in-onedrive)

### Gemini Enterprise

Google documents OneDrive and SharePoint connectors for Gemini Enterprise Business edition. Ask your organization's administrator about enabling the relevant connector. This does not establish equivalent support in the ordinary consumer Gemini app.

[Official Gemini Enterprise connector release notes](https://support.google.com/g/answer/16719009?hl=en)

Availability depends on licensing, account permissions and university policy. Only connect authorized accounts and materials; never provide your Canvas token to an AI assistant. Verify actual document retrieval before relying on any integration.

## Features

- Active course discovery and paginated API requests.
- Files, modules, assignments, pages, syllabus and announcements where accessible.
- Course-organized folders, attachment IDs and modification stamps.
- Local DPAPI-encrypted token, API host validation and no bearer header on attachment downloads.
- API retry backoff and exclusive local run lock.
- Scheduled six-hour runs and login trigger, with missed-run catch-up.

## Status and limitations

The original V3 workflow was verified on one ERAU Windows computer, including retrieval of a lecture through SharePoint. The repository revision adds reliability changes that have not yet been live-tested on Windows. Treat it as a preview. Course coverage is not guaranteed; 403/404 errors can be normal. External links are cataloged, not independently authenticated. HTML conversion is approximate. Cloud indexing can lag. The original macOS implementation completed a Widener sync reporting 630 local files across six courses. Newer recovery and logging changes, cloud uploads and macOS scheduling still need verification.

See [maintenance and troubleshooting](docs/Windows-Setup.md) and [security](SECURITY.md).

No paid hosting is required. Cloud storage and ChatGPT connector access depend on your accounts. This is an independent project, not an official university or Canvas product.

## License

MIT (see LICENSE). The license applies to the software, not downloaded course materials.

## Command reference

See the [complete installation and diagnostic command reference](docs/Command-Reference.md) for Windows PowerShell and macOS Terminal commands.

## Optional automatic sync and token expiration

Automatic synchronization is entirely optional. You can skip the scheduler installation and run a manual sync whenever you want. Previously downloaded files remain available in OneDrive even when the computer is off or the token expires. New downloads require a valid token and a running computer; cloud uploads require OneDrive connectivity.

ERAU tokens may expire after 30 days; other universities may have different limits. Check the actual expiration date in Canvas and renew before it expires if possible. An expired token can cause HTTP 401 errors. Open Canvas → Account → Settings → Approved Integrations, generate a replacement token with an allowed expiration, and follow the renewal steps below. Do not share the token. No reinstallation or deletion of downloaded files is needed.

### Windows renewal and manual sync

Open PowerShell in your installed script folder (for example C:\CanvasSync). Renew using:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1 -Setup
```

Enter the same Canvas origin and OneDrive root and the new token at the hidden prompt. For ordinary manual sync, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\CanvasSync.ps1
```

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

### macOS renewal and manual sync

Open Terminal in your installed script folder (for example ~/Documents/CanvasSync or ~/Documents/CanvasSync-main/macos). Update the existing CanvasSync generic password in the login Keychain (account is your numeric user ID from id -u) with the new token, then run:

```bash
python3 canvas_sync.py --setup
```

Enter the same Canvas origin and OneDrive root. If the old credential is rejected or empty, use the updated setup's clipboard recovery option c, following its prompts. For ordinary manual sync, run:

```bash
python3 canvas_sync.py
```

If automatic sync was already installed, you do not need to reinstall it. Avoid running setup during an active sync.

After confirming the replacement token works, revoke the old token if it is still active. Consider setting a personal reminder a few days before expiration; CanvasSync does not automatically renew tokens.
