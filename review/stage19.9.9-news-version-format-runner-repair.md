# Stage 19.9.9 NEWS version-format runner repair

The Stage 19.9.8 runner used the four-component DESCRIPTION version directly in a NEWS heading. The package's legacy NEWS format uses a hyphen between the minor and patch components, for example `1.8-9.9001`.

This repair keeps DESCRIPTION versions in the development form `1.8.9.xxx` while writing the corresponding NEWS heading as `1.8-9.xxx (YYYY-MM-DD)`. No package production behaviour changes.
