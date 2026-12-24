# BÁO CÁO TIẾN ĐỘ TUẦN 3

**Môn học:** Điện toán Đám mây (Cloud Computing) — Đợt 2, HK1 2026–2027  
**Giảng viên hướng dẫn (GVHD):** Huỳnh Xuân Phụng  
**Nhóm chuyên đề:** Networking & Compute  
**Đề tài:** A High-Performance Computing Cluster (HPC mini) with MPI on EC2 and EFS  
**Repository GitHub:** <https://github.com/24110329-spec/DoAnCloud>  
**Tuần báo cáo:** Tuần 3 / 4 (Giai đoạn: Tích hợp, Bảo mật, Giám sát CloudWatch, Tự động hóa & Benchmark theo 1–4 node)

---

## 1. Thông tin sinh viên thực hiện (Nhóm 1 thành viên)

| Họ và tên | MSSV | Vai trò phụ trách | Số giờ Tuần 3 |
| :--- | :--- | :--- | :-: |
| `Trần Thanh Thảo` | `24110329` | Thực hiện toàn bộ: Rà soát bảo mật, tích hợp CloudWatch Dashboard/Alarms, hoàn thiện script tự động hóa & benchmark `1–4` node (`matmul 2048/4096`, `pi`, `sim`), vẽ đồ thị Speedup/Efficiency, đồng bộ S3, báo cáo & khai báo AI | `9.0h` |

---

## 2. Mục tiêu Tuần 3 (Theo góp ý GVHD sau Tuần 2 & Kế hoạch đã đề ra)

1. **Rà soát & siết bảo mật:** Xác nhận `LabInstanceProfile` gắn trên cả 4 EC2; kiểm tra Inbound Rules của `hpc-node-sg` (nội bộ self-reference, giới hạn SSH TCP `22`) và `hpc-efs-sg` (TCP `2049` chỉ từ `hpc-node-sg`); bổ sung `.gitignore` chặn key/artifact nhạy cảm.
2. **Tích hợp giám sát CloudWatch:** Xây dựng Dashboard `HPC-MPI` (CPU, StatusCheckFailed, NetworkIn/Out cho 4 node + EFS TotalIOBytes/ClientConnections) và cấu hình bộ Alarm cảnh báo/tự động stop khi rảnh.
3. **Nâng cấp benchmark & đo Speedup/Efficiency theo `1, 2, 3, 4` node:** Chạy `matmul` cỡ `N=2048` và `N=4096` với `OMP_NUM_THREADS=1` (kèm tắt đa luồng BLAS), bài toán `pi`, và bài toán mô phỏng Monte Carlo thứ 3 (`sim`); lặp 3 lần lấy trung vị; xuất biểu đồ `speedup.png` & `efficiency.png` và đồng bộ lên S3.
4. **Hoàn thiện tự động hóa & báo cáo:** Tự động hóa quy trình chạy/vẽ đồ thị/upload S3; bổ sung mục **Khai báo sử dụng AI** trực tiếp trong nội dung báo cáo; **Stop toàn bộ 4 EC2** ngay sau khi đo xong.

---

## 3. Kết quả thực hiện Tuần 3

### 3.1. Bảng tổng hợp trạng thái theo từng đầu mục

