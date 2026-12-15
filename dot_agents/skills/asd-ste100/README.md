# asd-ste100

A skill that rewrites English into ASD-STE100 Simplified Technical English, so that agents and systems cannot misread it.

## Origin

Fork of [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) v0.4.0 by Dustin Yuchen Teng, MIT license.

- `SKILL.md` and this README: rewritten in this fork.
- `scripts/ste-lint.py`, `references/`, `examples/`: unchanged from upstream.

## Test

```bash
python3 scripts/ste-lint.py --selftest
python3 scripts/ste-lint.py --baseline 10 SKILL.md
```

The 10 hard findings in `SKILL.md` are the bad examples that the rule tables quote on purpose.
