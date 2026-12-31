# BÁO CÁO TIẾN ĐỘ TUẦN 4

- **Môn học:** Điện toán Đám mây (Cloud Computing) — Đợt 2, HK1 2026–2027
- **Giảng viên hướng dẫn (GVHD):** ThS. Huỳnh Xuân Phụng
- **Nhóm chuyên đề:** Networking & Compute
- **Đề tài:** A High-Performance Computing Cluster (HPC mini) with MPI on EC2 and EFS
- **Repository GitHub:** https://github.com/24110329-spec/DoAnCloud
- **Tuần báo cáo:** Tuần 4 / 4 (Giai đoạn: Kiểm thử tổng thể, Tối ưu chi phí, Dọn dẹp tài nguyên, Báo cáo tổng kết & Video Demo)

---

## 1. Thông tin sinh viên thực hiện (Nhóm 1 thành viên)

| Họ và tên | MSSV | Vai trò phụ trách | Số giờ Tuần 4 |
| --- | --- | --- | :---: |
| Trần Thanh Thảo | `24110329` | Thực hiện toàn bộ: Kiểm thử tổng thể E2E, đo băng thông EFS, quay Video Demo (≤ 10 phút), dừng/dọn tài nguyên & đối soát chi phí cuối đợt, viết `README.md`, báo cáo tổng kết Phase 1 & định hướng Phase 2–3 | **8.5h** |

*(Ghi chú: Thành viên `24110338` ở trạng thái REJECTED trên hệ thống; toàn bộ đề tài do sinh viên `24110329` thực hiện.)*

---

## 2. Mục tiêu Tuần 4 (Theo góp ý GVHD sau Tuần 3 & Kế hoạch mục 9)

1. **Kiểm thử tổng thể (End-to-End):** Khởi động lại cụm 4 EC2 `c5.large`, xác minh mount EFS `/shared`, chạy kiểm tra lại bài toán MPI (`pi`, `sim`) và đo băng thông EFS.
2. **Quay Video Demo (≤ 10 phút):** Trình bày sơ đồ kiến trúc, hạ tầng AWS Console, chạy demo MPI 1–4 node qua EC2 Instance Connect, CloudWatch Dashboard/Alarms, đồ thị Speedup/Efficiency và thao tác dừng cụm.
3. **Tối ưu chi phí & Dọn dẹp tài nguyên:** Dừng toàn bộ 4 EC2 ngay sau khi quay xong demo, kiểm tra CloudWatch/EFS/S3 và chụp **ảnh số dư AWS Learner Lab cuối đợt**.
4. **Hoàn thiện báo cáo tổng kết & GitHub:** Bổ sung `README.md`, `bao_cao_tong_ket_phase1.md` (gồm lộ trình Phase 2 Slurm, Phase 3 AWS Batch và nghiên cứu Amdahl/Gustafson), `bao_cao_tien_do_tuan_4.md`, rải commit hợp lý và nộp minh chứng vào `evidence/week4/`.

---

## 3. Kết quả thực hiện Tuần 4

| Hạng mục Tuần 4 | Trạng thái | Kết quả thực tế ghi nhận |
| --- | :---: | --- |
| 1. Kiểm thử tổng thể E2E & đo EFS | Hoàn thành | Khởi động lại 4 EC2 `c5.large` (`us-east-1a`), `/shared` mount ổn định; chạy `pi_mpi.py` 4 node đạt `3.141592653590` trong `4.346936s` (khớp Tuần 3 `4.327689s`); đo băng thông EFS (`dd conv=fdatasync`) đạt `109–113 MB/s` ghi và `192 MB/s` đọc (512 MiB). |
| 2. Kiểm chứng CloudWatch Alarms thực tế | Hoàn thành | Ghi nhận thực tế 3 alarm `hpc-idle-stop-*` của worker chuyển `In alarm` lúc `2026-12-31 13:... UTC` và tự động dừng instance khi rảnh quá 15 phút; sau khi start lại, cả 4 node chạy thông suốt `pi` (`18.11s` → `4.54s`, ~3.99x) và `sim` (`2.72s`). |
| 3. Quay Video Demo (≤ 10 phút) | Hoàn thành | Hoàn tất quay video demo đầy đủ kiến trúc, AWS Console, chạy MPI 1–4 node, CloudWatch và thao tác dừng cụm. Link video: https://drive.google.com/drive/folders/1EmjlIB3nZjgiMGPyt3SjIoGGK0HpS0Za |
| 4. Dừng tài nguyên & Chụp số dư cuối đợt | Hoàn thành | Chuyển cả 4 EC2 sang `Stopped` ngay sau khi quay demo; chụp ảnh số dư cuối đợt **`Used $6.5 of $50`**. |
| 5. Tài liệu tổng kết & GitHub | Hoàn thành | Tạo `README.md`, `bao_cao_tong_ket_phase1.md` (đủ Phase 2/3 & Amdahl/Gustafson), `bao_cao_tien_do_tuan_4.md` và 5 ảnh minh chứng tại `evidence/week4/`. |

---

## 4. Chi phí cuối đợt & Dọn dẹp tài nguyên

