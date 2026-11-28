# Colony Wars

A traditional ant-colony RTS inspired by classic base-building strategy games. Build your colony, command your swarm, conquer the backyard.

## Product direction (v0.0)
- Godot 4 native 2D, fixed overhead camera, detailed naturalistic sprites and terrain; classic right-hand production sidebar.
- Windows first; skirmish against AI first. Target matches 15–30 minutes.
- Food is the only spendable resource; finite deposits, worker collection and drop-off. Nurseries expand population capacity.
- Initial match: one Queen's Nest, 1,000 food, five workers, two soldiers, 25 population capacity per colony. Destroy the opposing Queen's Nest to win.
- Initial roster: worker, scout, soldier, acid spitter; core structures: nest, food storage, brood chamber, nursery. All provisional balance values.
- One faction with two team colors first; black, fire and carpenter ant factions later. No underground simulation or individual hunger.
- Fixed-step simulation, validated commands shared by human and AI, data-driven unit definitions, spatial queries and shared pathfinding where appropriate. Performance target: 200 active ants in first skirmish; 1,000 stress-test target, not yet measured.

## Roadmap
| Version | Scope |
|---|---|
| 0.0 | Design |
| 0.1 | Engine, art foundations, RTS controls, navigation, interface and performance |
| 0.2 | Economy |
| 0.3 | Construction and production |
| 0.4 | Combat and technology |
| 0.5 | AI and skirmish |
| 0.6 | Factions |
| 0.7 | Maps and hazards |
| 0.8 | Multiplayer |
| 0.9 | Campaign and polish |
| 1.0 | Release |

Development is slice-based. CI and portable Windows builds are planned from v0.1A. No implemented gameplay is claimed in this design baseline.
