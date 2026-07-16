# Stage 19.9.2 scalar format specification recycling repair

Stage 19.9.1 incorrectly interpreted every one-letter compact alignment or display code as a displayed-column specification whenever row names were included. This broke the established behaviour in which scalar codes such as `"r"` and `"f"` recycle across all data columns.

This repair limits row-name-inclusive interpretation to specifications that actually contain or expand to the displayed-column count. Scalar codes continue to recycle across data columns, while explicit forms such as `"rlcr"` or `"ssfs"` may include the leading row-name entry.

Focused tests cover both behaviours. No public function signatures change.
