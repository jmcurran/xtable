# Stage 19.9.8 NEWS heading runner repair

The Stage 19.9.7 package changes and tests passed, but the no-vignettes package check reported a NOTE because the runner rewrote the first NEWS line as a bare four-component version heading.

This repair changes runner logic only. The runner now writes the canonical heading form `Changes in version <version> (<date>)`, which is accepted by R's NEWS parser. No production package behaviour or test expectation changes are introduced.