| Hạng mục Tuần 3 | Trạng thái | Kết quả thực tế ghi nhận |
| :--- | :---: | :--- |
| **1. Rà soát bảo mật (IAM/SG/`.gitignore`)** | **Hoàn thành** | Cả 4 EC2 (`c5.large`, `us-east-1a`, tổng 8 vCPU) gắn `LabInstanceProfile` và `hpc-node-sg` (`sg-095f924e49449806a`). `hpc-node-sg` chỉ mở `-1` tự tham chiếu chính SG và TCP `22` giới hạn CIDR; `hpc-efs-sg` (`sg-0e1fe0ce32d3894f8`) chỉ mở TCP `2049` từ `hpc-node-sg`. Đã gỡ rule SSH tạm (`13.220.15.211/32`) sau khi kiểm tra. |
| **2. CloudWatch Dashboard & Alarms** | **Hoàn thành** | Chạy [`week3/scripts/cloudwatch.sh`](week3/scripts/cloudwatch.sh) tạo Dashboard `HPC-MPI` và 8 Alarms (`4 × hpc-status-*` + `4 × hpc-idle-stop-*` với action `ec2:stop`). Ghi nhận trung thực giới hạn `ec2:MonitorInstances` (Detailed Monitoring) bị chính sách Learner Lab chặn nên dùng Basic Monitoring. |
| **3. Tự động hóa & đồng bộ S3** | **Hoàn thành** | Hoàn thiện [`week3/scripts/run-bench.sh`](week3/scripts/run-bench.sh), [`week3/scripts/sim_mpi.py`](week3/scripts/sim_mpi.py), [`week3/scripts/plot.py`](week3/scripts/plot.py), [`week3/scripts/upload_s3.py`](week3/scripts/upload_s3.py). Đã đồng bộ đủ 6 artifact lên `s3://hpc-mpi-460769032798-us-east-1-an/week3/`. |
| **4. Benchmark `1–4` node & đồ thị Speedup/Efficiency** | **Hoàn thành** | Chạy đủ 4 bài (`matmul_2048`, `matmul_4096`, `pi`, `sim`) × `p = 1, 2, 3, 4` node × 3 lần lặp (48 lượt đo), lấy trung vị; lưu log/CSV/đồ thị tại [`week3/results/`](week3/results/). |
| **5. Khai báo sử dụng AI trong báo cáo** | **Hoàn thành** | Đã bổ sung trực tiếp tại **Mục 7** của báo cáo này. |
| **6. Stop 4 EC2 sau buổi đo** | **Hoàn thành** | Cả 4 instance đã được chuyển sang `Stopping` ngay sau khi upload S3 và chụp minh chứng Dashboard. |

### 3.2. Chi tiết bảo mật (`check-security.sh`)
- **4 EC2 instances (`Project=HPC-MPI-Cluster`, `us-east-1a`, `c5.large`):**
  - `i-05a767d0d0f4518a0` (`hpc-head`, `10.0.1.110`)
  - `i-093e099a49fc28224` (`hpc-w1`, `10.0.5.128`)
  - `i-0c06a1f46ed159e00` (`hpc-w2`, `10.0.6.19`)
  - `i-0651c2cec678c1bf2` (`hpc-w3`, `10.0.9.52`)
  - Toàn bộ gắn `arn:aws:iam::460769032798:instance-profile/LabInstanceProfile` (không tạo thêm IAM User/Role).
- **Security Groups:**
  - `hpc-node-sg` (`sg-095f924e49449806a`): `IpProtocol: -1` tự tham chiếu chính `sg-095f924e49449806a`; TCP `22` chỉ mở cho CIDR chỉ định (đã thu hồi rule tạm `13.220.15.211/32` sau phiên test).
  - `hpc-efs-sg` (`sg-0e1fe0ce32d3894f8`): TCP `2049` (NFS) chỉ cho phép nguồn từ `sg-095f924e49449806a`.
- **Quản lý bí mật trên Git:** File `.gitignore` chặn `*.pem`, `*.ppk`, `venv-plot/`, `__pycache__/`, `*.pyc`; log `check-security-week3.out` và `cloudwatch-week3.out` đã ẩn Account ID/IP.

