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

## fframes (Rust video framework, /fframes-video skill)
Skill copied from https://github.com/dmtrKovalenko/fframes (MIT; commit in
`.claude/skills/fframes-video/UPSTREAM_COMMIT`). Run `scripts/setup-fframes.sh` once per session
before using it (system libs, newer Rust, `cargo-fframes`). In cloud sessions: no GPU, so create
projects with `--backend cpu`, and `export FFMPEG_FORCE_BUILD=1` before building (the prebuilt
FFmpeg links x264 build 163; Ubuntu ships 164). Verified: first build ~8.5 min, then a 6 s
portrait clip renders in ~2.3 s on CPU. `target/` is gitignored.

## Environment notes
- `cdn.jsdelivr.net` is blocked by the cloud network policy. Never load GSAP or other
  libraries from a CDN — vendor them into `<project>/assets/vendor/` via `npm pack`
  (see `first-video/assets/vendor/gsap.min.js`). After `init`, rewrite the CDN `<script>`.
- Render: `cd <project> && npx -y hyperframes@0.8.155 render -o renders/out.mp4`
  (renders/ is gitignored).
