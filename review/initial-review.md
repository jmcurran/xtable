# Initial review of xtable package

## Purpose

This branch reviews the current package structure and identifies areas that could
benefit from substantial refactoring. The goal is not to restyle the package, but
to understand the existing design, preserve behaviour, and identify safe
improvement paths.

## Initial observations

- Main rendering logic is concentrated in `R/print.xtable.R`.
- Multiple print methods share similar argument lists and option-handling logic.
- Tests are script-based rather than organised with `testthat`.
- Documentation appears to be maintained manually in `man/`.
- Rendering logic, validation, sanitisation, formatting, and output side effects
  are currently coupled.
- Some source files use CRLF line endings.

## High-value review areas

1. Behavioural test coverage before refactoring.
2. Separation of validation from rendering.
3. Shared option/default handling for print methods.
4. Separation of string generation from file/console output.
5. Smaller internal helpers for LaTeX and HTML rendering.
6. More systematic handling of sanitisation.
7. Documentation workflow and consistency.
8. Backward compatibility of exported functions and S3 methods.

## Refactoring principle

Avoid changing public behaviour until the existing behaviour is captured by
tests. Prefer small, behaviour-preserving internal refactors over large rewrites.