### 3.3. Chi tiết giám sát CloudWatch (`cloudwatch.sh`)
- **Dashboard `HPC-MPI`:** Hiển thị `CPUUtilization`, `StatusCheckFailed`, `NetworkIn`, `NetworkOut` cho từng node và `TotalIOBytes`, `ClientConnections` cho EFS `fs-0e4810091ecea9c1d`. Trong phiên chạy benchmark lúc `14:05–14:15 UTC` (24/12/2026), biểu đồ ghi nhận rõ đỉnh CPU tăng trên cả 4 node (cao nhất `38.27%` trên `hpc-head` và `19.73%`/`11.29%`/`5.48%` trên các worker) cùng lưu lượng mạng tăng vọt (`NetworkIn` lên tới `262.2 MB` trên `i-0c06a1f46ed159e00`, `126.8 MB` trên `i-0651c2cec678c1bf2`).
- **8 Alarms (đã xác nhận hoạt động thực tế):**
  - `hpc-status-<InstanceId>` (`StatusCheckFailed >= 1`, `period=60s`, `2` chu kỳ): cả 4 ở trạng thái `OK`.
  - `hpc-idle-stop-<InstanceId>` (`CPUUtilization < 5%`, `period=300s`, `3` chu kỳ, action `arn:aws:automate:us-east-1:ec2:stop`): đã chuyển sang `ALARM` khi cụm để rảnh (minh chứng ảnh `06`), xác nhận cơ chế cảnh báo hoạt động đúng.
- **Lưu ý môi trường Learner Lab:** `ec2:MonitorInstances` (Detailed Monitoring) bị SCP chặn → dùng Basic Monitoring (mỗi 5 phút/điểm dữ liệu).

---

## 4. Kết quả Benchmark 1–4 Node & Phân tích Hiệu năng

### 4.1. Cấu hình đo lường & sửa lỗi kỹ thuật trước khi chạy
- **Chế độ ánh xạ tiến trình:** `mpirun --hostfile /shared/hosts_p --map-by ppr:1:node -np <p>` (đúng **1 tiến trình MPI / 1 node**, đo khả năng mở rộng theo **số node `p = 1, 2, 3, 4`**).
- **Khóa đơn luồng BLAS:** Đặt `OMP_NUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`, `MKL_NUM_THREADS=1`, `NUMEXPR_NUM_THREADS=1` (cả ngoài môi trường và cờ `-x`).
- **Phương pháp thống kê:** Mỗi cấu hình chạy **3 lần lặp**, lấy **trung vị (median)** để loại nhiễu (lưu toàn bộ 48 lượt tại [`week3/results/results.csv`](week3/results/results.csv), log gốc tại [`week3/results/benchmark_week3.log`](week3/results/benchmark_week3.log)).
- **Cải tiến mã nguồn so với bản nháp:**
  - [`mpi/matmul_mpi.py`](mpi/matmul_mpi.py): Tách riêng thời gian tính toán `compute_s` (quanh phép nhân `local_A @ B`) và tổng thời gian `total_s` để tính `comm_s = total_s - compute_s`; in số thuần không dính chữ `s`.
  - [`mpi/pi_mpi.py`](mpi/pi_mpi.py): `N = 200,000,000` (tích phân điểm giữa), xuất `time=` số thuần.
  - [`week3/scripts/sim_mpi.py`](week3/scripts/sim_mpi.py): Mô phỏng Monte Carlo bước ngẫu nhiên 1D (`40,000,000` mẫu × `100` bước) dùng **chia batch (`200,000` mẫu/lượt) + kiểu `int8`** (thay vì cấp phát mảng `float64` nguyên khối gây OOM 32 GB trên `c5.large` 4 GiB RAM).
  - [`week3/scripts/run-bench.sh`](week3/scripts/run-bench.sh): Gọi đúng `python3 /shared/*.py`, tương thích `/shared/hosts_all` và `/shared/hostfile`, lọc dòng kết quả chuẩn bằng `grep`.

### 4.2. Kiểm chứng tính đúng đắn số học
- `matmul_2048`: `checksum = 512.053298` **trùng khớp tuyệt đối** trên mọi `p = 1, 2, 3, 4` (cả 12 lượt).
- `matmul_4096`: `checksum = 1016.717055` **trùng khớp tuyệt đối** trên mọi `p = 1, 2, 3, 4` (cả 12 lượt).
- `pi`: `3.141592653590` (chính xác 11 chữ số thập phân) trên cả `p = 1, 2, 3, 4`.
- `sim`: Xác suất `P(|X_100| ≤ 10)` hội tụ ổn định quanh **`0.7288`** (`0.728753`–`0.728810`) trên mọi `p`.

