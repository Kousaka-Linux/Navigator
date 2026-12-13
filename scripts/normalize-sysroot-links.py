#!/usr/bin/env python3
"""Rewrite absolute sysroot symlinks as equivalent root-relative links.

This keeps host linkers from following a Precise link into the host filesystem
while preserving the same paths when the root is used as a chroot.
"""
import os
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: normalize-sysroot-links.py SYSROOT")

root = os.path.abspath(sys.argv[1])
if os.geteuid() != 0:
    raise SystemExit("run as root so root-owned package links can be updated")
changed = 0
unresolved = []
for directory, dirs, files in os.walk(root, followlinks=False):
    relative = os.path.relpath(directory, root)
    if relative == ".":
        dirs[:] = [name for name in dirs if name not in ("dev", "proc", "sys", "run")]
    for name in dirs + files:
        path = os.path.join(directory, name)
        if not os.path.islink(path):
            continue
        target = os.readlink(path)
        if not target.startswith("/"):
            continue
        target_in_root = os.path.join(root, target.lstrip("/"))
        if not os.path.lexists(target_in_root):
            unresolved.append((path, target))
            continue
        os.unlink(path)
        os.symlink(os.path.relpath(target_in_root, directory), path)
        changed += 1

print("rewrote %d absolute links in %s" % (changed, root))
if unresolved:
    print("left %d absolute links whose targets are absent:" % len(unresolved))
    for path, target in unresolved[:20]:
        print("  %s -> %s" % (path, target))
