"""Publish only through an explicit Actions dispatch or a version tag."""
import os
from pathlib import Path
import sys

from curseforge import CurseForge, PATCH, PROJECT, ReleaseError, positive_id, public_status, validate_zip
from github_release import GitHub, REPO
from versions import ROOT, channel, notes


def summary(line):
    print(line, flush=True)
    if os.getenv("GITHUB_STEP_SUMMARY"):
        with Path(os.environ["GITHUB_STEP_SUMMARY"]).open("a", encoding="utf-8") as f:
            print(line + "\n", file=f)


def send_once(gh, cf, path, version, text, game_id):
    digest = validate_zip(path, version)
    previous = gh.record(version)
    if previous is not None:
        if previous.get("sha256") != digest or previous.get("project") != PROJECT:
            raise ReleaseError("Conflicting upload record. No retry.")
        if previous.get("state") != "accepted" or not positive_id(previous.get("file_id")):
            raise ReleaseError("Upload outcome uncertain. Check CurseForge and reconcile the reservation first.")
        summary("Already accepted. Skipping the upload.")
        return previous["file_id"]
    row = {"project": PROJECT, "version": version, "channel": channel(version),
           "game_version": game_id, "sha256": digest, "state": "reserved",
           "run": os.getenv("GITHUB_RUN_ID")}
    revision = gh.save(version, row)
    file_id = cf.upload(path, version, text, game_id)
    summary(f"CurseForge returned file ID **{file_id}**.")
    row.update(state="accepted", file_id=file_id)
    gh.save(version, row, revision)
    if gh.record(version) != row:
        raise ReleaseError("Receipt readback failed. Do not retry the POST.")
    return file_id


def main():
    env = os.environ
    version = env["ADDON_VERSION"]
    mode = env["RELEASE_MODE"]
    channel(version)
    if env.get("GITHUB_REPOSITORY") != REPO or mode not in ("check", "publish", "existing"):
        raise ReleaseError("Unexpected repository or mode")
    if not ((env["GITHUB_EVENT_NAME"] == "workflow_dispatch" and env["GITHUB_REF"] == "refs/heads/main")
            or (mode == "publish" and env["GITHUB_EVENT_NAME"] == "push"
                and env["GITHUB_REF"] == "refs/tags/v" + version)):
        raise ReleaseError("Only manual main runs and matching version tags may deploy")
    path = ROOT / "dist" / f"ArachnophobiaShield-{version}-Forever.zip"
    validate_zip(path, version)
    text = notes(version)
    cf = CurseForge(env.get("CURSEFORGE_API_TOKEN"), env.get("CURSEFORGE_PROJECT_ID"))
    family, game_id = cf.resolve()
    summary(f"WoW Forever {PATCH} · type {family} · game version {game_id} · {version} ({channel(version)})")
    if mode == "check":
        summary("Catalog verified. No release or upload requested.")
        return
    gh = GitHub(env.get("GITHUB_TOKEN"), env["GITHUB_SHA"])
    gh.release(version, path, text, existing_only=mode == "existing")
    summary(f"GitHub release verified: https://github.com/{REPO}/releases/tag/v{version}")
    summary(f"Upload endpoint: {cf.endpoint}")
    file_id = send_once(gh, cf, path, version, text, game_id)
    status, url = public_status(file_id, path)
    summary(f"CurseForge project {PROJECT} · file {file_id} · {status}")
    if url:
        summary(url)


if __name__ == "__main__":
    try:
        main()
    except ReleaseError as error:
        sys.exit(str(error))
    except Exception as error:
        # Never render an exception that could contain a request, header or response body.
        sys.exit(f"Deployment stopped ({type(error).__name__}). Check the last confirmed step and upload record.")
