news <- readLines("NEWS", warn = FALSE)
description <- read.dcf("DESCRIPTION")

heading <- grep("^1[.]8-9 \\([0-9]{4}-[0-9]{2}-[0-9]{2}\\)$", news, value = TRUE)
if (length(heading) != 1L) {
    stop("NEWS must contain exactly one dated 1.8-9 heading.")
}

newsDate <- sub("^1[.]8-9 \\(([^)]+)\\)$", "\\1", heading)
descriptionDate <- unname(description[1L, "Date"])
if (!identical(newsDate, descriptionDate)) {
    stop("The NEWS and DESCRIPTION dates do not agree.")
}

for (stage in seq_len(15L)) {
    pattern <- paste0("Stage ", stage, "([^0-9]|$)")
    if (!any(grepl(pattern, news))) {
        stop("NEWS does not contain an entry for Stage ", stage, ".")
    }
}

cat("Stage 16 NEWS coverage check passed.\n")