### 4.3. Bảng tổng hợp kết quả trung vị (`week3/results/summary.csv`)

| Bài toán | Số node (`p`) | `total_s` (s) | `compute_s` (s) | `comm_s` (s) | Tỷ lệ comm (%) | Speedup (`S = T₁/Tₚ`) | Efficiency (`E = S/p`) |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| `matmul_2048` | 1 | `0.265181` | `0.245674` | `0.019507` | 7.4% | `1.000x` | `100.0%` |
| `matmul_2048` | 2 | `0.239868` | `0.126844` | `0.113024` | 47.1% | `1.106x` | `55.3%` |
| `matmul_2048` | 3 | `0.212313` | `0.087793` | `0.124520` | 58.6% | `1.249x` | `41.6%` |
| `matmul_2048` | 4 | `0.291894` | `0.066532` | `0.225362` | 77.2% | `0.908x` | `22.7%` |
| `matmul_4096` | 1 | `1.915003` | `1.841647` | `0.073356` | 3.8% | `1.000x` | `100.0%` |
| `matmul_4096` | 2 | `1.405379` | `0.941237` | `0.464142` | 33.0% | `1.363x` | `68.1%` |
| `matmul_4096` | 3 | `1.150170` | `0.630000` | `0.520170` | 45.2% | `1.665x` | `55.5%` |
| `matmul_4096` | 4 | `1.399202` | `0.477976` | `0.921226` | 65.8% | `1.369x` | `34.2%` |
| `pi` | 1 | `17.052608` | — | — | — | `1.000x` | `100.0%` |
| `pi` | 2 | `8.526207` | — | — | — | `2.000x` | `100.0%` |
| `pi` | 3 | `5.706812` | — | — | — | `2.988x` | `99.6%` |
| `pi` | 4 | `4.327689` | — | — | — | `3.940x` | `98.5%` |
| `sim` | 1 | `9.779084` | — | — | — | `1.000x` | `100.0%` |
| `sim` | 2 | `4.985953` | — | — | — | `1.961x` | `98.1%` |
| `sim` | 3 | `3.329045` | — | — | — | `2.938x` | `97.9%` |
| `sim` | 4 | `2.511179` | — | — | — | `3.894x` | `97.4%` |

### 4.4. Biểu đồ Speedup & Parallel Efficiency theo số node

**Biểu đồ 1 — Speedup theo số node (`1–4` node):**  
![MPI Speedup vs Node Count](week3/results/speedup.png)

**Biểu đồ 2 — Hiệu suất song song (Efficiency) theo số node (`1–4` node):**  
![MPI Parallel Efficiency vs Node Count](week3/results/efficiency.png)

### 4.5. Phân tích & đối chiếu định luật Amdahl

1. **Nhóm Compute-bound / Embarrassingly Parallel (`pi`, `sim`) — tăng tốc gần tuyến tính:**
   - **`pi`:** Đạt Speedup **`3.940x`** trên 4 node (**Efficiency `98.5%`**). Theo định luật Amdahl $S(p) = 1 / ((1 - P) + P / p)$, suy ra phần song song hóa hiệu dụng **$P \approx 99.5\%$** (do mỗi tiến trình chỉ gọi duy nhất một lần `comm.reduce` 1 số thực ở cuối).
   - **`sim` (Monte Carlo random walk):** Đạt Speedup **`3.894x`** trên 4 node (**Efficiency `97.4%`**), tương ứng **$P \approx 99.1\%$**. Hiệu suất thấp hơn `pi` rất nhẹ do thêm chi phí sinh số ngẫu nhiên + cấp phát batch trên RAM.
   - *(Lưu ý: `pi` ở `p=2` đạt `2.00002x` / `100.001%` — chênh lệch `0.001%` nằm trong sai số đo thực tế.)*

