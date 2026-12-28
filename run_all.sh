#!/usr/bin/env bash
# Run from the repository root:  bash run_all.sh 2>&1 | tee output.txt
cd "$(dirname "$0")"
F="-std=c11 -Wall -Wextra"
TIMEFORMAT='%R s real, %U s user, %S s sys'
echo "== Task05"; cd Task05
for b in 8 64 4096; do gcc $F -DBUFSZ=$b count.c -o count$b; echo "buf $b: $(./count$b)"; strace -c -o c.txt ./count$b >/dev/null; echo "strace -c read row:"; grep -E ' read$' c.txt; done
rm c.txt
strace -e trace=read,write,openat ./count64
strace -c ./count64
cd ../Task06; echo "== Task06"; gcc $F jobs.c -o jobs && ./jobs
gcc $F -DZOMBIE jobs.c -o zombie; ./zombie & P=$!; sleep 1; ps -o pid,ppid,stat,cmd -p $P --ppid $P; wait
gcc $F -O2 spawn_bench.c -o sb -pthread; for i in 1 2 3; do ./sb; done
cd ../Task08; echo "== Task08"; gcc $F poll.c -o poll && ./poll
cd ../Task09; echo "== Task09"; gcc $F memory.c -o memory && ./memory
cd ../Task10; echo "== Task10"; gcc $F -O2 calls.c -o calls; gcc $F -O2 bench_read.c -o br
for m in function getpid vdso raw; do for i in 1 2 3; do echo -n "$m: "; { time ./calls $m; } 2>&1; done; done
for m in getpid vdso raw; do echo "strace -c calls $m"; strace -c ./calls $m 2>&1 | grep -E 'getpid|clock_gettime|total'; done
for kb in 4 1024 10240; do yes "train 12 arrived" | head -c $((kb*1024)) > data; for b in 8 64 4096 fgets; do strace -c -o s.txt ./br data $b >/dev/null; t=$( { time ./br data $b >/dev/null; } 2>&1 ); echo "$kb KiB, $b: reads=$(awk '$NF=="read"{print $4}' s.txt), $t"; done; done
rm data s.txt