- **Số dư trước Tuần 4 (ghi nhận Tuần 3):** `$3.8 / $50`
- **Số dư cuối đợt (ảnh `evidence/week4/05_learner_lab_final_balance.png`):** **`Used $6.5 of $50`** (còn lại `$43.5`, chỉ tiêu thụ **13%** ngân sách).
- **Trạng thái tài nguyên sau Tuần 4:**
  - **EC2 (`us-east-1a`):** Toàn bộ 4 instance (`i-05a767d0d0f4518a0`, `i-093e099a49fc28224`, `i-0c06a1f46ed159e00`, `i-0651c2cec678c1bf2`) đã ở trạng thái `Stopped` (`Stopping` → `Stopped`), không phát sinh phí compute. Tạm giữ ở trạng thái `Stopped` để sẵn sàng khởi động lại nếu hội đồng ngày 12/01/2027 yêu cầu kiểm tra trực tiếp, sau đó sẽ `Terminate` và xóa EFS hoàn toàn.
  - **S3 (`hpc-mpi-460769032798-us-east-1-an`):** Lưu giữ 6 artifact kết quả Tuần 3 tại `week3/`.

---

## 5. Minh chứng Tuần 4 (`evidence/week4/`)

1. `01_e2e_pi_and_efs_bandwidth.png` — Kiểm thử E2E `pi_mpi.py` 4 node (`4.346936s`) và đo băng thông EFS `/shared` (`109–113 MB/s` ghi, `192 MB/s` đọc).
2. `02_cloudwatch_dashboard_week4.png` — CloudWatch Dashboard `HPC-MPI` cập nhật trong phiên kiểm thử Tuần 4.
3. `03_cloudwatch_alarms_idle_stop_triggered.png` — 8 CloudWatch Alarms, xác nhận `hpc-idle-stop-*` kích hoạt `In alarm` thực tế.
4. `04_ec2_4_nodes_stopped_after_demo.png` — Dừng toàn bộ 4 EC2 `c5.large` ngay sau khi hoàn tất quay Video Demo.
5. `05_learner_lab_final_balance.png` — Số dư AWS Academy Learner Lab cuối đợt (`Used $6.5 of $50`).

---

## 6. Khai báo sử dụng AI (AI Usage Disclosure)

Trong Tuần 4, sinh viên có sử dụng công cụ AI hỗ trợ (**Antigravity / Gemini**) ở các nội dung sau:
- **Lập kế hoạch & kịch bản quay Video Demo:** Đề xuất thứ tự thực hiện Tuần 4 (kiểm thử & quay demo trước khi dọn tài nguyên) và kịch bản quay video không thuyết minh (≤ 10 phút) với các câu lệnh minh họa rõ ràng trên terminal.
- **Chẩn đoán sự cố khi chạy lại cụm:** Giải thích nguyên nhân lỗi `ssh: No route to host` là do CloudWatch Alarm `hpc-idle-stop-*` tự động dừng 3 worker sau 15 phút rảnh và hướng dẫn khởi động lại.
- **Tổng hợp cấu trúc tài liệu:** Gợi ý bố cục `README.md`, `bao_cao_tong_ket_phase1.md` (mục lộ trình Phase 2 Slurm, Phase 3 AWS Batch và nghiên cứu Amdahl/Gustafson) và `bao_cao_tien_do_tuan_4.md`.

**Cam kết trung thực:** Sinh viên trực tiếp thao tác khởi động/dừng cụm trên AWS Learner Lab (`4607-6903-2798`), chạy kiểm thử E2E, đo băng thông EFS, quay Video Demo, chụp toàn bộ 5 ảnh minh chứng và tự kiểm tra lại toàn bộ số liệu trong báo cáo.

---

## 7. Nhật ký làm việc Tuần 4 (Weekly Worklog)

| Sinh viên (MSSV) | Vai trò | Công việc đã thực hiện | Kết quả / Đầu ra | Số giờ |
| --- | --- | --- | --- | :---: |
| `24110329` | Kiểm thử E2E & EFS | Khởi động 4 EC2, kiểm tra `/shared`, chạy `pi_mpi.py` & `sim_mpi.py` 1–4 node, đo băng thông EFS bằng `dd`, kiểm tra CloudWatch Dashboard/Alarms. | Ảnh `01`–`03` trong `evidence/week4/`. | 2.0h |
| `24110329` | Video Demo | Chuẩn bị kịch bản, quay và kiểm tra Video Demo không thuyết minh (≤ 10 phút) trình bày kiến trúc, AWS Console, chạy MPI sống & CloudWatch. | Video Demo hoàn chỉnh. | 2.5h |
| `24110329` | Tối ưu chi phí & Dọn dẹp | Dừng toàn bộ 4 EC2 sau khi quay demo, đối soát chi phí cuối đợt trên AWS Learner Lab (`Used $6.5 of $50`). | Ảnh `04`–`05` trong `evidence/week4/`. | 1.0h |
| `24110329` | Báo cáo tổng kết & GitHub | Viết `README.md`, `bao_cao_tong_ket_phase1.md` (kèm Phase 2/3 & Amdahl/Gustafson), `bao_cao_tien_do_tuan_4.md`, chuẩn hóa `evidence/week4/` và push GitHub. | Tài liệu hoàn chỉnh trên `DoAnCloud`. | 3.0h |
| **Tổng cộng** | | | | **8.5h** |
