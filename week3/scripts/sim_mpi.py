import time
import numpy as np
from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

total_samples = 40_000_000
steps = 100
local_samples = total_samples // size + (1 if rank < (total_samples % size) else 0)

comm.Barrier()
t0 = time.perf_counter()

rng = np.random.default_rng(12345 + rank)
increments = rng.choice([-1.0, 1.0], size=(local_samples, steps))
final_pos = increments.sum(axis=1)
local_hits = int(np.count_nonzero(np.abs(final_pos) <= np.sqrt(steps)))

total_hits = comm.reduce(local_hits, op=MPI.SUM, root=0)
comm.Barrier()
t1 = time.perf_counter()

if rank == 0:
    prob = total_hits / total_samples
    print(f"np={size},samples={total_samples},prob={prob:.6f},time={t1 - t0:.6f}")
