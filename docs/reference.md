# tbl Reference

The `tbl` module looks at a table. [`describe`](#describe) summarises each column, and [`peek`](#peek) returns rows from evenly spaced places, so you can see what a table holds without printing all of it. They take any table or keyed table, wherever it comes from: a database, a file you loaded, or a result of a query.

- **One call.** Each function takes a table and returns a table, so the result can be queried, saved or joined.
- **Types you can rely on.** The functions check their arguments, so a value that isn't a table signals a type error.
- **Only q.** The module is written in q, with nothing to compile.

The examples use this table:

```q
q)t:([]a:1 2 0N 4;b:`x`y`x`;c:("ab";"";"cd";"ab");d:2024.01.01 2024.01.03 0N 2024.01.02)
```

## Functions

| Function | Description |
| --- | --- |
| [`describe`](#describe) | Return statistics of each column of a table |
| [`peek`](#peek) | Return rows of a table from evenly spaced places |

`describe` takes one argument. `peek` is [variadic](https://code.kx.com/kdb-x/how_to/basics/work-with-functions.html#variadic-functions): it takes a table, and optionally a count of rows. As with any variadic function, a call with fewer arguments runs rather than projects.

## describe

```q
.tbl.describe[table]
```

Returns a table keyed by `column`, with one row of statistics per column of `table`. A keyed table is unkeyed first, so its key columns are described too. Each column of the input is a row, like `meta`, and `qtype` is the type char of `meta`.

| Column | Description | Applies to |
| --- | --- | --- |
| `column` | column name | all |
| `qtype` | type char, as in `meta` | all |
| `n` | number of non-null values | all |
| `nulls` | number of nulls; an empty string counts as null | all |
| `unique` | number of distinct non-null values | all |
| `mean` | mean, as a float | numeric |
| `std` | sample standard deviation (divides by n-1), as a float | numeric |
| `low` | smallest value; for symbols and strings, the first in sort order | all |
| `p25`, `median`, `p75` | quartiles, by linear interpolation; a float for numeric columns, the column's own type for temporal ones | numeric and temporal |
| `high` | largest value; for symbols and strings, the last in sort order | all |
| `top` | most frequent value | boolean, guid, byte, char, symbol and string |
| `freq` | number of times `top` occurs | as `top` |

**Numeric** columns are boolean, byte, short, int, long, real and float. **Temporal** columns are timestamp, month, date, datetime, timespan, minute, second and time. A column of strings counts as a string column, and a general (mixed or nested) column holds anything: an element is null when it is a null atom or an empty collection (list, dictionary or table), `low` and `high` follow q's sort order across types, and no numeric statistic or `top` applies.

Statistics that don't apply to a column are null. `low`, the quartiles, `high` and `top` hold values of different types, so they are general lists.

```q
q).tbl.describe t
column| qtype n nulls unique mean     std      low        p25        median     p75        high       top  freq
------| -------------------------------------------------------------------------------------------------------
a     | j     3 1     3      2.333333 1.527525 1          1.5        2f         3f         4          0n
b     | s     3 1     2                        `x         0n         0n         0n         `y         `x   2
c     | C     3 1     2                        "ab"       0n         0n         0n         "cd"       "ab" 2
d     | d     3 1     3                        2024.01.01 2024.01.02 2024.01.02 2024.01.03 2024.01.03 0n
```

`describe` sorts every column to find the quartiles and ranges, so on a large table it costs about as much as sorting each column once. To describe a sample of a large table, use [`peek`](#peek) first.

## peek

```q
.tbl.peek[table]
.tbl.peek[table; count]
```

Returns about `count` rows of `table` to look around in it, 20 by default: the first rows, then blocks of rows from nine evenly spaced places in the rest of the table, in the order of the table. A table that has no more rows than `count` is returned whole. A keyed table stays keyed.

The blocks are one tenth of `count` long, and the first block takes the rows that they leave out, so the result has `count` rows and a table sorted by one column is not judged by its first rows alone. With a `count` under 10 there is no room for blocks, and the result is the first `count` rows.

```q
q).tbl.peek[([]a:til 1000);12]
a  
---
0  
1  
2  
3  
127
252
376
501
625
750
874
999
```

A negative or null `count` signals an error. The `count` is a short, an int or a long; any other type signals a type error.
