# Panama Canal Puzzle — C

The original implementation, written in 2014 for COSI 21a (Data Structures) at Brandeis.
Solves the 2x6 sliding-tile puzzle (`CANAMA / PANAL_` -> `PANAMA / CANAL_`) with a
breadth-first search, using a hand-written hash table (chained buckets), queue and stack.

## Build and run

Requires a C compiler (`gcc` or `clang`) and `make`.

```sh
make                # compiles panama_canal.c -> ./panama_canal
./panama_canal      # prints each step of the solution, then statistics
make clean          # removes the binary
```

Without make:

```sh
gcc -o panama_canal panama_canal.c
./panama_canal
```

The program takes no input. It finishes in well under a second and prints the
solution steps (with the piece and direction moved at each step), followed by
hash table and queue statistics.

## Layout

- `panama_canal.c` — the final, working solver (was `P1_7.c`).
- `drafts/` — earlier versions, kept for history. Not all of them work:
  - `P1_6.c` compiles and runs, and is nearly identical to the final version.
  - `P1.c`, `P1_3.c`, `P1clean.c` do not compile (early work in progress).
  - `solveEC.c` is the unfinished extra-credit attempt (binary search trees
    instead of hash buckets). It compiles but crashes in `insertToBST`.

To try a draft: `gcc -w -o /tmp/draft drafts/P1_6.c && /tmp/draft`
(`-w` silences warnings that modern compilers raise about 2014-era code).

## Notes

- Memory is allocated with `malloc` for every position and never freed. That is
  fine for a run-once program, but it is the leak the Zig port later fixed with
  an arena allocator.
