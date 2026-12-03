# nw_hyperframes

Video studio built on [HyperFrames](https://github.com/heygen-com/hyperframes) (HTML → MP4).
Each video is its own project folder (e.g. `first-video/`), created with:

    npx -y hyperframes@0.8.155 init <name> --non-interactive --resolution portrait

Start any video work with the `/hyperframes` skill (skills live in `.claude/skills/`).

When the user gives a **reference video** ("buat macam ni", "follow this style"), use the
`/reference-motion` skill: break it into shots with `scripts/study-reference.sh`,
rebuild shot by shot with the user's own assets, then check with
`scripts/compare-to-reference.sh`. References live in `refs/` (gitignored, never committed).

## Animation skills (tools/animation-skills)
Vendored from https://github.com/artemnovitckii/claude-animation-skills (MIT; commit in
`tools/animation-skills/UPSTREAM_COMMIT`), linked into `.claude/skills/`: `/graph`, `/map-route`,
`/breakdown`, `/minimalistic-graphics`, `/dan-koe`, `/kurzgesagt`, `/low-poly`, `/minecraft`,
`/zach-d-films` (= `/zach-3d-films`), `/stick-figure`. Set up with `scripts/setup-animation-skills.sh`
(runs at session start), never the upstream `kit/setup.sh` (cdnjs + Playwright download are blocked here).
Local patch: `kit/anim.py` uses hyperframes@0.8.155 (upstream 0.8.34 won't install). Re-apply it after updating.
`/stick-figure` and `/zach-d-films` voiceovers need `--voice` (~1 GB of models from GitHub releases).

## Environment notes
- `cdn.jsdelivr.net` is blocked by the cloud network policy. Never load GSAP or other
  libraries from a CDN — vendor them into `<project>/assets/vendor/` via `npm pack`
  (see `first-video/assets/vendor/gsap.min.js`). After `init`, rewrite the CDN `<script>`.
- Render: `cd <project> && npx -y hyperframes@0.8.155 render -o renders/out.mp4`
  (renders/ is gitignored).
