"""Literal text policies for string Series with missing values."""

import pandas as pd


def with_literal_flags(column, pattern, *, case=True, flags=0, regex=True, **kwargs):
    """Dispatch with a regex flag field only when the pattern is a regex."""
    return column.str.contains(
        pattern, case=case, flags=flags if regex else 0, regex=regex, **kwargs
    )


def folded(column, pattern, **kwargs):
    """Literal substring of the default full folds, allowing split expansions."""
    if not isinstance(pattern, str):
        raise TypeError("literal text required")
    return column.str.casefold().str.contains(
        pattern.casefold(), regex=False, case=True, **kwargs
    )


def whole_segment(text, pattern):
    """Slow specification that requires both endpoints in the source text."""
    if pd.isna(text):
        return pd.NA
    folded_pattern = pattern.casefold()
    return any(
        text[i:j].casefold() == folded_pattern
        for i in range(len(text) + 1)
        for j in range(i, len(text) + 1)
    )
