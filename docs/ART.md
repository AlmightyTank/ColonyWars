# v0.1B art foundation

Direction: fixed, directly overhead 2D, natural colors, detailed organic silhouettes and readable team markers. The earlier concept image is a quality reference, not an imported game asset.

All artwork in assets/terrain, assets/ants and assets/props in this slice consists of original SVG vector illustrations constructed for Colony Wars using generated geometry, gradients and layered details. No downloaded artwork, external fonts, textures, models or third-party asset packs are used. Source: this project / v0.1B implementation. No third-party attribution is required; repository ownership and distribution licensing remain the owner's decision. Do not treat absence of a project license as an open-source license.

| Group | Source sizes | Contents |
|---|---|---|
| Terrain | 256 x 256 | tiled soil and feathered moss overlay |
| Ants | 128 x 128 | worker and soldier, four directional-rotation-ready gait frames each |
| Props | 128 x 128 | rock, leaf, twig, seed pile, strawberry, nest mound |

Godot imports SVGs as textures; no runtime vector renderer or external asset dependencies. The preview uses one repeated soil texture, deterministic prop placement, 36 animated actors and blue/red ring markers. From v0.1C, sprites follow fixed-step movement state and the blue team responds to player orders. Gathering and combat are not yet implemented. All art can be replaced with higher-detail painted or pre-rendered sprites without changing the intended game rules.

Manual acceptance: launch the Windows build; confirm the battlefield fills the viewport, textures are readable, no visible severe tiling seams, team rings are distinct, both castes animate, and there is no clipping of the title/footer at 1280 x 720. This is a stylized layered first pass, not the photorealistic quality of the concept. Visual acceptance and frame rate still need to be measured on Windows.
