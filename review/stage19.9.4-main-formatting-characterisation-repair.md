# Stage 19.9.4 main formatting characterisation repair

## Diagnosis

Stage 19.9.3 correctly established that a formatting specification with one
more entry than the number of data columns is an explicit row-name-inclusive
specification. The main formatting test still expected the historical
length-validation error for that now-valid form.

## Repair

The main formatting test now verifies that the leading alignment value is
stored as the row-name alignment and that the remaining values configure the
data columns. Existing scalar recycling, invalid-value, digit-validation,
missing-value, and malformed-object tests remain unchanged.

No production code is changed by this repair.
