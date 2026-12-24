cd /tmp/claude-0/s/139897283381/scratchpad/mesh
printf '%s\n' "$@" | OMP_NUM_THREADS=1 xargs -P 3 -I{} sh -c 'timeout 1500 python3 centro.py {} > _fi_{}.txt 2>&1; date +%H:%M > _fi_{}.fim'
