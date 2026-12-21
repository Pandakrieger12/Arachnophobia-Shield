"""Offline publication tests. No network access or credentials required."""
import hashlib
import io
import json
import os
from pathlib import Path
import secrets
import sys
import tempfile
import unittest
from email.parser import BytesParser
from email.policy import default
from unittest.mock import Mock, patch
from urllib.error import HTTPError
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import curseforge as cf
import deploy
import github_release as gh
import versions

VERSION = "2.0.0-beta.3"
TYPES = [{"name": "WoW Forever", "slug": "wow-forever", "id": 41}]
GAMES = [{"gameVersionTypeID": 41, "name": cf.PATCH, "id": 52}]


class Deployment(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.zip = self.root / f"ArachnophobiaShield-{VERSION}-Forever.zip"
        with ZipFile(self.zip, "w") as archive:
            archive.writestr(versions.TOC, f"## Interface: 16001\n## Version: {VERSION}\n")
        self.raw = self.zip.read_bytes()
        self.zip.with_suffix(".zip.sha256").write_text(hashlib.sha256(self.raw).hexdigest()+"  "+self.zip.name)
        self.token = secrets.token_hex(16)
        self.client = cf.CurseForge(self.token, cf.PROJECT)

    def test_strict_version(self):
        for v in ("1.0", "01.2.3", "1.0.0-rc.2", "1.0.0-beta.0", "1.0.0\nX=1", "../1.0.0"):
            with self.assertRaises(ValueError):
                versions.channel(v)

    def test_notes_and_sync(self):
        log = self.root / "CHANGELOG.md"
        source = f"## {VERSION} — 2026-12-21\n\nEnglish notes\n### Detail\nYes\n## 1.0.0\nold"
        log.write_text(source)
        self.assertEqual(versions.notes(VERSION, self.root), "English notes\n### Detail\nYes")
        for path in (versions.TOC, "ArachnophobiaShield/Panel.lua", "README.md", "preview/index.html"):
            dest = self.root / path
            dest.parent.mkdir(exist_ok=True)
            dest.write_bytes((ROOT / path).read_bytes())
        versions.sync(VERSION, self.root)
        self.assertEqual((self.root / "README.md").read_text().count(VERSION), 4)
        self.assertEqual(versions.toc_version((self.root / versions.TOC).read_text()), VERSION)
        self.assertEqual(log.read_text(), source)
        for text in ("", "## "+VERSION, source+"\n## "+VERSION+"\nmore"):
            log.write_text(text)
            with self.assertRaises(ValueError):
                versions.notes(VERSION, self.root)

    def test_catalog_exact_only(self):
        other = dict(GAMES[0], gameVersionTypeID=1)
        self.assertEqual(cf.game_version(TYPES, [other]+GAMES), (41,52))
        for types, rows in (([],GAMES), (TYPES*2,GAMES), (TYPES,[other]),
                            (TYPES,GAMES*2), (TYPES,[dict(GAMES[0],name="1.60.2")])):
            with self.assertRaises(cf.ReleaseError):
                cf.game_version(types, rows)

    def test_project_and_credentials_required(self):
        for token, project in (("",cf.PROJECT), (self.token,"123")):
            with self.assertRaises(cf.ReleaseError):
                cf.CurseForge(token,project)

    @patch("curseforge.request")
    def test_channels_and_multipart(self, request):
        request.return_value = {"id": 123}
        for v, kind in (("1.2.3","release"),("1.2.3-alpha.1","alpha"),(VERSION,"beta")):
            self.assertEqual(self.client.upload(self.zip, v, "notes", 52), 123)
            endpoint, headers, method, data = request.call_args.args
            self.assertEqual(method,"POST")
            self.assertEqual(endpoint, f"{cf.BASE}/projects/{cf.PROJECT}/upload-file")
            self.assertTrue(headers["X-Api-Token"] == self.token)
            self.assertNotIn(self.token.encode(), data)
            msg = BytesParser(policy=default).parsebytes(
                f"Content-Type: {headers['Content-Type']}\r\n\r\n".encode()+data)
            metadata, file = list(msg.iter_parts())
            self.assertEqual(metadata.get_param("name",header="Content-Disposition"), "metadata")
            content = json.loads(metadata.get_payload(decode=True))
            self.assertEqual(content["gameVersions"],[52])
            self.assertEqual(content["releaseType"],kind)
            self.assertEqual(content["changelog"],"notes")
            self.assertEqual(file.get_filename(), self.zip.name)
            self.assertEqual(file.get_payload(decode=True), self.raw)

    @patch("curseforge.request")
    def test_no_false_success(self, request):
        for value in (None, {}, {"id":0}, {"id":True}, {"id":"1"}, {"errorCode":403,"id":5}):
            request.return_value=value
            with self.assertRaises(cf.ReleaseError):
                self.client.upload(self.zip, VERSION, "notes", 52)

    @patch("curseforge.urllib.request.build_opener")
    def test_no_retry_or_error_body(self, opener):
        send = opener.return_value.open
        send.side_effect=HTTPError(cf.BASE,403,self.token,{},io.BytesIO(self.token.encode()))
        with self.assertRaises(cf.ReleaseError) as error:
            self.client.upload(self.zip, VERSION, "notes", 52)
        self.assertNotIn(self.token,str(error.exception))
        self.assertEqual(send.call_count,1)
        self.assertIsNone(cf.NoRedirect().redirect_request(None,None,None,None,None,None))

    def test_reject_other_interface(self):
        with ZipFile(self.zip,"w") as z:
            z.writestr(versions.TOC,f"## Interface: 120000\n## Version: {VERSION}")
        with self.assertRaises(cf.ReleaseError):
            cf.validate_zip(self.zip,VERSION)

    def test_no_ordinary_push_or_wrong_tag(self):
        for event, ref in [("push","refs/heads/main"),("push","refs/tags/v1.0.0"),
                           ("workflow_dispatch","refs/heads/dev"),("pull_request","refs/heads/main")]:
            with patch.dict(os.environ,dict(GITHUB_REPOSITORY=gh.REPO, ADDON_VERSION=VERSION,
                            RELEASE_MODE="publish",GITHUB_REF=ref,GITHUB_EVENT_NAME=event),clear=True):
                with self.assertRaises(cf.ReleaseError):
                    deploy.main()

    def test_partial_failure_stays_reserved(self):
        upstream, client=Mock(),Mock()
        records=[]
        upstream.record.side_effect=lambda v: records[-1] if records else None
        upstream.save.side_effect=lambda v,row: records.append(row.copy()) or "revision"
        client.upload.side_effect=TimeoutError
        with self.assertRaises(TimeoutError):
            deploy.send_once(upstream,client,self.zip,VERSION,"notes",52)
        with self.assertRaises(cf.ReleaseError):
            deploy.send_once(upstream,client,self.zip,VERSION,"notes",52)
        self.assertEqual(client.upload.call_count,1)

    def test_upload_once_and_checksum_conflict(self):
        upstream, client=Mock(),Mock()
        client.upload.return_value=123
        records=[]
        upstream.record.side_effect=lambda v: records[-1] if records else None
        upstream.save.side_effect=lambda v,row,*args: records.append(row.copy()) or "revision"
        with patch("deploy.summary"):
            for _ in range(2):
                self.assertEqual(deploy.send_once(upstream,client,self.zip,VERSION,"notes",52),123)
        self.assertEqual([r["state"] for r in records],["reserved","accepted"])
        records[-1]["sha256"]="changed"
        with self.assertRaises(cf.ReleaseError):
            deploy.send_once(upstream,client,self.zip,VERSION,"notes",52)
        self.assertEqual(client.upload.call_count,1)

    def test_github_draft_is_verified_before_publication(self):
        client=gh.GitHub(self.token,"commit")
        def respond(route,method="GET",data=None,missing=False):
            if route.startswith("releases/tags/"):
                return None if missing else {"draft":False,"id":12}
            if route.startswith("git/ref/"): return None
            if route.startswith("releases?"): return []
            if route=="releases":
                self.assertTrue(data["draft"] and data["prerelease"])
                return dict(data,id=12,assets=[])
            if "/assets?" in route:
                return dict(state="uploaded",size=len(data),digest="sha256:"+hashlib.sha256(data).hexdigest())
            if method=="PATCH":
                self.assertEqual(data,dict(draft=False,make_latest="false"))
                return {}
            if route.startswith("commits/"): return {"sha":"commit"}
            self.fail(route)
        client.api=Mock(side_effect=respond)
        client.release(VERSION,self.zip,"notes",False)
        self.assertEqual(sum(call.args[1:2]==("PATCH",) for call in client.api.call_args_list),1)

    def test_bad_digest(self):
        with self.assertRaises(cf.ReleaseError):
            gh.verify_asset(dict(state="uploaded",size=len(self.raw),digest="bad"),self.raw)

    @patch("curseforge.urllib.request.urlopen")
    def test_public_download_needs_matching_bytes(self, open_url):
        response=open_url.return_value.__enter__.return_value
        response.status=200
        response.read.return_value=b"not a zip"
        self.assertIsNone(cf.public_status(12345,self.zip)[1])
        response.read.return_value=self.raw
        self.assertTrue(cf.public_status(12345,self.zip)[1].endswith(self.zip.name))
