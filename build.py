#!/usr/bin/env python3
"""Downloads the system images that the app offers, unmodified and pinned by digest.

Usage: systems/build.py OUTPUT_DIRECTORY [ID...]
To move to a newer image, change its digest here and publish the files as a new release.
"""
import hashlib
import json
import pathlib
import sys
import urllib.request

# File name -> Docker Hub repository and digest of its only arm64 layer.
IMAGES = {
    "ubuntu-24.04-aarch64.tar.gz":
        ("library/ubuntu", "db78941d81a270f80f15ffc644e865daabc6aad876ce406accb07346f1eebd5d"),
    "debian-13-aarch64.tar.gz":
        ("library/debian", "9ecb652be573c707bd41b8b97f2597c2edd52a5ca421b966f5c8fc8a118ba6ed"),
    "kali-2026.4-aarch64.tar.gz":
        ("kalilinux/kali-rolling", "fe494a51cd7e7355154b4dfdcfbed000a9804aac47b088aeef273cfc0670b10c"),
}


def fetch(url, headers={}):
    return urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=120).read()


def main():
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for name, (repository, digest) in IMAGES.items():
        if sys.argv[2:] and name.split("-")[0] not in sys.argv[2:]:
            continue
        token = json.loads(fetch(
            "https://auth.docker.io/token?service=registry.docker.io"
            f"&scope=repository:{repository}:pull"))["token"]
        data = fetch(f"https://registry-1.docker.io/v2/{repository}/blobs/sha256:{digest}",
                     {"Authorization": f"Bearer {token}"})
        if hashlib.sha256(data).hexdigest() != digest:
            sys.exit(f"{name}: wrong SHA-256")
        (out / name).write_bytes(data)
        print(f"{name}\t{len(data)}\t{digest}")


main()
