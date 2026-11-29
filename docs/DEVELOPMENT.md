# Development

## v0.1A — project foundation
Pinned Godot 4.5.1 stable (standard, not .NET). Open project.godot in the editor or run godot --path . . This slice intentionally contains a launch screen only; it is not an RTS prototype.

Run smoke checks from the repository root:

    godot --headless --path . --editor --import --quit
    godot --headless --path . --script res://tests/smoke.gd
    godot --headless --path . --quit-after 10

Install matching official export templates, create build/windows, and run:

    godot --headless --path . --export-release "Windows Desktop" build/windows/ColonyWars.exe

CI is configured to import, run smoke checks, export a portable x86-64 Windows executable, and upload it as an Actions artifact. A Windows launch test remains a separate manual acceptance check. No installer or signing at this stage.

## v0.1B — graphical foundation
Launch the project to see the deterministic backyard art showcase. See [ART.md](ART.md) for asset provenance and visual acceptance. The smoke test now covers terrain, props, two castes, 36 preview actors and animation. The ants follow cosmetic preview paths only; there are no player orders or combat yet.

## Next slices
- v0.1C: camera, unit selection and movement.
- v0.1D: navigation, group movement and avoidance.
- v0.1E: RTS interface and minimap.
- v0.1F: performance and prototype acceptance.

Keep simulation independent from rendering; AI and player orders share a validated command path. Avoid introducing dependencies before needed. Do not claim performance until measured.
