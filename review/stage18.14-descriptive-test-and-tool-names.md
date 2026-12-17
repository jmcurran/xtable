# Stage 18.14: descriptive test and tool names

## Problem

Several permanent tests and maintenance checks were named after the development
stage in which they were introduced. Those names recorded implementation history
but did not explain the behaviour each file protects.

## Change

Permanent test and tool filenames now describe their purpose, including gallery
presentation, automatic formatting, renderer coverage, command scoping, longtable
defaults, source equivalence, and other maintained checks. References in durable
review records and runner checks have been updated to use the descriptive names.

Stage numbers remain in historical review filenames, stage runners, commit
messages, and completed code-base archive names. No production code, public API,
or rendered output changes in this stage.

## Versioning and validation

The runner increments the final numeric component of the development version in
`DESCRIPTION`, adds a version-numbered `NEWS` entry after validation, runs the
complete script-style test suite and focused checks, and creates
`xtable-stage18.14-codebase.zip`.
