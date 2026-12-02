# Two answers of another AI the author pasted (2026-12-02): claims to check, not his words

Kept condensed, for what they point at. Each claim is checked in `who-grasps-it-best-*.md` before anything rests on it.

**1. The eleven questions as existential questions of a system entity.** Claims: each question has a technical
reading (identity: PID, unit instance, content hash; kind: schema; place: path, address, capability slot; owner:
supervisor, service manager; ask: typed RPC, query; origin: build derivation, parent commit; purpose: what required
or started it; reach: resources read and written, dependents; validity: stale config, unverified state; authority:
write permission, immutable store; evidence: logs, hashes, telemetry). A system entity that cannot answer forces
engineers into archaeology. Where the analogy to a person stops: an artifact's answers can be designed to be exact,
if the system records identity, origin, relations and validity when the thing is created instead of throwing them
away at compile, install and boot time. The notion it adds: **the answers exist at birth and are discarded at each
handover.**

**2. Deep-space navigation.** Claims: a probe has no up, down or position of its own; orientation (attitude) and
position are separate problems, both solved only relative to references. Voyager holds attitude with a Sun sensor
and a star tracker locked on Canopus, with gyroscopes between sightings (which drift). Position and velocity come
from Earth: round-trip light time gives range, Doppler shift gives line-of-sight speed, interferometry between
distant antennas against quasars (VLBI, Delta-DOR) gives the sideways position; near a planet, pictures of it
against background stars (optical navigation). Noisy measurements are fused into one estimate weighted by
uncertainty (batch estimation, Kalman filtering). Voyager's computers were small, so the estimate was solved on
Earth and corrections sent up. The notions it adds: **there is no position without a reference; what is known has
an age and an uncertainty and drifts between sightings; many weak sightings are fused into one fix.**