2. **Nhóm Communication-bound (`matmul_2048`, `matmul_4096`) — nút thắt truyền thông khi `p` tăng:**
   - Phần **tính toán thuần (`compute_s`)** thực tế vẫn tăng tốc rất tốt:
     - `matmul_2048`: `0.2457s → 0.0665s` (tăng tốc tính toán **`3.69x`** ở `p=4`).
     - `matmul_4096`: `1.8416s → 0.4780s` (tăng tốc tính toán **`3.85x`** ở `p=4`).
   - Tuy nhiên, phần **truyền thông (`comm_s`)** tăng mạnh theo số node do `Bcast(B)` + `Scatterv(A)` + `Gatherv(C)` phải đẩy ma trận `float64` qua mạng nội bộ VPC (32 MiB/ma trận ở `N=2048`, **128 MiB/ma trận** ở `N=4096`) và thiếu Cluster Placement Group (SCP Learner Lab chặn):
     - Ở `matmul_2048`, `comm_s` chiếm **7.4% → 47.1% → 58.6% → 77.2%** tổng thời gian → đạt đỉnh ở **`p=3` (`1.249x`)**, sang `p=4` tụt xuống **`0.908x`**.
     - Ở `matmul_4096`, tăng kích thước bài toán giúp kéo đỉnh lên **`1.665x` tại `p=3`** (cải thiện rõ so với `N=1024` dưới `1x` ở Tuần 2 và `N=2048`), nhưng tại `p=4`, `comm_s = 0.921s` (**65.8%** tổng thời gian) vượt phần tiết kiệm được của `compute_s` nên Speedup quay về **`1.369x`**.
   - Ngoài ra, lượt `matmul_2048, p=2, run 1` có ngoại lệ `total=0.746942s` (`comm=0.617s`, do khởi tạo kết nối TCP/bộ đệm lần đầu sang worker), việc lấy **trung vị 3 lần** đã loại bỏ hoàn toàn nhiễu này (`0.239868s`).

---

## 5. Chi phí & Dọn dẹp tài nguyên

- **Trạng thái EC2 sau buổi đo 24/12/2026:** Toàn bộ **4 EC2 `c5.large`** đã được bấm Stop ngay sau khi upload S3 và chụp Dashboard (minh chứng ảnh `11`).
- **Chi phí AWS Learner Lab:**
  - Số liệu ghi nhận trước phiên đo 24/12: **`$3.8 / $50`**, thời gian tích lũy **`14:45:00`** (Account `4607-6903-2798`, `us-east-1`).
  - Phiên benchmark 24/12 chạy 4 node `c5.large` trong ~15 phút (ước tính đơn giá tham khảo `~0.085 USD/giờ/node` → **~`+$0.09`**). Sinh viên sẽ cập nhật ảnh số dư cuối cùng cùng báo cáo tổng kết Tuần 4.
- **Lưu trữ S3:** Đã lưu đủ 6 file kết quả (`benchmark_week3.log`, `results.csv`, `medians.csv`, `summary.csv`, `speedup.png`, `efficiency.png`) tại `s3://hpc-mpi-460769032798-us-east-1-an/week3/`.

---

## 6. Minh chứng (Screenshots AWS Console / CLI — `evidence/week3/`)

1. **Minh chứng 1 — 4 EC2 `running` gắn đủ `LabInstanceProfile` (`4607-6903-2798`, `us-east-1`):**  
   ![4 EC2 LabInstanceProfile](evidence/week3/01_ec2_4_nodes_lab_instance_profile.png)

2. **Minh chứng 2 — Inbound Rules của `hpc-node-sg` (`sg-095f924e49449806a`):**  
   ![hpc-node-sg Inbound Rules](evidence/week3/02_hpc_node_sg_inbound_rules.png)

3. **Minh chứng 3 — Inbound Rules của `hpc-efs-sg` (`sg-0e1fe0ce32d3894f8`):**  
   ![hpc-efs-sg Inbound Rules](evidence/week3/03_hpc_efs_sg_inbound_rules.png)

