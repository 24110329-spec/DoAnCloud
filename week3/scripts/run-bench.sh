#!/usr/bin/env bash
set -euo pipefail

export OMP_NUM_THREADS=1
source /etc/profile.d/openmpi.sh 2>/dev/null || true

OUT_DIR="/shared/bench_results"
mkdir -p "$OUT_DIR"
CSV="$OUT_DIR/results.csv"
MED="$OUT_DIR/medians.csv"
echo "bench,p,run,total_s,compute_s,comm_s" > "$CSV"
echo "bench,p,run,total_s,compute_s,comm_s" > "$MED"

median_of_3() {
  printf "%s\n" "$1" "$2" "$3" | sort -n | awk 'NR==2{print $1}'
}

run_case() {
  local bench="$1"
  local p="$2"
  local hostfile="/shared/hosts_${p}"
  head -n "$p" /shared/hosts_all > "$hostfile"

  local t_vals=()
  local c_vals=()

  for r in 1 2 3; do
    if [[ "$bench" == matmul_* ]]; then
      N="${bench#matmul_}"
      OUT=$(mpirun --hostfile "$hostfile" --map-by ppr:1:node -x OMP_NUM_THREADS=1 /shared/matmul_mpi "$N")
      T=$(echo "$OUT" | awk -F'total=' '{print $2}' | awk '{print $1}')
      C=$(echo "$OUT" | awk -F'compute=' '{print $2}' | awk '{print $1}')
      COMM=$(awk -v t="$T" -v c="$C" 'BEGIN{d=t-c; print (d<0?0:d)}')
      echo "${bench},${p},${r},${T},${C},${COMM}" >> "$CSV"
      t_vals+=("$T"); c_vals+=("$C")
    elif [[ "$bench" == "pi" ]]; then
      OUT=$(mpirun --hostfile "$hostfile" --map-by ppr:1:node -x OMP_NUM_THREADS=1 /shared/pi_mpi 200000000)
      T=$(echo "$OUT" | awk -F'time=' '{print $2}' | awk '{print $1}')
      echo "${bench},${p},${r},${T},," >> "$CSV"
      t_vals+=("$T")
    elif [[ "$bench" == "sim" ]]; then
      OUT=$(mpirun --hostfile "$hostfile" --map-by ppr:1:node -x OMP_NUM_THREADS=1 python3 /shared/sim_mpi.py)
      T=$(echo "$OUT" | awk -F'time=' '{print $2}' | awk '{print $1}')
      echo "${bench},${p},${r},${T},," >> "$CSV"
      t_vals+=("$T")
    fi
  done

  MED_T=$(median_of_3 "${t_vals[0]}" "${t_vals[1]}" "${t_vals[2]}")
  if [[ "$bench" == matmul_* ]]; then
    MED_C=$(median_of_3 "${c_vals[0]}" "${c_vals[1]}" "${c_vals[2]}")
    MED_COMM=$(awk -v t="$MED_T" -v c="$MED_C" 'BEGIN{d=t-c; print (d<0?0:d)}')
    echo "${bench},${p},median,${MED_T},${MED_C},${MED_COMM}" >> "$MED"
  else
    echo "${bench},${p},median,${MED_T},," >> "$MED"
  fi
}

for bench in matmul_2048 matmul_4096 pi sim; do
  for p in 1 2 3 4; do
    echo "Running $bench on p=$p..."
    run_case "$bench" "$p"
  done
done
echo "Done. Saved to $CSV and $MED"
