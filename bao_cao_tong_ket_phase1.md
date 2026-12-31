# BÁO CÁO TỔNG KẾT PHASE 1 — ĐỀ TÀI HPC MINI CLUSTER VỚI MPI TRÊN EC2 & EFS

- **Môn học:** Điện toán Đám mây (Cloud Computing) — Đợt 2, HK1 2026–2027
- **Giảng viên hướng dẫn (GVHD):** ThS. Huỳnh Xuân Phụng
- **Nhóm chuyên đề:** Networking & Compute
- **Sinh viên thực hiện:** Trần Thanh Thảo — MSSV: `24110329` *(Nhóm 1 thành viên; MSSV `24110338` ở trạng thái REJECTED trên hệ thống)*
- **Repository GitHub:** https://github.com/24110329-spec/DoAnCloud
- **Video Demo (≤ 10 phút):** https://drive.google.com/drive/folders/1EmjlIB3nZjgiMGPyt3SjIoGGK0HpS0Za

---

## 1. Tổng quan mục tiêu & Ràng buộc triển khai (Phase 1)

Đề tài xây dựng một cụm **HPC mini** hoạt động thực tế trên **AWS Learner Lab** (`Account ID: 4607-6903-2798`, `Region: us-east-1`), đáp ứng đầy đủ ràng buộc môn học:
- **Compute:** 4 EC2 `c5.large` (2 vCPU, 4 GiB RAM/node → tổng **8 vCPU**, đúng mức trần yêu cầu).
- **Storage:** Amazon EFS (`/shared`) dùng chung mã nguồn, `hostfile` và kết quả giữa 4 node; Amazon S3 (`hpc-mpi-460769032798-us-east-1-an`) lưu trữ artifact lâu dài.
- **IAM & Bảo mật:** Chỉ sử dụng `LabInstanceProfile` / `LabRole` có sẵn, không tạo IAM User/Role mới; Security Group tách biệt (`hpc-node-sg` tự tham chiếu nội bộ, giới hạn SSH TCP 22; `hpc-efs-sg` chỉ mở TCP 2049 từ `hpc-node-sg`).
- **Giám sát & Tối ưu chi phí:** CloudWatch Dashboard `HPC-MPI`, 8 Alarms (4 `hpc-status-*` + 4 `hpc-idle-stop-*` tự động stop khi CPU < 5% trong 15 phút), và dừng/dọn tài nguyên ngay sau mỗi phiên thực nghiệm.

---

## 2. Kiến trúc hệ thống & Quy trình tự động hóa

![Sơ đồ kiến trúc cụm HPC mini](assets/so-do-kien-truc.png)

1. **Thiết lập node (`scripts/setup-node.sh`, `scripts/setup-ssh.sh`):** Cài đặt OpenMPI, `mpi4py`, `numpy`; mount EFS vào `/shared`; tự động sinh khóa Ed25519 dùng chung, cập nhật `authorized_keys`, `known_hosts` và `/shared/hostfile`.
2. **Kiểm tra bảo mật & Giám sát (`week3/scripts/check-security.sh`, `week3/scripts/cloudwatch.sh`):** Rà soát IAM/SG, gỡ rule SSH tạm; tạo Dashboard `HPC-MPI` (CPU, StatusCheckFailed, NetworkIn/Out, EFS TotalIOBytes/ClientConnections) và 8 Alarms.
3. **Thực thi Benchmark & Báo cáo (`week3/scripts/run-bench.sh`, `plot.py`, `upload_s3.py`):** Khóa đơn luồng BLAS (`OMP_NUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`, `MKL_NUM_THREADS=1`, `NUMEXPR_NUM_THREADS=1`), ánh xạ 1 tiến trình MPI/node (`--map-by ppr:1:node`), chạy 3 lần lặp lấy trung vị, vẽ đồ thị và đồng bộ lên S3.

---

## 3. Kết quả thực nghiệm & Phân tích hiệu năng

### 3.1. Bảng kết quả trung vị (48 lượt đo trên `p = 1, 2, 3, 4` node)

| Bài toán | `p` | `total_s` (s) | `compute_s` (s) | `comm_s` (s) | Tỷ lệ `comm` | Speedup ($S = T_1/T_p$) | Efficiency ($E = S/p$) |
| --- | :---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `matmul_2048` | 1 | 0.265181 | 0.245674 | 0.019507 | 7.4% | 1.000x | 100.0% |
| `matmul_2048` | 2 | 0.239868 | 0.126844 | 0.113024 | 47.1% | 1.106x | 55.3% |
| `matmul_2048` | 3 | 0.212313 | 0.087793 | 0.124520 | 58.6% | **1.249x** | 41.6% |
| `matmul_2048` | 4 | 0.291894 | 0.066532 | 0.225362 | 77.2% | 0.908x | 22.7% |
| `matmul_4096` | 1 | 1.915003 | 1.841647 | 0.073356 | 3.8% | 1.000x | 100.0% |
| `matmul_4096` | 2 | 1.405379 | 0.941237 | 0.464142 | 33.0% | 1.363x | 68.1% |
| `matmul_4096` | 3 | 1.150170 | 0.630000 | 0.520170 | 45.2% | **1.665x** | 55.5% |
| `matmul_4096` | 4 | 1.399202 | 0.477976 | 0.921226 | 65.8% | 1.369x | 34.2% |
| `pi` | 1 | 17.052608 | — | — | — | 1.000x | 100.0% |
| `pi` | 2 | 8.526207 | — | — | — | 2.000x | 100.0% |
| `pi` | 3 | 5.706812 | — | — | — | 2.988x | 99.6% |
| `pi` | 4 | 4.327689 | — | — | — | **3.940x** | **98.5%** |
| `sim` | 1 | 9.779084 | — | — | — | 1.000x | 100.0% |
| `sim` | 2 | 4.985953 | — | — | — | 1.961x | 98.1% |
| `sim` | 3 | 3.329045 | — | — | — | 2.938x | 97.9% |
| `sim` | 4 | 2.511179 | — | — | — | **3.894x** | **97.4%** |

