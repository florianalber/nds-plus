---
name: verify
description: "Checks changes to NDS Plus with the lint, the tests, the Quartus build and a test package, and tries to break them. Use before finishing any change in behaviour, not for changes to documentation or tests only."
user-invocable: true
---

The core cannot run here. Simulation and the build are checked here, the Pocket only by the owner. Never publish a release to test something.

1. Run `python3 tools/ds/qlint.py`; it must exit with 0.
2. Run the tests of the changed area from the `Makefile`, or `make test` after `make fetch-tests`. If the tools are missing, say which tests did not run.
3. Try to break the change in simulation: a save written while the game runs, both screens, 3D scenes with many polygons, touch input. A change that should keep behaviour the same needs an equivalence check against the version before it.
4. Push the branch and wait for the `Build` workflow. At least one seed must meet timing at every corner. If all miss it, try more seeds in `.github/build-seeds` and note the results there.
5. Core flow that must always work: a game starts, its save loads and is written, both screens and touch work. Name the steps of it that the change could affect.
6. Report what ran and what it showed (seed, slack, LABs), the link to the package with the warning that it overwrites an installed original core, short test steps for the Pocket, and what is untested. On a failure, quote the error.
