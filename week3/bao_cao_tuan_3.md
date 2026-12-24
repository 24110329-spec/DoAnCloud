# Báo cáo tiến độ Tuần 3 (Cập nhật hiện trạng 3.4–3.8)

## 3.4 & 3.5. Benchmark & Bảng kết quả
- **Trạng thái:** Chưa thu thập được số đo 1–4 node do `ssh` tới master node báo `Permission denied (publickey)` (đã thử `labsuser.pem` và `vockey.pem`, `KeyName=vockey`). Thiếu `medians.csv`, `summary.csv`, `speedup.png`, `efficiency.png`.
- **Cấu hình dự kiến:** 3 lần/cấu hình, lấy trung vị, `OMP_NUM_THREADS=1`, `--map-by ppr:1:node`, các bài `matmul 2048/4096`, `pi`, `sim`.

## 3.6. Nhận xét (Khung phân tích lý thuyết)
- Speedup $S = T_1 / T_p$, Efficiency $E = S / p$, giới hạn Amdahl $S_{\max} = 1 / ((1 - P) + P / p)$.
- Khi tăng `p`, chi phí đồng bộ/truyền thông đè lên phần tính toán (đặc biệt ở `matmul` khi `N` nhỏ), làm `E` giảm nhanh hơn so với lý tưởng.

## 3.7. Chi phí & Dọn dẹp
- Learner Lab: `$3.8 / $50` used, accumulated time `14:45:00`, `No running instance` (account `4607-6903-2798`, `us-east-1`).
- Đơn giá tham khảo `c5.large`: ~`0.085 USD/giờ/node` (chưa tách riêng chi phí EBS/EFS/CloudWatch theo từng phiên).

## 3.8. Worklog (Nháp — cần rà lại giờ thực tế)
| Ngày | Công việc | Số giờ (ước lượng) |
| :--- | :--- | :---: |
| 2026-12-23 | Rà soát bảo mật (`check-security.sh`), chuẩn bị script | 1.5 |
| 2026-12-23 | Tạo dashboard & alarm CloudWatch (`cloudwatch.sh`) | 1.5 |
| 2026-12-24 | Script tự động hóa (`BENCH_DIR`), `venv-plot`, đồng bộ S3 & GitHub `DoAnCloud` | 2.5 |
| 2026-12-24 | Thử kết nối SSH/đo 1–4 node (bị chặn publickey) | 1.0 |
| 2026-12-24 | Tổng hợp báo cáo Tuần 3, đối chiếu mục 3.4–3.8 | 1.0 |
| **Tổng** | | **7.5** |
