import sys
from mpi4py import MPI
import numpy as np


def main():
    comm = MPI.COMM_WORLD
    rank = comm.Get_rank()
    size = comm.Get_size()
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 2048

    if rank == 0:
        rng = np.random.default_rng(42)
        A = rng.random((n, n), dtype=np.float64)
        B = rng.random((n, n), dtype=np.float64)
    else:
        A = None
        B = np.empty((n, n), dtype=np.float64)

    comm.Barrier()
    t0 = MPI.Wtime()
    comm.Bcast(B, root=0)

    base_rows = n // size
    rem = n % size
    counts = [(base_rows + (1 if r < rem else 0)) * n for r in range(size)]
    displs = [sum(counts[:r]) for r in range(size)]
    local_rows = counts[rank] // n
    local_A = np.empty((local_rows, n), dtype=np.float64)

    sendbuf = A.ravel() if rank == 0 else None
    comm.Scatterv([sendbuf, counts, displs, MPI.DOUBLE], local_A, root=0)

    comm.Barrier()
    tc0 = MPI.Wtime()
    local_C = local_A @ B
    comm.Barrier()
    tc1 = MPI.Wtime()

    recvbuf = np.empty(n * n, dtype=np.float64) if rank == 0 else None
    comm.Gatherv(local_C.ravel(), [recvbuf, counts, displs, MPI.DOUBLE], root=0)

    comm.Barrier()
    total = MPI.Wtime() - t0
    compute = tc1 - tc0

    if rank == 0:
        C = recvbuf.reshape((n, n))
        print(f"p={size} N={n} checksum={C[0,0]:.6f} total={total:.6f} compute={compute:.6f}")


if __name__ == "__main__":
    main()
