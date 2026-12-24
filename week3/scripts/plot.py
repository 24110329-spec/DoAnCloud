import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("/shared/bench_results/medians.csv")
df["p"] = df["p"].astype(int)
df["total_s"] = df["total_s"].astype(float)
df = df.sort_values(["bench", "p"])

t1_map = df[df["p"] == 1].set_index("bench")["total_s"].to_dict()
df["speedup"] = df.apply(lambda r: t1_map[r["bench"]] / r["total_s"], axis=1)
df["efficiency"] = df["speedup"] / df["p"]
df.to_csv("/shared/bench_results/summary.csv", index=False)

plt.figure(figsize=(8, 5))
for bench, g in df.groupby("bench"):
    g = g.sort_values("p")
    plt.plot(g["p"], g["speedup"], marker="o", label=bench)
plt.plot([1, 2, 3, 4], [1, 2, 3, 4], "--", color="gray", label="Ideal")
plt.xlabel("So node (p)")
plt.ylabel("Speedup (S = T1 / Tp)")
plt.title("MPI Speedup vs Node Count")
plt.xticks([1, 2, 3, 4])
plt.legend()
plt.grid(True, linestyle=":", alpha=0.6)
plt.tight_layout()
plt.savefig("/shared/bench_results/speedup.png", dpi=150)
plt.close()

plt.figure(figsize=(8, 5))
for bench, g in df.groupby("bench"):
    g = g.sort_values("p")
    plt.plot(g["p"], g["efficiency"], marker="s", label=bench)
plt.xlabel("So node (p)")
plt.ylabel("Efficiency (E = S / p)")
plt.title("MPI Parallel Efficiency vs Node Count")
plt.xticks([1, 2, 3, 4])
plt.ylim(0, 1.15)
plt.legend()
plt.grid(True, linestyle=":", alpha=0.6)
plt.tight_layout()
plt.savefig("/shared/bench_results/efficiency.png", dpi=150)
plt.close()
print("DONE! Da tao summary.csv, speedup.png, efficiency.png")
