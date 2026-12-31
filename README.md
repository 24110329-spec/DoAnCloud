# A High-Performance Computing Cluster (HPC mini) with MPI on EC2 and EFS

- **Môn học:** Điện toán Đám mây (Cloud Computing) — Đợt 2, HK1 2026–2027
- **Trường:** Đại học Sư phạm Kỹ thuật TP.HCM (HCMUTE)
- **Giảng viên hướng dẫn (GVHD):** ThS. Huỳnh Xuân Phụng
- **Nhóm chuyên đề:** Networking & Compute
- **Sinh viên thực hiện:** Trần Thanh Thảo — MSSV: `24110329` *(Nhóm 1 thành viên; MSSV `24110338` đã bị từ chối trên hệ thống quản lý đề tài)*
- **Video Demo (≤ 10 phút):** https://drive.google.com/drive/folders/1EmjlIB3nZjgiMGPyt3SjIoGGK0HpS0Za

---

## 1. Mục tiêu & Kiến trúc hệ thống

Xây dựng cụm tính toán hiệu năng cao quy mô nhỏ (**HPC mini**) trên AWS Learner Lab gồm **4 EC2 `c5.large`** (tổng **8 vCPU**, trần cho phép của đề tài) dùng chung hệ thống tệp phân tán **Amazon EFS** (`/shared`), chạy các bài toán song song bằng **OpenMPI + `mpi4py`** và đo đạc **Speedup / Parallel Efficiency** theo số node `p = 1, 2, 3, 4`.

![Sơ đồ kiến trúc cụm HPC mini](assets/so-do-kien-truc.png)

### Thành phần hạ tầng chính (`us-east-1`, Account `4607-6903-2798`)
- **Compute:** 4 × EC2 `c5.large` (`us-east-1a`), gắn `LabInstanceProfile` và tag `Project=HPC-MPI-Cluster`.
- **Storage:** Amazon EFS (`fs-0e4810091ecea9c1d`) mount chung tại `/shared` + S3 Bucket (`hpc-mpi-460769032798-us-east-1-an`) lưu kết quả benchmark.
- **Networking & Security:** VPC riêng, `hpc-node-sg` (self-reference `-1` nội bộ cụm, giới hạn SSH TCP 22), `hpc-efs-sg` (chỉ mở TCP 2049 từ `hpc-node-sg`).
- **Monitoring:** CloudWatch Dashboard `HPC-MPI` + 8 Alarms (`hpc-status-*` và `hpc-idle-stop-*` tự động `ec2:stop` khi CPU < 5% trong 15 phút).

---

## 2. Cấu trúc thư mục

```text
DoAnCloud/
├── assets/
│   └── so-do-kien-truc.png         # Sơ đồ kiến trúc cụm HPC mini
├── mpi/
│   ├── matmul_mpi.py               # Nhân ma trận phân tán (tách compute_s / total_s)
│   └── pi_mpi.py                   # Tính π bằng tích phân điểm giữa (N = 200,000,000)
├── scripts/
│   ├── setup-node.sh               # Cài đặt OpenMPI, mpi4py, mount EFS
│   └── setup-ssh.sh                # Cấu hình SSH không mật khẩu & hostfile
├── week3/
│   ├── scripts/
│   │   ├── check-security.sh       # Kiểm tra IAM, SG và rule SSH
│   │   ├── cloudwatch.sh           # Tạo Dashboard HPC-MPI & 8 Alarms
│   │   ├── run-bench.sh            # Benchmark 1–4 node (3 lần lặp, khóa đơn luồng BLAS)
│   │   ├── sim_mpi.py              # Mô phỏng Monte Carlo bước ngẫu nhiên 1D (batch int8)
│   │   ├── plot.py                 # Vẽ speedup.png & efficiency.png
│   │   └── upload_s3.py            # Đồng bộ kết quả lên S3
│   ├── results/                    # results.csv, medians.csv, summary.csv, *.png, log
│   └── logs/                       # Log bảo mật & CloudWatch (đã ẩn thông tin nhạy cảm)
├── evidence/
│   ├── week1/ ... week4/           # Ảnh minh chứng AWS Console / CLI theo từng tuần
├── bao_cao_tien_do_tuan_1.md
├── bao_cao_tien_do_tuan_2.md
├── bao_cao_tien_do_tuan_3.md
├── bao_cao_tien_do_tuan_4.md
└── bao_cao_tong_ket_phase1.md      # Báo cáo tổng kết Phase 1 & lộ trình Phase 2–3
```

---

## 3. Tóm tắt kết quả Benchmark (1–4 node, trung vị 3 lần chạy)

| Bài toán | Nhóm đặc trưng | Speedup tốt nhất | Efficiency tương ứng | Ghi chú |
| --- | --- | --- | --- | --- |
| `pi` (`N = 2e8`) | Compute-bound | **3.940x** (`p=4`) | **98.5%** | Gần tuyến tính, Amdahl $P \approx 99.5\%$ |
| `sim` (`4e7` mẫu × 100 bước) | Compute-bound | **3.894x** (`p=4`) | **97.4%** | Gần tuyến tính, Amdahl $P \approx 99.1\%$ |
| `matmul_4096` | Communication-bound | **1.665x** (`p=3`) | **55.5%** | `p=4` giảm còn `1.369x` do `comm_s` chiếm 65.8% |
| `matmul_2048` | Communication-bound | **1.249x** (`p=3`) | **41.6%** | `p=4` giảm còn `0.908x` do `comm_s` chiếm 77.2% |

| Speedup theo số node | Parallel Efficiency theo số node |
| :---: | :---: |
| ![Speedup](week3/results/speedup.png) | ![Efficiency](week3/results/efficiency.png) |

---

## 4. Hướng dẫn chạy nhanh trên cụm

```bash
# Trên hpc-head (sau khi mount /shared và cấu hình SSH bằng scripts/setup-ssh.sh)
bash week3/scripts/check-security.sh
bash week3/scripts/cloudwatch.sh
bash week3/scripts/run-bench.sh
python3 week3/scripts/plot.py
python3 week3/scripts/upload_s3.py
```

---

## 5. Tài liệu & Báo cáo

- **Báo cáo tổng kết Phase 1 & Định hướng nghiên cứu:** [bao_cao_tong_ket_phase1.md](bao_cao_tong_ket_phase1.md)
- **Báo cáo tiến độ hàng tuần:** [Tuần 1](bao_cao_tien_do_tuan_1.md) · [Tuần 2](bao_cao_tien_do_tuan_2.md) · [Tuần 3](bao_cao_tien_do_tuan_3.md) · [Tuần 4](bao_cao_tien_do_tuan_4.md)
- **Chi phí cuối đợt (AWS Learner Lab):** **`$6.5 / $50`** (tính đến 31/12/2026 sau khi hoàn tất kiểm thử & quay demo).
