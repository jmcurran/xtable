# Stage 18.9.3: change-set directory-entry repair

## Failure

The Stage 18.9.2 runner rejected the valid directory entry `tests/` before
extracting the change set.

## Diagnosis

This is a runner validation defect. ZIP archives commonly contain explicit
directory entries in addition to file entries. The validator treated every
entry as an installable file and therefore rejected harmless entries such as
`tests/` and `review/`.

## Repair

The runner now:

- retains the existing absolute-path and parent-directory safety checks;
- permits directory entries ending in `/` only for the targeted package-tree
  directories in this change set; and
- continues to require every file entry to match the exact Stage 18.9.3
  allowlist.

No production R code, vignette content, or test expectation is changed by this
repair. The Stage 18.9.2 LaTeX configuration expectation repair remains the
only package test change installed by this change set.