4. **Minh chứng 4 — Thực thi `cloudwatch.sh` (Basic Monitoring & cập nhật Dashboard `HPC-MPI`):**  
   ![CloudWatch Dashboard Updated](evidence/week3/04_cloudwatch_dashboard_updated.png)

5. **Minh chứng 5 — Cấu hình 8 CloudWatch Alarms (`Period`, `Threshold`, trạng thái `OK`):**  
   ![CloudWatch Alarms Config OK](evidence/week3/05_cloudwatch_alarms_config_ok.png)

6. **Minh chứng 6 — Xác nhận alarm `hpc-idle-stop-*` kích hoạt `ALARM` & thu hồi rule SSH tạm:**  
   ![CloudWatch Alarms Triggered and SG Cleanup](evidence/week3/06_cloudwatch_alarms_triggered_and_sg_cleanup.png)

7. **Minh chứng 7 — Hoàn tất chạy benchmark `1–4` node (`run-bench.sh` kết thúc `DONE!`):**  
   ![Benchmark Run Done](evidence/week3/07_benchmark_run_done.png)

8. **Minh chứng 8 — Tổng hợp `summary.csv`, vẽ đồ thị & upload 6 file lên S3:**  
   ![Benchmark Summary and S3 Upload](evidence/week3/08_benchmark_summary_and_s3_upload.png)

9. **Minh chứng 9 — Biểu đồ CloudWatch Dashboard `HPC-MPI` ghi nhận đỉnh CPU & Network khi benchmark:**  
   ![CloudWatch Dashboard Live Chart](evidence/week3/09_cloudwatch_dashboard_chart.png)

10. **Minh chứng 10 — 6 artifact Tuần 3 đã lưu trên S3 `week3/`:**  
    ![S3 Week 3 Artifacts](evidence/week3/10_s3_week3_artifacts.png)

11. **Minh chứng 11 — Stop toàn bộ 4 EC2 `c5.large` ngay sau khi hoàn tất đo đạc:**  
    ![EC2 Stopping After Week 3](evidence/week3/11_ec2_4_nodes_stopping_after_week3.png)

---

## 7. Khai báo sử dụng AI (AI Usage Disclosure)

Trong quá trình thực hiện đồ án (Tuần 1–3), sinh viên có sử dụng công cụ AI hỗ trợ (**Antigravity / Gemini**) ở các phần sau:

- **Cấu trúc báo cáo & trình bày:** Gợi ý bố cục báo cáo tiến độ theo từng tuần, bảng đối chiếu yêu cầu môn học và cách tổng hợp số liệu Speedup/Efficiency, đối chiếu định luật Amdahl từ file CSV thực đo.
- **Quy ước tổ chức & đặt tên minh chứng:** Đề xuất cấu trúc thư mục `evidence/week1..4/`, quy tắc đặt tên file ảnh theo thứ tự và lọc bỏ ảnh trùng/ảnh debug thừa.
- **Hướng dẫn cấu hình & xử lý sự cố SSH:** Hướng dẫn cấu hình `~/.ssh/config`, viết/rà soát `scripts/setup-ssh.sh`, cách xử lý cảnh báo `known_hosts` và lỗi `Permission denied (publickey)` (sử dụng EC2 Instance Connect).
- **Hỗ trợ rà soát & sửa lỗi script Tuần 3:** Rà soát và đề xuất sửa lỗi trong `check-security.sh`, `cloudwatch.sh`, `run-bench.sh` (đường dẫn `python3`, khóa `OPENBLAS_NUM_THREADS=1`, parse số thuần), `matmul_mpi.py` (tách `compute_s`/`total_s`), `sim_mpi.py` (chia batch `int8` tránh OOM trên `c5.large`), `plot.py`, `upload_s3.py`.

