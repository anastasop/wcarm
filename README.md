# wcarm 

An exercise on armv7 32-bit assembly. It reads text from standard input,
extracts words, counts, sorts and outputs in alphabetical order.
It roughly does

```
tr A-Z a-z | tr -cs a-z '$\n' | sort | uniq -c | sort -k2
```

To build you need the GNU assembler and an armv7 machine.
Tested only on raspberry pi 3b+ running rasbian.

```
as -w -g -o wcarm.o wcarm.s && ld -o wcarm wcarm.o
```

Run it like

```
$ cat LICENSE | ./wcarm
184 a
1 ability
1 about
3 above
1 absence
1 absolute
1 absolutely
1 abuse
2 accept
4 acceptance
...
```

The program does not use libc. It implements io, buffering and
memory allocation with direct calls to syscalls read, write, mmap.
It uses a random binary tree to count and sort the words.

## Bugs

Certainly. Planning an 64-bit rewrite. 

## License

Released under the GPL v3.
