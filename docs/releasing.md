# Tests and releases

[Start page](../readme.md) · For maintainers

## Tests

```powershell
.\scripts\test.ps1              # everything, about 40 seconds
.\scripts\test.ps1 Static, Lua  # only some groups
```

| Group | Checks |
| --- | --- |
| `Static` | Files, includes, variables, links and encoding, without Rainmeter |
| `Lua` | Results of the scripts, for example weather, cores, drives and calendar week |
| `Load` | Loads all skins with different styles and looks for errors in the log |
| `Package` | Builds the package |

`Lua` and `Load` need Rainmeter 5. They start a second, hidden instance with a copy of the skins, your own skins and settings are not touched. GitHub runs all groups for every pull request, on `main` and before a release.

`scripts/compare.ps1` helps with changes that should not be visible. It lists every option of a meter or measure that differs from `main`, no matter in which file it is.

```powershell
.\scripts\compare.ps1               # working copy and main
.\scripts\compare.ps1 HEAD GPUdash  # last commit, only one skin
```

## Releases

`scripts/release.ps1` checks that `main` is clean and pushed, then sets and pushes the next version tag. GitHub runs the tests, builds the `.rmskin` file and publishes the release.

```powershell
.\scripts\release.ps1 patch          # or minor, major, 1.2.3, 1.3.0-beta.1
.\scripts\release.ps1 patch -DryRun  # only the checks
.\scripts\build.ps1 1.2.3            # only build the package, into dist
```

The package has all files that are tracked by git, except the ones that are only for development (`$exclude` in `scripts/build.ps1`). The pictures and pages in `docs` are not part of it.

How the skins work inside is described in [`AGENTS.md`](../AGENTS.md).
