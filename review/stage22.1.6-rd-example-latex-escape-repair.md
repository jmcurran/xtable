# Stage 22.1.6: Rd example LaTeX escape repair

## Failure

The no-vignettes package check failed while parsing the extracted examples:

```text
'\h' is an unrecognized escape in character string
```

## Cause

The `set_column_labels()` example used an Rd string containing only two
backslashes before the LaTeX commands. Rd example extraction consumed one
escaping layer, leaving invalid R source such as `"$\hat{\beta}$"`.

## Repair

The example now uses four backslashes in both the source documentation and the
manually maintained Rd file. The extracted R example therefore contains the
valid string `"$\\hat{\\beta}$"`.

Production rendering behaviour is unchanged.
