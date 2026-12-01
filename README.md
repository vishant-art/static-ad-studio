# static-ad-studio

Static image ads from real photos, laid out in HTML and checked at full size against one mirrored reference ad, with no paid image credits.

A Claude Code skill. It is part of [cosmisk-skills](https://github.com/vishant-art/cosmisk-skills), a set of skills for running Meta ads for D2C brands. The lessons come from Smashed, our performance marketing agency. Published by [Cosmisk](https://cosmisk.com).

## Install

```bash
git clone https://github.com/vishant-art/static-ad-studio ~/.claude/skills/static-ad-studio
```

Start a new Claude Code session and the skill loads. To use it in one project only, clone it into that project's `.claude/skills/` folder.

## Needs

- Google Chrome or Chromium (renders the ad HTML to PNG).
- For cutouts: macOS 14 or later (`scripts/lift.swift` uses Apple's on-device subject lifting). On Windows or Linux, use any background remover instead.
- For the cutout check: Python 3 with Pillow (`python3 -m venv .venv && .venv/bin/pip install pillow`).
- Your own product and customer photos. The skill does not invent people or products.

## First run

```bash
cd ~/.claude/skills/static-ad-studio
bash scripts/render.sh examples/template.html test.png
```

`test.png` is a 1080 x 1350 feed ad built from placeholder images. Swap in your photos, then ask Claude: "make 3 static ads like this reference" with a reference ad attached.

## Inside

- `SKILL.md`: the method and the rules, with the reason for each.
- `scripts/`: helper scripts. Run any of them with `--help` first.
- `references/`: longer reference material the skill reads when needed.
- `examples/`: sample data to try the scripts on.

## Use with care

 echo "Read the rules in SKILL.md before letting Claude change a live ad account. Start with dry runs and check every change it reports.";; *) echo "Read the rules in SKILL.md and check what Claude produces before you use it.";; esac ) Example numbers are labelled as examples. Nothing here promises a result.

## Licence

MIT. See [LICENSE](LICENSE).
