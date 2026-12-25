# Eval: adr-author

## Deterministic assertions (pass/fail, non-gating)

- [ ] ADR frontmatter present: status, context, decision, consequences, supersedes,
            superseded by
- [ ] ADR filename follows `NNNN-title.md` convention
- [ ] No grab-bag module references without ADR exception
- [ ] Superseded by ADR has reverse link

## LLM judge path (advisory only, non-gating)

- Model: gpt-4o-mini
- Prompt: evaluate ADR completeness and correctness
- This judge's recommendation does not gate pass/fail; only deterministic
    assertions above matter