**Cam kết trung thực:** Toàn bộ tài nguyên AWS (`EC2`, `EFS`, `VPC`, `S3`, `CloudWatch`), mã lệnh thực thi, 48 lượt đo benchmark và 11 ảnh minh chứng đều do sinh viên **trực tiếp triển khai, chạy thật và kiểm chứng trên AWS Learner Lab** (Account `4607-6903-2798`, Region `us-east-1`). Sinh viên nắm rõ luồng hoạt động và có thể giải thích từng cấu hình, từng đoạn mã khi vấn đáp.

---

## 8. Nhật ký làm việc Tuần 3 (Weekly Worklog)

| Sinh viên (MSSV) | Vai trò | Công việc đã thực hiện | Kết quả / Đầu ra | Số giờ |
| :--- | :--- | :--- | :--- | :-: |
| `24110329` | Bảo mật & IAM | Rà soát `LabInstanceProfile`, `hpc-node-sg`, `hpc-efs-sg`, dọn rule SSH tạm, tạo `.gitignore`, xuất log bảo mật đã ẩn thông tin nhạy cảm. | `check-security.sh`, log + ảnh `01–03`, `06`. | `1.5h` |
| `24110329` | Giám sát CloudWatch | Tạo Dashboard `HPC-MPI` và 8 Alarms (`status` + `idle-stop`), kiểm chứng giới hạn Basic Monitoring trên Learner Lab và chụp biểu đồ lúc tải thực tế. | `cloudwatch.sh`, log + ảnh `04–06`, `09`. | `1.5h` |
| `24110329` | Tự động hóa & sửa lỗi | Hoàn thiện `run-bench.sh`, `matmul_mpi.py`, `pi_mpi.py`, `sim_mpi.py` (batch `int8`), `plot.py`, `upload_s3.py`; xử lý lỗi SSH/EC2 Instance Connect & môi trường `venv-plot`. | Bộ script chạy ổn định trên cụm 4 node. | `2.5h` |
| `24110329` | Benchmark & S3 | Chạy 48 lượt đo (`matmul 2048/4096`, `pi`, `sim` × `1–4` node), xuất `summary.csv`, đồ thị `speedup.png` / `efficiency.png`, đồng bộ S3 và Stop 4 EC2. | `week3/results/*`, S3 `week3/`, ảnh `07–11`. | `2.0h` |
| `24110329` | Báo cáo & GitHub | Lọc trùng/chuẩn hóa ảnh minh chứng `evidence/week3/`, phân tích số liệu + Amdahl, viết báo cáo Tuần 3 và mục Khai báo AI, commit & push GitHub. | `bao_cao_tien_do_tuan_3.md` & repo `DoAnCloud`. | `1.5h` |
| **Tổng cộng** | | | | **`9.0h`** |

---

## 9. Kế hoạch Tuần 4 (Tổng kết, Tối ưu chi phí, Dọn dẹp & Video Demo)

1. **Kiểm thử tổng thể & đối chiếu Phase 1:** Rà soát toàn bộ yêu cầu đề tài (sơ đồ kiến trúc, mã nguồn Git, log, ảnh minh chứng đủ Account ID/Region/thời gian từ Tuần 1–4).
2. **Tối ưu chi phí & dọn dẹp tài nguyên:** Đảm bảo không còn EC2 chạy ngầm; quyết định giữ/terminate EC2 và xóa EFS/tài nguyên phát sinh phí sau khi hoàn thành demo; chụp ảnh số dư chi phí cuối đợt (`$X / $50`).
3. **Báo cáo tổng kết & định hướng nghiên cứu:** Hoàn thiện báo cáo cuối đợt (Phase 1), bổ sung lộ trình Phase 2 (Slurm scheduler), Phase 3 (so sánh AWS Batch) và câu hỏi nghiên cứu định luật Amdahl / Gustafson.
4. **Quay Video Demo (≤ 10 phút):** Trình bày kiến trúc, demo cụm EC2/EFS/MPI, CloudWatch Dashboard & kết quả benchmark/biểu đồ.
