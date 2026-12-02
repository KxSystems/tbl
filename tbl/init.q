// tbl: Functions to look at a table: describe gives statistics of each column, and peek returns rows from evenly spaced places.
// A kdb-x module. Load it with .tbl:use`kx.tbl.
//
// The functions check the type of their arguments: a parameter written x:table is a table or a keyed table.

// @private
// The number of places that peek takes rows from: the start and evenly spaced places in the rest of the table.
places:10

// @private
// A filter function for typed arguments: x:table returns x when it is a table or a keyed table, and signals a type error otherwise.
table:{$[.Q.qt x;x;'`$"type: table is expected"]}

// @private
// A filter function for typed arguments: integer x returns x as a long when it is a short, an int or a long atom, and signals a
// type error otherwise.
integer:{$[(type x)in -5 -6 -7h;"j"$x;'`$"type: an integer is expected"]}

// @private
// Linear interpolation between the closest ranks of sorted, a list without nulls.
// Temporal values interpolate as longs, which a float would round at nanosecond precision.
quantile:{[sorted;p:`f]
  if[0=n:count sorted;:0n];
  lo:floor pos:p*n-1;
  hi:(n-1)&lo+1;
  $[(type sorted)in 12 13 14 16 17 18 19h;
    sorted[lo]+"j"$(pos-lo)*"j"$sorted[hi]-sorted lo;
    sorted[lo]+(pos-lo)*("f"$sorted hi)-sorted lo]}

// @private
// Statistics of one column.
stats:{[x]
  typ:type x;
  isString:(typ=0h)&all 10h=type each x;
  / an element of a general column is null when it is a null atom or an empty collection (list, dictionary or table)
  present:x where$[isString;0<count each x;typ=0h;not{$[0>type x;null x;0=count x]}each x;not null x];
  n:count present;
  isNumeric:typ in 1 4 5 6 7 8 9h;
  isTemporal:typ within 12 19h;
  isCategory:isString|typ in 1 2 4 10 11h;
  / symbols, strings, guids and chars need only their range and frequency, which the distinct values and their counts give
  isCounted:isString|typ in 2 10 11h;
  groups:$[isCategory&n>0;group present;()!()];
  counts:count each groups;
  sorted:$[isCounted&n>0;asc key groups;asc present];
  quartiles:$[isNumeric|isTemporal&n>0;quantile[sorted]each .25 .5 .75;3#0n];
  ([qtype:.Q.ty x;
    n;
    nulls:count[x]-n;
    unique:$[isCategory&n>0;count groups;count distinct present];
    mean:$[isNumeric&n>0;avg"f"$present;0n];
    std:$[isNumeric&n>1;sdev"f"$present;0n];
    low:first sorted;
    p25:quartiles 0;
    median:quartiles 1;
    p75:quartiles 2;
    high:last sorted;
    top:$[count counts;first where counts=max counts;0n];
    freq:$[count counts;max counts;0N]])}

// @private
// The statistics of each column of the table t, keyed by column.
byColumn:{[t]1!([]column:cols t),'stats each value flip t}

// @kind function
// @fileoverview Returns statistics of each column of a table: type, counts of values, nulls and distinct values, mean, standard deviation, quartiles, range and most frequent value.
// @param x {table} A table, or a keyed table, which is unkeyed first.
// @return {table} Keyed by column, one row for each column of x: qtype, n, nulls, unique, mean, std, low, p25, median, p75, high, top and freq. A statistic that doesn't apply to a column is null.
// @see peek
// @example describe
// tbl.describe ([]a:1 2 0N 4;b:`x`y`x`)
describe:{[x:table]byColumn 0!x}

// @private
// The rows of the table t, of size rows from places evenly spaced places, in order.
peekRows:{[t;size:`j]
  if[(null size)|size<0;'"tbl: peek takes a count of rows that is not negative"];
  rows:count t;
  if[size>=rows;:t];
  per:size div places;
  / the first block takes the rows that the others leave out
  head:size-per*places-1;
  starts:head+floor(rows-(head+per))*(til places-1)%places-2;
  t(til head),raze starts+\:til per}

// @kind function
// @fileoverview Returns rows of a table to look around in it: the first rows, then blocks of rows from evenly spaced places in the rest of it, in the order of the table. A table that has no more rows than asked for is returned whole.
// @param params {list} A table, optionally followed by a count of rows, 20 by default, which is a short, an int or a long. Passed as arguments: peek[table] or peek[table;count].
// @return {table} A table, or keyed table, of the sampled rows.
// @see describe
// @example peek
// tbl.peek[([]a:til 1000);12]
peek:('[{[params]
  n:count params;
  if[not n in 1 2;'"tbl: expected 1 or 2 arguments, but received ",string n];
  t:table first params;
  keyed:99h=type t;
  rows:peekRows[0!t;$[n=2;integer params 1;20]];
  $[keyed;(count keys t)!rows;rows]};enlist])

export:([describe;peek])
