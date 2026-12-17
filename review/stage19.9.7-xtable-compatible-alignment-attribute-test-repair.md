# Stage 19.9.7: xtable-compatible alignment attribute test repair

The focused xtable-compatible specification test used `unname()` when comparing
alignment values. `unname()` removes names but preserves the custom
`rowNameAlignment` attribute, so the comparison with a plain character vector
failed even though the stored values and row-name alignment were correct.

The test now compares the underlying alignment values with `as.vector()` and
continues to test `rowNameAlignment` separately. Production code is unchanged.
