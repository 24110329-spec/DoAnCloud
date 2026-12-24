import time
import numpy as np
from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

total_samples = 40_000_000
steps = 100
batch_size = 200_000
local_samples = total_samples // size + (1 if rank < (total_samples % size) else 0)
threshold = np.sqrt(steps)

comm.Barrier()
t0 = time.perf_counter()

rng = np.random.default_rng(12345 + rank)
local_hits = 0
remaining = local_samples
while remaining > 0:
    bs = min(batch_size, remaining)
    bits = rng.integers(0, 2, size=(bs, steps), dtype=np.int8)
    ones = bits.sum(axis=1, dtype=np.int32)
    final_pos = 2 * ones - steps
    local_hits += int(np.count_nonzero(np.abs(final_pos) <= threshold))
    remaining -= bs

total_hits = comm.reduce(local_hits, op=MPI.SUM, root=0)
comm.Barrier()
t1 = time.perf_counter()

if rank == 0:
    print(f"np={size} samples={total_samples} prob={total_hits / total_samples:.6f} time={t1 - t0:.6f}")
