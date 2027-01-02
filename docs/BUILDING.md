# Building OpenMon without installing Godot locally

OpenMon can be exported on GitHub Actions. The workflow downloads the official Godot editor binary and matching export templates onto the hosted runner, imports the project, runs the headless tests, then creates desktop game archives.

## Run a build

1. Open the repository's **Actions** tab.
2. Select **Build OpenMon**.
3. Press **Run workflow**.
4. Choose `all`, `windows`, or `linux`.
5. Open the completed workflow run and download the artifact from its **Artifacts** section.

The workflow is manual-only (`workflow_dispatch`). It does not run on every push or pull request.

## Output

- `OpenMon-Windows-x64.zip` — contains `OpenMon.exe`.
- `OpenMon-Linux-x64.zip` — contains the Linux x86_64 executable.

Both exports embed their game data package in the executable. Players do not need to install Godot or the Godot Editor. The Linux executable may still require common system libraries provided by the Linux distribution.

## Build process

The workflow:

1. Downloads the official Godot 4.8 Linux editor binary.
2. Downloads and installs the matching official 4.8 export templates.
3. Imports the project in headless editor mode.
4. Runs the 0.1.0 through 0.7.0 headless regression suites, including the 3D scene/world smoke test and battle rules.
5. Exports the selected desktop targets using `godot/export_presets.cfg`.
6. Uploads the ZIP files as a workflow artifact for 14 days.

No signing keys, personal access tokens, or third-party asset services are needed for these unsigned prototype builds.

## Notes

- The build is a development prototype, not a signed commercial release.
- Godot version and export templates must match.
- JSON files are included using the export preset's `include_filter`.
- To change export behavior, edit `godot/export_presets.cfg`.
