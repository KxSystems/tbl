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

t.feature `toMarkdown;
t.before[{tbl:: use`kx.tbl;tab:: ([]s:`a`bb;p:1.5 22;d:2024.01.01 0Nd)}];
t.assertMatch[{tbl.toMarkdown tab};("| s   |   p | d          |";"| --- | --: | ---------- |";"| a   | 1.5 | 2024.01.01 |";"| bb  |  22 |            |");([name:"header, alignment row and rows; numbers right-aligned, nulls blank"])];
t.assertMatch[{tbl.toMarkdown[([k:`a`b]v:1 2)]};("| k   |   v |";"| --- | --: |";"| a   |   1 |";"| b   |   2 |");([name:"a keyed table is unkeyed first"])];
t.assertMatch[{tbl.toMarkdown[([]t:("x|y";"a\tb\nc"))]};("| t     |";"| ----- |";"| x\\|y  |";"| a b c |");([name:"pipes are escaped, tabs and newlines become spaces"])];
t.assertMatch[{tbl.toMarkdown[([]c:("café";"ab"))]};("| c    |";"| ---- |";"| café |";"| ab   |");([name:"width counts characters, not bytes"])];
t.assertMatch[{tbl.toMarkdown[([]c:(1;`a);l:(1 2;3 4))]};("| c   | l   |";"| --- | --- |";"| 1   | 1 2 |";"| `a  | 3 4 |");([name:"general and nested columns"])];
t.assertMatch[{tbl.toMarkdown[([]a:`long$();b:`$())]};("|   a | b   |";"| --: | --- |");([name:"an empty table has the header and alignment rows"])];
t.assertMatch[{count tbl.toMarkdown[([]a:til 1000)]};1002;([name:"every row is returned"])];
t.assertError[{tbl.toMarkdown 5};"type: table is expected";([name:"toMarkdown of something else"])];
t.assertMatch[{tbl.toMarkdown flip(enlist`$"a|b")!enlist 1 2};("| a\\|b |";"| ---: |";"|    1 |";"|    2 |");([name:"pipes in column names are escaped"])];
t.assertMatch[{tbl.toMarkdown[([]t:("a\rb";"c\r\nd"))]};("| t   |";"| --- |";"| a b |";"| c d |");([name:"carriage returns become spaces"])];
t.assertMatch[{tbl.toMarkdown[([]b:01b)]};("|   b |";"| --: |";"|   0 |";"|   1 |");([name:"booleans are right-aligned"])];
t.assertMatch[{tbl.toMarkdown[([]c:(0N;`a))]};("| c   |";"| --- |";"|     |";"| `a  |");([name:"null atoms of a general column are blank"])];

/ the domain of an enumeration in a test is looked up in the root namespace
tbltestsym:`p`q;
t.feature `glimpse;
t.before[{tbl:: use`kx.tbl;tab:: ([]a:1 2 0N 4;b:`x`y`x`;c:("ab";"";"cd";"ab");d:2024.01.01 2024.01.03 0N 2024.01.02)}];
t.assertMatch[{tbl.glimpse tab};("Rows: 4";"Columns: 4";"a  long    1 2 0N 4";"b  symbol  `x`y`x`";"c  string  (\"ab\";\"\";\"cd\";\"ab\")";"d  date    2024.01.01 2024.01.03 0N 2024.01.02");([name:"counts, then one aligned line for each column"])];
t.assertMatch[{tbl.glimpse[tab;`string]~tbl.glimpse tab};1b;([name:"`string is the default"])];
t.assertMatch[{tbl.glimpse[tab;`table]};([column:`a`b`c`d]datatype:`long`symbol`string`date;values:("1 2 0N 4";"`x`y`x`";"(\"ab\";\"\";\"cd\";\"ab\")";"2024.01.01 2024.01.03 0N 2024.01.02"));([name:"`table is keyed by column"])];
t.assertMatch[{tbl.glimpse 2 sublist tab};("Rows: 2";"Columns: 4";"a  long    1 2";"b  symbol  `x`y";"c  string  (\"ab\";\"\")";"d  date    2024.01.01 2024.01.03");([name:"fewer rows with sublist"])];
t.assertMatch[{exec datatype from tbl.glimpse[([]b:01b;x:0x0102;h:1 2h;i:1 2i;e:1 2e;f:1 2f;ch:"ab";p:2#.z.p;m:2#2024.01m;z:2#.z.z;n:2#.z.n;u:2#12:30;v:2#12:30:00;t:2#12:30:00.000;g:2#0Ng);`table]};`boolean`byte`short`int`real`float`char`timestamp`month`datetime`timespan`minute`second`time`guid;([name:"the names of the types of simple columns"])];
t.assertMatch[{exec datatype from tbl.glimpse[([]m:(1;`a);n:(1 2;3 4);s:`tbltestsym$`p`q;e:(();()));`table]};`general`general`symbol`general;([name:"general columns, and an enumeration is a symbol column"])];
t.assertMatch[{tbl.glimpse[([]s:`tbltestsym$`p`q)]2};"s  symbol  `p`q";([name:"an enumeration shows its symbols"])];
t.assertMatch[{tbl.glimpse[([k:1 2]v:`a`b);`table]`k};`datatype`values!(`long;"1 2");([name:"a keyed table is unkeyed first"])];
t.assertMatch[{tbl.glimpse ([]a:`long$())};("Rows: 0";"Columns: 1";"a  long  `long$()");([name:"an empty table"])];
t.assertError[{tbl.glimpse 5};"type: table is expected";([name:"glimpse of something else"])];
t.assertError[{tbl.glimpse[tab;`csv]};"tbl: glimpse takes a returnType of `string or `table";([name:"an unknown returnType"])];
t.assertError[{tbl.glimpse[tab;"table"]};"tbl: glimpse takes a returnType of `string or `table";([name:"the returnType is a symbol"])];
t.assertError[{tbl.glimpse[tab;`string;1]};"tbl: expected 1 or 2 arguments, but received 3";([name:"too many arguments"])];

t.feature `toMarkdownSplayed;
t.before[{tbl:: use`kx.tbl;root:: hsym`$"tbltest_splayed";(` sv root,`t`) set .Q.en[root]([]a:1 0N;s:`x`)}];
t.after[{d:` sv root,`t;hdel each(` sv/:d,/:key d),(d;` sv root,`sym;root)}];
t.assertMatch[{tbl.toMarkdown get` sv root,`t};("|   a | s   |";"| --: | --- |";"|   1 | x   |";"|     |     |");([name:"a splayed table is as in memory"])];
t.assertMatch[{tbl.glimpse get` sv root,`t};("Rows: 2";"Columns: 2";"a  long    1 0N";"s  symbol  `x`");([name:"glimpse of a splayed table"])];

t.teardown[];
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
