# Supplement to Metric Dimension of Hypercubes

## Finding the ten landmarks in dimension 18

The construction in Section 2.3 was obtained from
a $10\times18$ sign matrix with 64 unresolved pairs. Exhaustive
replacement of two rows gave no improvement. Replacing three columns
yielded a detecting matrix differing from the original in only four
entries. We describe the search and verify the minimality of this
modification for the specified initial matrix.

### Row replacements

The starting matrix in `q18/seeds/near64.txt` has a single
relation up to sign. Its support has size twelve, giving the
$2^{18-12}=64$ collisions. To try replacing any two rows, fix the
other eight. Make one fixed row positive by negating columns, and
list the relations shared by these eight rows.

For each possible replacement row up to sign, record which of those
relations it preserves. For two replacement rows the surviving
relations are the intersection of their two lists. Sum $2^{18-s}$
over the surviving relations of support size $s$, stopping as soon
as the count reaches 64. There are $\binom{10}{2}$ choices of rows to
replace and $2^{17}$ possible rows up to sign. Including repeated
rows gives $\binom{10}{2}\binom{2^{17}+1}{2}$ trials. None improves
the count.

### Column replacements

Choose three column positions to replace and keep the other fifteen
columns fixed. Tabulate all sums of the fixed columns with coefficients
in $\{-1,0,1\}$. If the fixed columns already have a relation, no
replacement of the other three can remove it.

Up to negation there are 512 column types. At each insertion, reject
a column if it and a ternary combination of earlier insertions sum
to a value in the table of fixed-column sums. This tests all relations using the
latest insertion, since its coefficient may be fixed to $+1$.
Any rejected partial set remains invalid under extension.

### The resulting construction

Replacing columns $1,13,14$ works. The insertion order first gave a
solution differing in six entries after undoing the sign normalizations.
A closer match is possible by reordering the insertions. In the original
labeling, with both row and column indices starting at one, either
of the following sets of four entry flips suffices.
$$
\begin{array}{cccc}
 (3,13)&(4,14)&(6,14)&(7,1)\\
 (3,14)&(4,1)&(6,1)&(7,13).
\end{array}
$$
Both yield the same detector up to column permutations and row and
column sign changes.
The resulting ten-row matrix and the conversion to the binary certificate are in Appendix B of the paper.

### Minimality for the initial matrix

With the rows and columns in their original order, these are the
only two ways to obtain a detector by changing at most four signs. The test of all replacements of two rows covers
any edits affecting at most two rows. For three affected rows, keep
the seven others fixed. As in the two-row test, keep only relations
that survive all three changed rows. Test one flip per row ($699\,840$
choices), then two on one row and one on each other row
($17\,845\,920$ choices). Neither search succeeds. The remaining
$\binom{10}{4}18^4=22\,044\,960$ choices change four rows once each
and give exactly the two solutions displayed. These are local
statements about the specified starting matrix.

## Certificates from the preliminary version

Each row is a landmark in sign notation. The plus and minus symbols represent +1 and −1. The verifier inputs are in the certificates directory of the source archive.

### Dimension 15, 9 landmarks

~~~text
----++++++-++++
-++-+-++++-----
+-+++-+-----+++
++----++--+-+-+
-+-+---++--++--
+--------+---+-
++++-+-+-+-++-+
++++--+-++++++-
+-+-++--+--++--
~~~

### Dimension 24, 13 landmarks

~~~text
-+--+-++-+-++-+-+-+-++--
+-+--++++---+++++++--++-
--+-+---++-+-+-++-++-++-
+++--+-+++----++++++++++
-+-+-+--++-++-+--+-+-++-
+-++++-+++--++++--+++-+-
--++-+++++-+-+-+-+--+++-
++++++++++----++--+--++-
-+--+-++-++--+-+-+-+-++-
+-+--++++-++--+---+++-+-
--+-+---+++-+-++-+--+++-
+++--+-+++++++++--+--+++
+-++++-+++++--+++++--++-
~~~

### Dimension 26, 14 landmarks

~~~text
++++++++-+++++++++++++++++
--+--+-+-+-+-+-++-++-++-++
-+-+--+-++-+-++-+-+-++++++
++++---+++--+--++++++++++-
--+-+-+-++-+-+-+-+--+-++++
+--++--+++--++++--++++-+++
-+-+++-+++-+--+--+-+-+++++
++++++++++--+--+--+-++++++
--+--+-+-++-+-+--+--+-++++
+--+-++++-+++--+--++++-+++
-+-+--+-+++-++-+-+-+-+++++
++++---+++++++++--+-++++++
--+-+-+-+++-+-+-+-++-+++++
+--++--++++++--++++-++++++
~~~

### Dimension 29, 15 landmarks

~~~text
+++++++++-+++++++++++++++++++
--+--+-+-+-+-+-+-+-++-+-+-++-
+--+--+++++---+++++-+++--++++
-+-+-+--+-++-+--+-+++-++-++++
++++--+--+++--+--++++++++++++
--+-+-+-+-++-+-+-+-+-+-+-+-++
+--++++--+++--+++++---+++++-+
-+-++-++-+++-+--+-++-+--+-+++
++++++++++++--+--+++--+--++++
--+--+-+-+-++-+-+-++-+-+-+-++
+--+--+++++-+++--+-+--+++++-+
-+-+-+--+-+++-++-+++-+--+-+++
++++--+--+++++++++++--+--++++
--+-+-+-+-+++-+-+-+++-+-+-+++
+--++++--++++++--++++++--++++
~~~
