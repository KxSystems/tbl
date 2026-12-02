t:use`kx.test;

t.feature `describe;
t.before[{tbl:: use`kx.tbl;tab:: ([]a:1 2 0N 4;b:`x`y`x`;c:("ab";"";"cd";"ab");d:2024.01.01 2024.01.03 0N 2024.01.02)}];
t.assertMatch[{cols tbl.describe tab};`column`qtype`n`nulls`unique`mean`std`low`p25`median`p75`high`top`freq;([name:"columns of the result"])];
t.assertMatch[{key tbl.describe tab};([]column:`a`b`c`d);([name:"one row for each column, keyed by column"])];
t.assertMatch[{exec qtype from tbl.describe tab};"jsCd";([name:"types, as in meta"])];
t.assertMatch[{exec n from tbl.describe tab};3 3 3 3;([name:"non-null counts"])];
t.assertMatch[{exec nulls from tbl.describe tab};1 1 1 1;([name:"null counts, empty strings are null"])];
t.assertMatch[{exec unique from tbl.describe tab};3 2 2 3;([name:"distinct counts"])];
t.assertMatch[{tbl.describe[tab][`a;`median]};2f;([name:"median"])];
t.assertMatch[{tbl.describe[tab][`a;`mean]};7%3;([name:"mean"])];
t.assertMatch[{tbl.describe[tab][`a;`std]};sdev 1 2 4f;([name:"standard deviation divides by n-1"])];
t.assertMatch[{tbl.describe[tab][`d;`p75]};2024.01.03;([name:"temporal quantiles keep their type"])];
t.assertMatch[{tbl.describe[tab][`b;`top`freq]};(`x;2);([name:"top and freq"])];
t.assertMatch[{tbl.describe[tab][`c;`low`high]};("ab";"cd");([name:"low and high of strings"])];
t.assertMatch[{tbl.describe[([]mixed:(1;`a;0N;();"ab";2.5;`a))][`mixed;`n`nulls`unique]};5 2 4;([name:"general column: null atoms and empty lists are nulls"])];
t.assertMatch[{tbl.describe[([]mixed:(1;`a;0N))][`mixed;`mean`std`median]};3#0n;([name:"general column: no numeric statistics"])];
t.assertMatch[{tbl.describe[([]bytes:0x0102ff)][`bytes;`mean`median]};(86f;2f);([name:"byte columns are numeric"])];
t.assertMatch[{tbl.describe[([]p:101b)][`p;`mean`top`freq]};(2%3;1b;2);([name:"booleans"])];
t.assertMatch[{tbl.describe[([k:1 2]v:3 4f)][`v;`mean]};3.5;([name:"a keyed table is unkeyed first"])];
t.assertMatch[{key tbl.describe[([k:1 2]v:3 4f)]};([]column:`k`v);([name:"the key column of a keyed table is a column"])];
t.assertMatch[{tbl.describe[([]a:`long$())][`a;`n`nulls`unique]};0 0 0;([name:"an empty table"])];
t.assertMatch[{tbl.describe[([]a:10 20 30)][`a;`p25`p75]};15 25f;([name:"quartiles interpolate"])];
t.assertError[{tbl.describe 5};"type: table is expected";([name:"describe of something else"])];
t.assertError[{tbl.describe`a`b!1 2};"type: table is expected";([name:"describe of a dictionary"])];

t.feature `peek;
t.before[{tbl:: use`kx.tbl;big:: ([]a:til 1000)}];
t.assertMatch[{tbl.peek[big;12]`a};0 1 2 3 127 252 376 501 625 750 874 999;([name:"the first rows, then rows from evenly spaced places"])];
t.assertMatch[{count tbl.peek big};20;([name:"20 rows by default"])];
t.assertMatch[{count tbl.peek[big;100]};100;([name:"a count of rows"])];
t.assertMatch[{{count tbl.peek[big;x]}each 1 5 9 10 11 99 101 999};1 5 9 10 11 99 101 999;([name:"the count of rows asked for"])];
t.assertMatch[{tbl.peek[big;5]`a};0 1 2 3 4;([name:"fewer rows than places are the first rows"])];
t.assertMatch[{tbl.peek[big;0]};([]a:`long$());([name:"no rows"])];
t.assertMatch[{tbl.peek[big;1000]~big};1b;([name:"a table with no more rows than asked for is returned whole"])];
t.assertMatch[{tbl.peek[big;5000]~big};1b;([name:"a count over the rows is the table"])];
t.assertMatch[{r:tbl.peek[big;99]`a;(r~asc r;(count r)=count distinct r)};(1b;1b);([name:"the rows are in order and don't repeat"])];
t.assertMatch[{last tbl.peek[big;50]`a};999;([name:"the last block reaches the end"])];
t.assertMatch[{tbl.peek[([k:til 1000]v:til 1000);12]};([k:0 1 2 3 127 252 376 501 625 750 874 999]v:0 1 2 3 127 252 376 501 625 750 874 999);([name:"a keyed table keeps its key"])];
t.assertMatch[{tbl.peek[([]a:til 5;b:`a`b`c`d`e);3]};([]a:0 1 2;b:`a`b`c);([name:"all the columns"])];
t.assertError[{tbl.peek[big;-1]};"tbl: peek takes a count of rows that is not negative";([name:"a negative count"])];
t.assertError[{tbl.peek 5};"type: table is expected";([name:"peek of something else"])];
t.assertMatch[{(tbl.peek[big;12h]~tbl.peek[big;12]),(tbl.peek[big;12i]~tbl.peek[big;12])};11b;([name:"the count can be a short or an int"])];
t.assertMatch[{type tbl.peek[big;5h]`a};7h;([name:"a short count gives rows of the table as they are"])];
t.assertError[{tbl.peek[big;1.5]};"type: an integer is expected";([name:"the count is not a float"])];
t.assertError[{tbl.peek[big;`a]};"type: an integer is expected";([name:"the count is not a symbol"])];
t.assertError[{tbl.peek[big;5 6]};"type: an integer is expected";([name:"the count is not a list"])];
t.assertError[{tbl.peek[big;0N]};"tbl: peek takes a count of rows that is not negative";([name:"a null count"])];
t.assertError[{tbl.peek[big;5;5]};"tbl: expected 1 or 2 arguments, but received 3";([name:"too many arguments"])];

report: t.getReport[];
params:.Q.opt .z.x;
if[`junitPath in key params;
    r: t.junitReport report;
    h:hsym first `$params`junitPath;
    h 0: r;
  ]

failed: select from report where status <> `pass;
if[0<count failed;
  -1"\n\nTest failed!\n";
  0N!failed;
  exit 1;
  ];

exit 0;
