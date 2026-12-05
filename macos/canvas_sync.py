import argparse
import fcntl
import getpass
import hashlib
import html
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time
from urllib.parse import urlsplit, quote
from urllib.request import Request, build_opener, HTTPRedirectHandler
from urllib.error import HTTPError, URLError

STATE = Path.home() / "Library/Application Support/CanvasSync"
SERVICE = "CanvasSync"
ACCOUNT = str(os.getuid())

def origin(value):
    u = urlsplit(value.strip())
    if u.scheme != "https" or not u.hostname or u.username or u.password or u.port not in (None,443) or u.path not in ("","/") or u.query or u.fragment:
        raise ValueError("Enter only the HTTPS Canvas website origin")
    return "https://" + u.hostname

def safe(value):
    value = re.sub(r'[<>:"/\\|?*\x00-\x1f]', "_", str(value)).strip(" .") or "Unnamed"
    if len(value.encode()) > 180:
        stem, ext = os.path.splitext(value)
        suffix = "_" + hashlib.sha256(value.encode()).hexdigest()[:10] + ext[:12]
        value = stem.encode()[:140].decode("utf-8","ignore") + suffix
    return value

class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None

class HTTPSRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if urlsplit(newurl).scheme != "https":
            raise ValueError("Insecure attachment redirect")
        return super().redirect_request(req, fp, code, msg, headers, newurl)

def request(url, token=None):
    if urlsplit(url).scheme != "https":
        raise ValueError("HTTPS required")
    opener = build_opener(NoRedirect() if token else HTTPSRedirect())
    headers = {"Authorization": "Bearer " + token} if token else {}
    for attempt in range(4):
        try:
            return opener.open(Request(url, headers=headers), timeout=90)
        except HTTPError as exc:
            if attempt == 3 or exc.code not in (429,500,502,503,504):
                raise
        except URLError:
            if attempt == 3:
                raise
        time.sleep(5 * 2**attempt)

def api(base, token, path):
    url = base + path if path.startswith("/") else path
    while url:
        u = urlsplit(url)
        if u.scheme != "https" or u.netloc != urlsplit(base).netloc or not u.path.startswith("/api/v1/"):
            raise ValueError("Unexpected API URL")
        with request(url, token) as response:
            data = json.load(response)
            link = response.headers.get("Link","")
        yield from data if isinstance(data,list) else [data]
        match = re.search(r'<([^>]+)>\s*;\s*rel="next"', link)
        url = match.group(1) if match else None

def setup():
    base = origin(input("Canvas HTTPS website: "))
    root = Path(input("Local cloud storage root: ").strip().strip('"')).expanduser().resolve()
    if not root.is_dir():
        raise ValueError("Cloud folder not found")
    print("Open Keychain Access and create a password item named CanvasSync, account " + ACCOUNT + ", with your Canvas token as password. Update that item when renewing.")
    input("Press Enter once the Keychain item is ready: ")
    try:
        token = credential()
    except subprocess.CalledProcessError:
        token = ""
    while True:
        if token:
            try:
                list(api(base,token,"/api/v1/users/self"))
                print("Canvas authentication successful",flush=True)
                break
            except HTTPError as exc:
                if exc.code != 401:
                    raise
                print("Canvas rejected the token (401). Check its expiration and university account.")
        else:
            print("No token was retrieved from Keychain.")
        choice = input("Retry Keychain (r), read clipboard (c), or quit (q): ").strip().lower()
        if choice == "q":
            raise SystemExit("Setup cancelled")
        if choice == "r":
            try:
                token = credential()
            except subprocess.CalledProcessError:
                token = ""
        elif choice == "c":
            input("Copy the actual Canvas token in your browser, then return and press Enter without pasting: ")
            token = subprocess.check_output(["pbpaste"],text=True).strip()
            if not token:
                continue
            try:
                list(api(base,token,"/api/v1/users/self"))
            except HTTPError as exc:
                if exc.code != 401:
                    raise
                print("Clipboard token rejected (401).")
                token = ""
                continue
            print("Clipboard token validated. Saving to local Keychain; token briefly appears in local process arguments.")
            subprocess.run(["security","add-generic-password","-U","-a",ACCOUNT,"-s",SERVICE,"-w",token],check=True)
            if credential() != token:
                raise SystemExit("Keychain verification failed. Check for duplicate entries.")
            subprocess.run(["pbcopy"],input="",text=True,check=True)
            print("Credential saved and clipboard cleared.")
        else:
            token = ""
    (STATE/"config.json").write_text(json.dumps({"base":base,"root":str(root/"Canvas Course Materials")}))
    
def credential():
    return subprocess.check_output(["security","find-generic-password","-s",SERVICE,"-a",ACCOUNT,"-w"], text=True).strip()

