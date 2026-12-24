#!/usr/bin/env bash
set -euo pipefail

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export NUMEXPR_NUM_THREADS=1
source /etc/profile.d/openmpi.sh 2>/dev/null || true

HOSTFILE_ALL="/shared/hosts_all"
[[ -f "$HOSTFILE_ALL" ]] || HOSTFILE_ALL="/shared/hostfile"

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
  local hf="/shared/hosts_${p}"
  awk 'NF && $1 !~ /^#/ {print $1 " slots=1"}' "$HOSTFILE_ALL" | head -n "$p" > "$hf"

  local t_vals=()
  local c_vals=()
  local flags=(
    --hostfile "$hf"
    --map-by ppr:1:node
    -x OMP_NUM_THREADS=1
    -x OPENBLAS_NUM_THREADS=1
    -x MKL_NUM_THREADS=1
    -x NUMEXPR_NUM_THREADS=1
  )

  for r in 1 2 3; do
    if [[ "$bench" == matmul_* ]]; then
      N="${bench#matmul_}"
      OUT=$(mpirun "${flags[@]}" -np "$p" python3 /shared/matmul_mpi.py "$N" | grep -E '^p=' | tail -n 1)
      echo "  [run $r] $OUT"
      T=$(echo "$OUT" | awk -F'total=' '{print $2}' | awk '{print $1}')
      C=$(echo "$OUT" | awk -F'compute=' '{print $2}' | awk '{print $1}')
      COMM=$(awk -v t="$T" -v c="$C" 'BEGIN{d=t-c; printf "%.6f", (d<0?0:d)}')
      echo "${bench},${p},${r},${T},${C},${COMM}" >> "$CSV"
      t_vals+=("$T"); c_vals+=("$C")
    elif [[ "$bench" == "pi" ]]; then
      OUT=$(mpirun "${flags[@]}" -np "$p" python3 /shared/pi_mpi.py 200000000 | grep -E '^p=' | tail -n 1)
      echo "  [run $r] $OUT"
      T=$(echo "$OUT" | awk -F'time=' '{print $2}' | awk '{print $1}')
      echo "${bench},${p},${r},${T},," >> "$CSV"
      t_vals+=("$T")
    elif [[ "$bench" == "sim" ]]; then
      OUT=$(mpirun "${flags[@]}" -np "$p" python3 /shared/sim_mpi.py | grep -E '^np=' | tail -n 1)
      echo "  [run $r] $OUT"
      T=$(echo "$OUT" | awk -F'time=' '{print $2}' | awk '{print $1}')
      echo "${bench},${p},${r},${T},," >> "$CSV"
      t_vals+=("$T")
    fi
  done

  MED_T=$(median_of_3 "${t_vals[0]}" "${t_vals[1]}" "${t_vals[2]}")
  if [[ "$bench" == matmul_* ]]; then
    MED_C=$(median_of_3 "${c_vals[0]}" "${c_vals[1]}" "${c_vals[2]}")
    MED_COMM=$(awk -v t="$MED_T" -v c="$MED_C" 'BEGIN{d=t-c; printf "%.6f", (d<0?0:d)}')
    echo "${bench},${p},median,${MED_T},${MED_C},${MED_COMM}" >> "$MED"
  else
    echo "${bench},${p},median,${MED_T},," >> "$MED"
  fi
}

for bench in matmul_2048 matmul_4096 pi sim; do
  for p in 1 2 3 4; do
    echo "[$(date -u +%H:%M:%S)] Running $bench on p=$p node(s)..."
    run_case "$bench" "$p"
  done
done
echo "DONE! Da luu ket qua o $CSV va $MED"
