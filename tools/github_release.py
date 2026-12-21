"""GitHub release assets and a persistent, conditional CurseForge upload journal."""
import base64
import hashlib
import json
import urllib.request
from zipfile import ZipFile

from curseforge import ReleaseError, request, validate_zip
from versions import channel

REPO = "Pandakrieger12/Arachnophobia-Shield"
STATE = "curseforge-records"


class GitHub:
    def __init__(self, token, sha):
        if not token:
            raise ReleaseError("Missing GITHUB_TOKEN")
        self.headers = {"Authorization": "Bearer " + token, "User-Agent": "Arachnophobia-Shield-Release"}
        self.sha = sha

    def api(self, route, method="GET", data=None, missing=False):
        host = "https://api.github.com"
        kind = "application/json"
        if isinstance(data, bytes):
            host = "https://uploads.github.com"
            kind = "application/zip" if route.endswith(".zip") else "text/plain"
        elif data is not None:
            data = json.dumps(data).encode()
        return request(f"{host}/repos/{REPO}/{route}", {**self.headers, "Content-Type": kind},
                       method, data, missing)

    def drafts(self, tag):
        # The by-tag endpoint only guarantees published releases.
        for page in range(1, 101):
            rows = self.api(f"releases?per_page=100&page={page}")
            for release in rows:
                if release["tag_name"] == tag:
                    return release
            if len(rows) < 100:
                return None
        raise ReleaseError("Release search was incomplete")

    def release(self, version, path, notes, existing_only):
        tag = "v" + version
        prerelease = channel(version) != "release"
        current = self.api("releases/tags/" + tag, missing=True)
        if existing_only:
            if not current or current["draft"] or current["prerelease"] != prerelease:
                raise ReleaseError("A published GitHub release of the requested type is required")
            self.restore(current, path, version)
            return
        ref = self.api("git/ref/tags/" + tag, missing=True)
        if ref and self.api("commits/" + tag)["sha"] != self.sha:
            raise ReleaseError("Tag already belongs to a different commit. Use existing mode.")
        release = current or self.drafts(tag)
        if release is None:
            release = self.api("releases", "POST", {
                "tag_name": tag, "target_commitish": self.sha,
                "name": f"Arachnophobia Shield {version}", "body": notes,
                "draft": True, "prerelease": prerelease})
        if (release["prerelease"] != prerelease or release["body"].strip() != notes or
                (release["draft"] and release["target_commitish"] != self.sha)):
            raise ReleaseError("Conflicting GitHub release. Nothing overwritten.")
        route = f"releases/{release['id']}"
        for file in (path, path.with_suffix(".zip.sha256")):
            asset = next((a for a in release["assets"] if a["name"] == file.name), None)
            if not asset:
                if not release["draft"]:
                    raise ReleaseError("Published GitHub asset missing")
                asset = self.api(f"{route}/assets?name={file.name}", "POST", file.read_bytes())
            verify_asset(asset, file.read_bytes())
        if release["draft"]:
            self.api(route, "PATCH", {"draft": False, "make_latest": "false" if prerelease else "true"})
        check = self.api("releases/tags/" + tag)
        if check["draft"] or check["id"] != release["id"] or self.api("commits/" + tag)["sha"] != self.sha:
            raise ReleaseError("GitHub release or tag verification failed")

    def restore(self, release, path, version):
        # Backfill a pre-existing, public GitHub release without rebuilding its bytes.
        # Read only fixed public URLs and never send a token on redirects.
        results = []
        for f in (path, path.with_suffix(".zip.sha256")):
            asset = next((a for a in release["assets"] if a["name"] == f.name), None)
            if not asset or not 0 < asset["size"] < 10_000_000:
                raise ReleaseError("Missing or unexpected GitHub asset")
            url = f"https://github.com/{REPO}/releases/download/v{version}/{f.name}"
            with urllib.request.urlopen(url, timeout=60) as response:
                raw = response.read(asset["size"] + 1)
            verify_asset(asset, raw)
            results.append(raw)
        digest = hashlib.sha256(results[0]).hexdigest()
        if results[1].decode().split() != [digest, path.name]:
            raise ReleaseError("Published checksum mismatch")
        restored = path.with_suffix(".verified.zip")
        restored.write_bytes(results[0])
        validate_zip(restored, version)
        with ZipFile(path) as built, ZipFile(restored) as original:
            if set(built.namelist()) != set(original.namelist()):
                raise ReleaseError("Archive contents differ from tested manifest")
            for item in built.namelist():
                if item.endswith((".toc", ".lua", ".xml", ".tga", ".ogg")) and built.read(item) != original.read(item):
                    raise ReleaseError("Published runtime differs from the tested code")
        restored.replace(path)
        path.with_suffix(".zip.sha256").write_bytes(results[1])

    def record(self, version):
        if not self.api(f"git/ref/heads/{STATE}", missing=True):
            self.api("git/refs", "POST", {"ref": f"refs/heads/{STATE}", "sha": self.sha})
        data = self.api(f"contents/uploads/{version}.json?ref={STATE}", missing=True)
        if data:
            return json.loads(base64.b64decode(data["content"]))
        return None

    def save(self, version, record, previous=None):
        # No sha on create. GitHub rejects concurrent creation of the same path.
        encoded = base64.b64encode(json.dumps(record, indent=2).encode()).decode()
        body = {"branch": STATE, "message": f"CurseForge {version} · {record['state']}", "content": encoded}
        if previous:
            body["sha"] = previous
        result = self.api(f"contents/uploads/{version}.json", "PUT", body)
        return result["content"]["sha"]


def verify_asset(asset, raw):
    if (asset["state"] != "uploaded" or asset["size"] != len(raw) or
            asset.get("digest") != "sha256:" + hashlib.sha256(raw).hexdigest()):
        raise ReleaseError("Missing or conflicting GitHub asset digest")