### 3.2. Kiểm thử bổ sung Tuần 4 (E2E & Băng thông EFS)
- **Kiểm thử E2E `pi_mpi.py` (`N = 200,000,000`, 4 node):** `pi = 3.141592653590`, thời gian `4.346936s` (và `4.541263s` trong phiên demo), khớp sát với trung vị Tuần 3 (`4.327689s`).
- **Đo băng thông EFS `/shared` (`dd`, `conv=fdatasync`):** Tốc độ ghi đạt **`109–113 MB/s`**, tốc độ đọc (file 512 MiB) đạt **`192 MB/s`**.
- **Xác minh cơ chế Auto-Stop:** Trong phiên Tuần 4, 3 alarm `hpc-idle-stop-*` của worker thực sự chuyển `In alarm` và tự động dừng instance khi rảnh quá 15 phút.

### 3.3. Nhận xét hiệu năng
- **Nhóm Compute-bound (`pi`, `sim`):** Ít trao đổi dữ liệu qua mạng nên đạt Speedup gần tuyến tính (**3.940x** và **3.894x** trên 4 node), tương ứng phần song song hóa theo định luật Amdahl $P \approx 99.5\%$ (`pi`) và $P \approx 99.1\%$ (`sim`).
- **Nhóm Communication-bound (`matmul_2048`, `matmul_4096`):** Phần tính toán thuần (`compute_s`) vẫn tăng tốc tốt (`3.69x` ở `2048` và `3.85x` ở `4096` khi `p=4`), nhưng truyền thông tập thể (`Bcast`, `Scatterv`, `Gatherv`) qua mạng VPC không có **Cluster Placement Group** (bị SCP Learner Lab chặn) khiến `comm_s` chiếm tới `65.8%–77.2%` ở `p=4`, làm Speedup đạt đỉnh tại `p=3` rồi giảm ở `p=4`.

---

## 4. Tổng kết chi phí & Dọn dẹp tài nguyên

- **Tổng chi phí thực tế cuối đợt trên AWS Learner Lab:** **`$6.5 / $50`** (sử dụng 13% ngân sách được cấp cho toàn bộ 4 tuần).
- **Trạng thái tài nguyên sau Tuần 4:** Toàn bộ 4 EC2 `c5.large` đã được chuyển sang **`Stopped`** ngay sau khi hoàn tất quay Video Demo (không phát sinh chi phí compute; sẵn sàng khởi động lại nếu cần demo trực tiếp khi bảo vệ hội đồng ngày 12/01/2027, sau đó sẽ `Terminate` và xóa EFS hoàn toàn).

---

## 5. Lộ trình phát triển thành Đề tài Chuyên đề Lớn (Path to a Large-Scale Special Topic)

- **Tên đề tài mở rộng:** *An on-demand HPC platform for scientific research* (Nền tảng HPC theo yêu cầu phục vụ nghiên cứu khoa học).
- **Phase 2 — Tích hợp Slurm Scheduler & Cấp phát node tự động:**
  - Cài đặt **Slurm** (`slurmctld` trên head node, `slurmd` trên worker nodes) thay thế việc quản lý thủ công bằng `hostfile`.
  - Xây dựng cơ chế tự động start/stop (hoặc cấp phát theo hàng đợi job) các worker EC2 qua AWS CLI/Lambda dựa trên `LabRole`, giữ nguyên toàn bộ ràng buộc Learner Lab (`us-east-1`/`us-west-2`, EC2 `nano`–`large`, ≤ 9 instance, ≤ 32 vCPU) và tái sử dụng bộ script `setup-node.sh` / `setup-ssh.sh` từ Phase 1.
- **Phase 3 — So sánh với AWS Batch trên bài toán thực tế:**
  - Triển khai cùng tập bài toán khoa học (Monte Carlo, nhân ma trận lớn, mô phỏng tham số) trên **cụm EC2 + EFS + Slurm** (Phase 2) và **AWS Batch** (hoặc container hóa bài toán chạy trên ECS/Batch nếu được phép trong phạm vi dịch vụ).
  - So sánh theo các tiêu chí: thời gian khởi động (cold start), thông lượng (throughput), chi phí trên mỗi job (`$/job`), và độ phức tạp vận hành.
- **Hướng nghiên cứu (Research) — Định luật Amdahl & Định luật Gustafson trên hạ tầng Cloud:**
  - **Câu hỏi nghiên cứu:** *Khi mở rộng đồng thời kích thước bài toán theo số node trên hạ tầng cloud có độ trễ mạng biến thiên (không có Cluster Placement Group), mô hình Scaled Speedup của định luật Gustafson khắc phục giới hạn truyền thông của định luật Amdahl đến mức nào?*
  - **Phương pháp thực nghiệm:** Đo đồng thời **Fixed-size Speedup (Amdahl)** với kích thước cố định $N$ và **Scaled Speedup (Gustafson)** với khối lượng công việc tăng tuyến tính theo số node $p$ ($W(p) = p \cdot W_1$) trên `p = 1..8` node (tối đa 16–32 vCPU trong hạn mức Learner Lab), đối chiếu mô hình lý thuyết với số đo thực tế trên AWS.
