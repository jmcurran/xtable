# Stage 19.9.10 NEWS chunk format runner repair

The Stage 19.9.9 runner still produced an invalid top NEWS chunk. R reported the
chunk by its heading, but the chunk also contained a bare stage label and
unindented bullets. This repair rewrites the development NEWS chunk using the
package's established structure: a parseable hyphenated version heading and
only two-space-indented bullet items before the next historical release entry.
