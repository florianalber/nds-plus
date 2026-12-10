#!/usr/bin/env python3
"""Of the Release workflow's downloaded builds (DIR/release-input-<seed>/ with
result.txt and package/SD), print the one that passed timing with the most
slack. Exits 1 when none passed."""
from pathlib import Path
import re
import sys


def slack(folder):
    result = folder/'result.txt'
    if not result.is_file() or not (folder/'package/SD/Cores').is_dir(): return None
    m = re.search(r'^RESULT .*timing PASS \(worst slack (-?[\d.]+) ns', result.read_text(), re.M)
    return float(m.group(1)) if m else None


def main():
    builds = {f: slack(f) for f in sorted(Path(sys.argv[1]).glob('release-input-*'))}
    for f, s in builds.items(): print(f'{f.name}: {"no pass" if s is None else s}', file=sys.stderr)
    passed = {f: s for f, s in builds.items() if s is not None and s >= 0}
    if not passed: sys.exit('no build passed timing')
    print(max(passed, key=passed.get))


if __name__ == '__main__': main()
