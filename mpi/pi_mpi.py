import sys
from mpi4py import MPI


def main():
    comm = MPI.COMM_WORLD
    rank = comm.Get_rank()
    size = comm.Get_size()
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 200_000_000

    comm.Barrier()
    t0 = MPI.Wtime()
    h = 1.0 / n
    local_sum = 0.0
    for i in range(rank, n, size):
        x = h * (i + 0.5)
        local_sum += 4.0 / (1.0 + x * x)
    global_sum = comm.reduce(local_sum, op=MPI.SUM, root=0)
    comm.Barrier()
    elapsed = MPI.Wtime() - t0

    if rank == 0:
        print(f"p={size} N={n} pi={global_sum * h:.12f} time={elapsed:.6f}")


if __name__ == "__main__":
    main()
