# tbl Reference

The `tbl` module looks at a table. [`describe`](#describe) summarises each column, [`peek`](#peek) returns rows from evenly spaced places, and [`glimpse`](#glimpse) shows the values of each column on one line, so you can see what a table holds without printing all of it. [`toMarkdown`](#tomarkdown) returns a table as a Markdown table, to paste into documentation, issues and chat. They take any table or keyed table, wherever it comes from: a database, a file you loaded, or a result of a query.

- **One call.** Each function takes a table and returns a table, so the result can be queried, saved or joined, or the lines of text to print with `-1`.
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
| [`glimpse`](#glimpse) | Return the type and values of each column of a table, one line for each column |
| [`toMarkdown`](#tomarkdown) | Return a table as the lines of a Markdown table |

`describe` and `toMarkdown` take one argument. `peek` and `glimpse` are [variadic](https://code.kx.com/kdb-x/how_to/basics/work-with-functions.html#variadic-functions): they take a table, and optionally a count of rows (`peek`) or a return type (`glimpse`). As with any variadic function, a call with fewer arguments runs rather than projects.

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

## glimpse

```q
.tbl.glimpse[table]
.tbl.glimpse[table; returnType]
```

Returns a glimpse of `table`: one line for each column, with its name, the name of its type and its values as q shows them. A wide table, which `show` cuts at the width of the console, can be read without scrolling. It works like `glimpse` of polars. A keyed table is unkeyed first, so its key columns are included.

`returnType` is a symbol, `` `string `` by default or `` `table ``:

- `` `string `` returns the lines of the glimpse: the counts of rows and columns, then one line for each column, with the names and types aligned. Print them with `-1`.
- `` `table `` returns a table keyed by `column`, with a `datatype` column of type names and a `values` column of strings, which you can query.

```q
q)-1 .tbl.glimpse t
Rows: 4
Columns: 4
a  long    1 2 0N 4
b  symbol  `x`y`x`
c  string  ("ab";"";"cd";"ab")
d  date    2024.01.01 2024.01.03 0N 2024.01.02

q).tbl.glimpse[t;`table]
column| datatype values
------| ----------------------------------------------
a     | long     "1 2 0N 4"
b     | symbol   "`x`y`x`"
c     | string   "(\"ab\";\"\";\"cd\";\"ab\")"
d     | date     "2024.01.01 2024.01.03 0N 2024.01.02"
```

The type name of a simple column is the one `key` gives, such as `long`, `symbol` or `timestamp`. An enumerated column, such as a `sym` column of a database, is a `symbol` column, and its values are shown as symbols. A general column of strings is a `string` column, and any other general (mixed or nested) column is a `general` column.

The values of each column are cut to the width of the console, so on a large table `glimpse` shows the first values of each column, and it is fast however many rows the table has. To show fewer values, take the first rows with `sublist`:

```q
q)-1 .tbl.glimpse 2 sublist t
Rows: 2
Columns: 4
a  long    1 2
b  symbol  `x`y
c  string  ("ab";"")
d  date    2024.01.01 2024.01.03
```

!!! note "The console size can cut the output"

    The values are formatted by `.Q.s1`, which cuts a value one character short of the console width and marks the cut with `..`. Displaying the result, rather than printing it with `-1`, can also cut the lines of the glimpse, and the columns of the table that `` `table `` returns. To see more of each column, widen the console with the [`\c`](https://code.kx.com/kdb-x/ref/syscmds.html#c-console-size) system command, or with the [`-c`](https://code.kx.com/kdb-x/ref/cmdline.html#-c-console-size) command-line option when you start q. The width is at most 2000 columns.

    ```q
    q)\c 50 500
    ```

A value that isn't a table signals a type error, and a `returnType` other than `` `string `` or `` `table `` signals an error.

## toMarkdown

```q
.tbl.toMarkdown[table]
```

Returns `table` as a list of strings, the lines of a Markdown table: the header, the alignment row and one line for each row. A keyed table is unkeyed first, so its key columns are included, and a splayed table gives the same lines as the table in memory. Numeric columns, which are boolean, byte, short, int, long, real and float, are right-aligned and the others left-aligned. Every row is returned, so take fewer with [`peek`](#peek) or `sublist` first.

Cells are the values as `string` gives them, and an element of a general (mixed or nested) column is formatted as `.Q.s1` does. Nulls, including null atoms in a general column, are blank. So that each row stays on one line and in its columns, these changes apply to the cells and to the column names:

- a pipe is escaped as `\|`
- tabs, newlines and carriage returns become spaces, and a CRLF becomes one space

Columns are padded to the width of their widest cell, counted in characters. Characters that a display draws wider than one column, such as Chinese or Japanese, count as one, so those columns don't line up as plain text; the rendered Markdown is correct.

```q
q)-1 .tbl.toMarkdown t
|   a | b   | c   | d          |
| --: | --- | --- | ---------- |
|   1 | x   | ab  | 2024.01.01 |
|   2 | y   |     | 2024.01.03 |
|     | x   | cd  |            |
|   4 |     | ab  | 2024.01.02 |
```

`toMarkdown` returns the lines rather than printing them, so you can write them to a file or post-process them. Combine it with `peek` to show a sample of a large table:

```q
q)-1 .tbl.toMarkdown .tbl.peek[trade;10]
```

A value that isn't a table signals a type error.
