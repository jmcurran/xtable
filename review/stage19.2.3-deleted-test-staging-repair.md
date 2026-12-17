# Stage 19.2.3: deleted-test staging repair

## Diagnosis

Stage 19.2.2 completed package installation, the permanent package tests, the source-tree validation scripts, the no-vignettes development check, and completed archive creation. It then failed during staging because `git add -u` was given explicit paths for two files that had already been removed from the working tree:

- `tests/test.news-coverage.R`
- `tests/test.tools-layout.R`

Git rejected the nonexistent pathspec before it could stage the deletions.

## Repair

The Stage 19.2.3 runner stages tracked additions, modifications, and deletions beneath `tests/` and `tools/` using directory pathspecs:

```bash
git add -u -- tests tools
```

This records the intended relocation of the two source-tree checks without naming files that no longer exist.

## Scope

This is a runner-only staging repair. It does not change production code, HTML output, test expectations, or the validation workflow established in Stages 19.2 through 19.2.2.
