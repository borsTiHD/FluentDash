# Releasing

[Start page](../readme.md) · For maintainers

`scripts/release.ps1` checks that `main` is clean and pushed, then sets and pushes the next version tag. GitHub builds the `.rmskin` file and publishes the release.

```powershell
.\scripts\release.ps1 patch          # or minor, major, 1.2.3, 1.3.0-beta.1
.\scripts\release.ps1 patch -DryRun  # only the checks
.\scripts\build.ps1 1.2.3            # only build the package, into dist
```

The package has all files that are tracked by git, except the ones that are only for development (`$exclude` in `scripts/build.ps1`). The pictures and pages in `docs` are not part of it.

How the skins work inside is described in [`AGENTS.md`](../AGENTS.md).
