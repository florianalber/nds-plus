# NDS Plus
Nintendo DS core for the Analogue Pocket (openFPGA), a fork of GuardianSoul/openfpga-NintendoDS. Since the move to 0.5.6 its RTL is the original's; the fork adds its own core id, the GitHub Actions build and releases.

# Commands
- Lint: `python3 tools/ds/qlint.py` (prints nothing when it passes)
- Tests: `make fetch-tests`, then `make test` (needs Verilator, Icarus Verilog, Yosys, clang and lld, see `BUILDING.md`). With the Ubuntu packages: `make test TOOLS=/usr/bin`; Verilator 5.020 can't compile `test-gpu3d`
- Build: push the branch. The `Build` workflow runs `scripts/build_ds.sh` for every seed in `.github/build-seeds`

# Working rules
- Run Quartus builds and seed sweeps on GitHub Actions.
- Merge a pull request without asking once its build is green. Measurement pull requests stay unmerged.
- Publish a release only when the owner asks for it. The `Release` workflow (from `main`, input `version`) needs a `## vX.Y.Z` section in `CHANGELOG.md`.
- Never describe something as tested on a Pocket unless the owner reported that test.
- Post nothing (issues, pull requests, comments) in upstream repositories unless the owner asks.
- Updates from the original: where it has a feature too, take its version. Merge with a merge commit, not a squash, so the next update merges cleanly. Keep the fork's own files: this file, `.claude/`, `.github/build-seeds`, the `Build` and `Release` workflows, `tools/ds/pick_release_build.py`, the fork's parts of `tools/ds/package_release.py`, `CHANGELOG.md`, `README.md` and `THIRD_PARTY_NOTICES.md`.
- `sim/sys/tb_sys.cpp` and `sim/ds_dev/tb_ds_dev.*` have the fork's corrections for 0.6.0, which the original's tests lacked. When the original updates them, take its version.
- Use the `verify` skill before finishing a change in behaviour.

# Pitfalls
- `BUILDING.md` names Quartus 25.1 and the seed `9asRZUQAYCDJHSKbgg`. The fork builds with Quartus Lite 23.1.1 and without the letter `b`, which needs a netlist kept on the maintainer's machine. `.github/build-seeds` holds the seeds that pass and the results of earlier sweeps.
- The chip is full: 0.6.0 fits only with the netlist pass (letter `Z`, `tools/netopt`), which takes hours. The `Build` workflow runs it once in the `netlist` job and caches the proven steps for the seeds. Any RTL change needs the pass again, then a seed sweep.
- Packages from the `Build` workflow carry the original's core id and overwrite an installed original core. Only release packages use `florianalber.NDSPlus`. Say so when handing over a test package.