def sync():
    cfg = json.loads((STATE/"config.json").read_text())
    base, token = origin(cfg["base"]), credential()
    root = Path(cfg["root"])
    root.mkdir(parents=True,exist_ok=True)
    def optional(path):
        try:
            yield from api(base,token,path)
        except (HTTPError,URLError,ValueError) as exc:
            print("Endpoint unavailable:",path, getattr(exc,"code",type(exc).__name__),flush=True)
    for course in api(base,token,"/api/v1/courses?enrollment_state=active&per_page=100"):
        cid = int(course["id"])
        print("COURSE",cid,course.get("name","Course"),flush=True)
        folder = root / safe(str(cid)+"_"+course.get("name","Course"))
        folder.mkdir(exist_ok=True)
        seen = set()
        def download(f):
            if not f.get("url") or f.get("locked_for_user") or f.get("hidden_for_user"):
                return
            fid = int(f["id"])
            if fid in seen:
                return
            dest = folder/"Attachments"/safe(str(fid)+"_"+f.get("display_name","file"))
            dest.parent.mkdir(exist_ok=True)
            stamp = STATE / (hashlib.sha256((base+str(dest)).encode()).hexdigest()+".stamp")
            version = str(f.get("updated_at",""))
            if dest.exists() and version and stamp.exists() and stamp.read_text()==version:
                seen.add(fid)
                return
            temp = None
            try:
                with request(f["url"]) as response, tempfile.NamedTemporaryFile(dir=STATE,delete=False) as out:
                    temp = Path(out.name)
                    while chunk := response.read(1024*1024):
                        out.write(chunk)
                if f.get("size") is not None and temp.stat().st_size != int(f["size"]):
                    raise ValueError("Size mismatch")
                shutil.move(str(temp),str(dest))
                stamp.write_text(version)
                seen.add(fid)
                print("Downloaded",fid,dest.name,flush=True)
            except (OSError,ValueError) as exc:
                print("Attachment failed:",fid,getattr(exc,"code",type(exc).__name__),flush=True)
            finally:
                if temp:
                    temp.unlink(missing_ok=True)
        def file_id(fid):
            for f in optional(f"/api/v1/courses/{cid}/files/{int(fid)}"):
                download(f)
        def save(kind, ident, title, body):
            target = folder/kind
            target.mkdir(exist_ok=True)
            raw = html.unescape(body or "")
            plain = html.unescape(re.sub(r"<[^>]+>"," ",body or ""))
            (target/safe(str(ident)+"_"+title+".txt")).write_text(title+"\n\n"+plain,encoding="utf-8")
            for c,f in re.findall(r"/courses/(\d+)/files/(\d+)",raw):
                if int(c)==cid:
                    file_id(f)
        def page(slug):
            for p in optional(f"/api/v1/courses/{cid}/pages/{quote(slug,safe='')}"):
                if not p.get("locked_for_user"):
                    save("Pages",p.get("page_id",slug),p.get("title",slug),p.get("body"))
        prefix=f"/api/v1/courses/{cid}"
        for f in optional(prefix+"/files?per_page=100"):
            download(f)
        for a in optional(prefix+"/assignments?per_page=100"):
            if not a.get("locked_for_user"):
                save("Assignments",a["id"],a["name"],a.get("description"))
        for p in optional(prefix+"/pages?per_page=100"):
            page(p["url"])
        for m in optional(prefix+"/modules?per_page=100"):
            if m.get("state")=="locked":
                continue
            lines=[]
            for i in optional(prefix+f"/modules/{m['id']}/items?per_page=100"):
                lines.append(i.get("type","")+": "+i.get("title",""))
                if i.get("type")=="File":
                    file_id(i["content_id"])
                elif i.get("type")=="Page":
                    page(i["page_url"])
            save("Modules",m["id"],m["name"],"\n".join(lines))
        for c in optional(prefix+"?include[]=syllabus_body"):
            save("Syllabus","syllabus","Syllabus",c.get("syllabus_body"))
        for a in optional(f"/api/v1/announcements?context_codes[]=course_{cid}&per_page=100"):
            save("Announcements",a["id"],a["title"],a.get("message"))
        print("Course",cid,"local files:",sum(p.is_file() for p in folder.rglob("*")),flush=True)
    print("Sync pass finished",flush=True)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--setup",action="store_true")
    args=parser.parse_args()
    STATE.mkdir(parents=True,exist_ok=True,mode=0o700)
    with (STATE/"sync.lock").open("a") as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        if args.setup:
            setup()
        sync()

if __name__=="__main__":
    try:
        main()
    except HTTPError as exc:
        raise SystemExit("Canvas HTTP error " + str(exc.code) + ". Check permissions, token expiration and website.") from None
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        raise SystemExit("Setup or sync failed: " + type(exc).__name__ + ". Check local configuration and Keychain.") from None
