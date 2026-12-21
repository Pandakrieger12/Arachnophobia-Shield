"""Small, non-retrying client for the CurseForge author upload API."""
import hashlib
import json
import re
import secrets
import urllib.error
import urllib.request
from zipfile import ZipFile

from versions import TOC, channel, toc_version

BASE = "https://wow.curseforge.com/api"
PROJECT = "1892659"
INTERFACE = 16001
PATCH = "1.60.1"


class ReleaseError(Exception):
    """Only print locally composed messages, never remote bodies or headers."""


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def request(url, headers, method="GET", body=None, missing=False):
    """Credentialed requests never follow redirects, including on 307/308."""
    try:
        req = urllib.request.Request(url, data=body, method=method, headers=headers)
        with urllib.request.build_opener(NoRedirect).open(req, timeout=60) as response:
            if response.status not in (200, 201):
                raise ReleaseError(f"{method} returned unexpected HTTP {response.status}")
            return json.load(response)
    except urllib.error.HTTPError as error:
        if missing and error.code == 404:
            return None
        raise ReleaseError(f"{method} {url.split('?')[0]} returned HTTP {error.code}") from None
    except (OSError, ValueError):
        raise ReleaseError(f"{method} failed or returned invalid JSON") from None


def positive_id(value):
    return type(value) is int and value > 0


def game_version(types, versions):
    if not isinstance(types, list) or not isinstance(versions, list):
        raise ReleaseError("Invalid game catalog")
    families = [row['id'] for row in types if row.get('slug') == 'wow-forever'
                and row.get('name') == 'WoW Forever' and positive_id(row.get('id'))]
    if len(families) != 1:
        raise ReleaseError("Expected exactly one WoW Forever version type")
    ids = [row['id'] for row in versions if row.get('name') == PATCH
           and row.get('gameVersionTypeID') == families[0] and positive_id(row.get('id'))]
    if len(ids) != 1:
        raise ReleaseError("No unambiguous exact Forever version for the tested build")
    return families[0], ids[0]


def validate_zip(path, version):
    with ZipFile(path) as z:
        if z.testzip() is not None or len(set(z.namelist())) != len(z.namelist()):
            raise ReleaseError("Bad archive or duplicate members")
        if any(not entry.startswith('ArachnophobiaShield/') or '..' in entry or '\\' in entry
               for entry in z.namelist()):
            raise ReleaseError("Unexpected addon root or path")
        if [entry for entry in z.namelist() if entry.endswith('.toc')] != [TOC]:
            raise ReleaseError("Expected one Forever TOC")
        toc = z.read(TOC).decode()
        if (toc_version(toc) != version or
                re.findall(r"^## Interface: (.+)$", toc, re.M) != [str(INTERFACE)]):
            raise ReleaseError("Archive version or interface mismatch")
        if '%d.%d.%d' % (INTERFACE // 10000, INTERFACE // 100 % 100, INTERFACE % 100) != PATCH:
            raise ReleaseError("Interface and supported patch disagree")
    return hashlib.sha256(path.read_bytes()).hexdigest()


def multipart(meta, path):
    boundary = secrets.token_hex(24)
    prefix = (f'--{boundary}\r\nContent-Disposition: form-data; name="metadata"\r\n'
              'Content-Type: application/json; charset=utf-8\r\n\r\n'
              f'{json.dumps(meta)}\r\n--{boundary}\r\n'
              f'Content-Disposition: form-data; name="file"; filename="{path.name}"\r\n'
              'Content-Type: application/zip\r\n\r\n')
    body = prefix.encode() + path.read_bytes() + f'\r\n--{boundary}--\r\n'.encode()
    return f"multipart/form-data; boundary={boundary}", body


class CurseForge:
    def __init__(self, token, project):
        if not token or project != PROJECT:
            raise ReleaseError("Check CURSEFORGE_API_TOKEN and CURSEFORGE_PROJECT_ID")
        self.headers = {"X-Api-Token": token, "User-Agent": "Arachnophobia-Shield-Release"}
        self.endpoint = f"{BASE}/projects/{project}/upload-file"

    def resolve(self):
        types = request(BASE + "/game/version-types", self.headers)
        versions = request(BASE + "/game/versions", self.headers)
        return game_version(types, versions)

    def upload(self, path, version, notes, game_id):
        meta = {"displayName": f"Arachnophobia Shield {version} (Forever)",
                "gameVersions": [game_id], "releaseType": channel(version),
                "changelog": notes, "changelogType": "markdown",
                "isMarkedForManualRelease": False}
        kind, data = multipart(meta, path)
        result = request(self.endpoint, {**self.headers, "Content-Type": kind}, "POST", data)
        if not isinstance(result, dict) or result.get("errorCode") or not positive_id(result.get("id")):
            raise ReleaseError("No confirmed CurseForge file ID. Inspect the author dashboard.")
        return result["id"]


def public_status(file_id, path):
    # Public CDN access is independent of the authenticated upload response.
    if not positive_id(file_id):
        raise ReleaseError("Invalid stored file ID")
    url = f"https://edge.forgecdn.net/files/{file_id//1000}/{file_id%1000}/{path.name}"
    try:
        with urllib.request.urlopen(url, timeout=20) as response:
            if response.status == 200 and response.read(path.stat().st_size + 1) == path.read_bytes():
                return "Public download verified byte-for-byte", url
    except OSError:
        pass
    return "Upload accepted. Public availability and moderation status unconfirmed", None
