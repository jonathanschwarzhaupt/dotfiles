---
name: asd-ste100
description: Rewrites English text into ASD-STE100 Simplified Technical English so that an agent or a system cannot misread it. Use when you write text that another agent or system will parse, such as tool descriptions, system prompts, AGENTS.md files, skill files and error messages. Also use when the user asks for an STE, plain-language or controlled-language rewrite. English only. Not for creative or marketing copy.
license: MIT (see LICENSE)
metadata:
  version: "1.0.0"
  forked-from: https://github.com/danyuchn/asd-ste100-skill (v0.4.0)
---

# Simplified Technical English (ASD-STE100)

STE removes the two main causes of misreading: words with more than one meaning, and sentences with more than one possible structure. Apply it to English only. Never apply it to German or other languages.

## Pick a mode

- **Strict:** procedures, error messages, tool descriptions, agent instructions. Apply all rules.
- **Flavored:** READMEs, PR descriptions, changelogs, explanations. Apply the structural rules. Treat the lexical rules as advice.

## Structural rules

| Rule | Do | Do not |
|---|---|---|
| Active voice | "The agent deletes the file." | "The file is deleted." (unless the actor is unknown) |
| No phrasal verbs | "Remove the panel." "Start the job." | "Take off the panel." "Spin up the job." |
| One instruction per sentence | "Open the file. Read line 3." | "Open the file and read line 3, then check it." |
| Sentence length | Max 20 words for instructions, 25 for descriptions | Long chains of clauses |
| No semicolons | Two sentences | Any semicolon |
| Short noun clusters | Max 3 nouns in a row | "fuel pump inlet valve assembly" |
| No dropped words | "Files that are not backed up will be lost." | "Files not backed up will be lost." |
| Simple tenses | "We received the report." | "We have received the report." |
| Lists for sequences | A list for 3 or more steps or conditions | A sequence inside one sentence |

Exception to simple tenses: keep a compound tense when the simple tense loses meaning. Examples are current relevance ("the job has completed") and a hedge ("may have failed").

## Lexical rules (advice)

These rules depend on the official STE dictionary, which this skill does not contain. Do not claim dictionary compliance.

- One word, one meaning: use one name for one thing and one verb for one action in a document.
- Use the verb, not a noun form of it: "analyze the log", not "perform an analysis of the log".
- Keep necessary domain terms. Define each one once if it is not common English.

## Scan before you rewrite

Synonym rotation, stacked hedges ("it is important to note that this may potentially help"), nominalizations, marketing adjectives (seamless, robust, powerful), run-on sentences, soft phrasal verbs (spin up, reach out, dive into, kick off).

## Keep the meaning

- Keep every fact, condition, number and scope qualifier.
- Keep the strength of every hedge. "May have failed" never becomes "failed". Confidence is content.
- Add no fact, cause or mechanism that the source does not state.
- If a shorter sentence loses precision, keep the longer sentence.
- Stop when the sentence is unambiguous, not when it is shortest.
- STE fixes form, not substance. If the text says nothing, say so.
- If the text already complies, do not change it.

## Linter

For a mechanical first pass, run `python3 scripts/ste-lint.py FILE` (or pipe text to stdin). Use `--json` for structured output, `--baseline N` to tolerate N hard violations, and `--disable rule1,rule2` to silence rules. It checks structure only. It does not check meaning, and it never flags hedges.

## Output

- **Rewrite requests:** output only the rewritten text. If you kept a longer phrasing on purpose, add one line: `Kept as-is: <phrase> (<precision it keeps>)`.
- **"Show the diff" or "which rules":** output a table with the columns Rule, Original and Rewrite. Then add the mode and the number of violations.
- **Your own drafting:** when you write agent-facing text as part of a larger task, apply the rules silently. This output section does not apply. Report on the task as usual.

## References

- `references/writing-rules.md`: the 9 rule sections of the standard, with sources.
- `examples/before-after.md`: official STE examples and examples for agent text.
