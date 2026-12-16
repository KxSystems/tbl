# tbl

A [KDB-X](https://code.kx.com/) module to look at a table, whatever its source: a database, a file you loaded, or a result of a query.

```q
q).tbl:use`kx.tbl
q).tbl.describe ([]a:1 2 0N 4;b:`x`y`x`)       / per-column statistics
q).tbl.peek[trade;12]                           / the first rows and rows from evenly spaced places
q)-1 .tbl.glimpse 5 sublist trade                / the type and first values of each column, one line each
q)-1 .tbl.toMarkdown .tbl.peek[trade;12]        / the same rows as a Markdown table
```

The module provides:

- [`describe`](docs/reference.md#describe) returns statistics of each column of a table: type, counts of values, nulls and distinct values, mean, standard deviation, quartiles, range and most frequent value. It works like `describe` of pandas and polars, with one row for each column.
- [`peek`](docs/reference.md#peek) returns rows of a table to look around in it: the first rows, then blocks of rows from evenly spaced places in the rest of it, in the order of the table.
- [`glimpse`](docs/reference.md#glimpse) returns the type and values of each column of a table, one line for each column, so a wide table can be read without scrolling. It works like `glimpse` of polars.
- [`toMarkdown`](docs/reference.md#tomarkdown) returns a table as the lines of a Markdown table, like `to_markdown` of pandas. Numeric columns are right-aligned.

## Testing

Included in this repository is a set of [github actions](.github/workflows/test.yml) used to test the module APIs. They test the module with vanilla KDB-X and with [qmamba](https://github.com/KxSystems/qmamba/).

## API Documentation

:point_right: [`API reference`](docs/reference.md)

## Installation Documentation

:point_right: [`Install guide`](docs/install.md)

## Notice

Copyright (c) 2026 KX Systems, Inc.

Licensed under the Apache License, Version 2.0.
