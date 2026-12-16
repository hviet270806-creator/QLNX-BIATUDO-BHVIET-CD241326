/* =====================================================
   File 02: Dữ liệu mẫu - Nhà hàng Bia Tự Do
   Sinh viên: Bùi Hoàng Việt - CD241326
   Chạy sau file 01 (bảng đang rỗng)
   ===================================================== */
USE QLNhanSu_BiaTuDo;
GO

-- BỘ PHẬN
INSERT INTO BOPHAN (TenBoPhan, MoTa) VALUES
(N'Quản lý',  N'Điều hành chung nhà hàng'),
(N'Phục vụ',  N'Order, bưng bê, phục vụ khách'),
(N'Thu ngân', N'Thanh toán và thu tiền'),
(N'Bếp',      N'Chế biến món ăn'),
(N'Bảo vệ',   N'Trông xe, giữ trật tự'),
(N'Tạp vụ',   N'Vệ sinh, dọn dẹp');

-- CHỨC VỤ (MaBP: 1 Quản lý, 2 Phục vụ, 3 Thu ngân, 4 Bếp, 5 Bảo vệ, 6 Tạp vụ)
INSERT INTO CHUCVU (TenChucVu, MoTa, MaBP) VALUES
(N'Chủ cửa hàng',      N'Giám sát chung, phê duyệt nội dung quan trọng', 1),
(N'Quản lý nhà hàng',  N'Vận hành nhân sự hằng ngày',                    1),
(N'Nhân viên phục vụ', N'Phục vụ khách tại bàn',                         2),
(N'Thu ngân',          N'Thanh toán cho khách',                          3),
(N'Đầu bếp',           N'Chế biến món chính',                            4),
(N'Phụ bếp',           N'Sơ chế, hỗ trợ đầu bếp',                        4),
(N'Bảo vệ',            N'Trông xe, giữ an ninh',                         5),
(N'Tạp vụ',            N'Dọn dẹp vệ sinh',                               6);

-- NHÂN VIÊN
INSERT INTO NHANVIEN (HoTen, LienHe, NgayVaoLam, TrangThai, MaCV, MaBP) VALUES
(N'Nguyễn Văn Hùng',  N'0901234567', '2024-01-10', N'Đang làm', 1, 1),
(N'Trần Thị Mai',     N'0912345678', '2024-02-15', N'Đang làm', 2, 1),
(N'Lê Minh Tuấn',     N'0923456789', '2024-03-01', N'Đang làm', 3, 2),
(N'Phạm Thu Hà',      N'0934567890', '2024-03-20', N'Đang làm', 3, 2),
(N'Hoàng Đức Anh',    N'0945678901', '2024-05-05', N'Đang làm', 3, 2),
(N'Vũ Ngọc Lan',      N'0956789012', '2024-04-12', N'Đang làm', 4, 3),
(N'Đặng Quang Huy',   N'0967890123', '2024-06-18', N'Đang làm', 5, 4),
(N'Bùi Thanh Tùng',   N'0978901234', '2024-07-22', N'Đang làm', 6, 4),
(N'Ngô Văn Dũng',     N'0989012345', '2024-08-30', N'Đang làm', 7, 5),
(N'Đỗ Thị Hoa',       N'0990123456', '2024-09-09', N'Đang làm', 8, 6),
(N'Trịnh Văn Long',   N'0911222333', '2024-10-01', N'Nghỉ việc', 3, 2),
(N'Lý Thị Nga',       N'0922333444', '2025-01-06', N'Đang làm', 3, 2);

-- TÀI KHOẢN (mật khẩu là chuỗi băm mẫu, không lưu mật khẩu thật)
INSERT INTO TAIKHOAN (TenDangNhap, MatKhau, VaiTro, MaNV) VALUES
('chucuahang', 'e10adc3949ba59abbe56e057f20f883e', N'Chủ cửa hàng', 1),
('quanly01',   'e10adc3949ba59abbe56e057f20f883e', N'Quản lý',      2),
('tuan.le',    'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    3),
('ha.pham',    'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    4),
('anh.hoang',  'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    5),
('lan.vu',     'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    6),
('huy.dang',   'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    7),
('tung.bui',   'e10adc3949ba59abbe56e057f20f883e', N'Nhân viên',    8);

-- CA LÀM (ca hiện tại 16h - 00h)
INSERT INTO CALAM (TenCa, GioBatDau, GioKetThuc) VALUES
(N'Ca tối',            '16:00:00', '00:00:00'),
(N'Ca sáng (dự phòng)', '08:00:00', '16:00:00');

-- LỊCH LÀM VIỆC (tuần 14/12 - 20/12/2026, đều ca tối)
INSERT INTO LICHLAMVIEC (NgayLam, MaNV, MaCa) VALUES
('2026-12-14', 3, 1), ('2026-12-14', 6, 1), ('2026-12-14', 7, 1),   -- MaLich 1-3
('2026-12-15', 4, 1), ('2026-12-15', 6, 1), ('2026-12-15', 7, 1),   -- MaLich 4-6
('2026-12-16', 3, 1), ('2026-12-16', 5, 1), ('2026-12-16', 6, 1), ('2026-12-16', 8, 1),  -- 7-10
('2026-12-17', 4, 1), ('2026-12-17', 5, 1), ('2026-12-17', 7, 1);   -- 11-13

-- CHẤM CÔNG (ca tối kết thúc 00h nên giờ ra sang ngày hôm sau)
INSERT INTO CHAMCONG (GioVao, GioRa, TinhTrangCong, LyDoSua, MaLich) VALUES
('2026-12-14 15:55', '2026-12-15 00:02', N'Đã xác nhận',  NULL, 1),
('2026-12-14 15:58', '2026-12-15 00:00', N'Đã xác nhận',  NULL, 2),
('2026-12-14 16:10', '2026-12-15 00:05', N'Đã điều chỉnh', N'Quên chấm công vào, quản lý bổ sung giờ vào', 3),
('2026-12-15 15:57', '2026-12-16 00:01', N'Đã xác nhận',  NULL, 4),
('2026-12-15 16:00', '2026-12-16 00:00', N'Đã xác nhận',  NULL, 5),
('2026-12-15 16:20', '2026-12-16 00:00', N'Đã điều chỉnh', N'Đến muộn do kẹt xe, đã báo quản lý', 6),
('2026-12-16 15:50', NULL, N'Chờ xác nhận', NULL, 7),
('2026-12-16 15:59', NULL, N'Chờ xác nhận', NULL, 8);

-- ĐƠN NGHỈ PHÉP
INSERT INTO DONNGHIPHEP (NgayNghi, LyDo, TrangThaiDuyet, MaNV) VALUES
('2026-12-20', N'Việc gia đình',             N'Chờ duyệt', 3),
('2026-12-18', N'Đi khám bệnh',              N'Đã duyệt',  4),
('2026-12-25', N'Về quê dự đám cưới',        N'Chờ duyệt', 5),
('2026-12-19', N'Có việc đột xuất',          N'Từ chối',   6),
('2026-12-22', N'Đi thi học phần',           N'Đã duyệt',  8),
('2026-12-28', N'Nghỉ phép năm',             N'Chờ duyệt', 12);

-- BẢNG LƯƠNG kỳ 11/2026 (giả định 200.000đ/công, chờ nhà hàng xác nhận)
-- Tổng lương = SoCong*200000 + PhuCap + Thuong - KhauTru
INSERT INTO BANGLUONG (KyLuong, SoCong, PhuCap, Thuong, KhauTru, TongLuong, MaNV) VALUES
('2026-11', 26,  500000, 300000,      0, 6000000, 3),
('2026-11', 24,  500000,      0, 100000, 5200000, 4),
('2026-11', 25,  500000, 200000,      0, 5700000, 5),
('2026-11', 27,  700000, 300000,      0, 6400000, 6),
('2026-11', 26, 1000000,      0,      0, 6200000, 7),
('2026-11', 22,  500000,      0, 200000, 4700000, 8);
GO

-- KIỂM TRA: số dòng của từng bảng
SELECT 'BOPHAN' AS Bang, COUNT(*) AS SoDong FROM BOPHAN UNION ALL
SELECT 'CHUCVU', COUNT(*) FROM CHUCVU UNION ALL
SELECT 'NHANVIEN', COUNT(*) FROM NHANVIEN UNION ALL
SELECT 'TAIKHOAN', COUNT(*) FROM TAIKHOAN UNION ALL
SELECT 'CALAM', COUNT(*) FROM CALAM UNION ALL
SELECT 'LICHLAMVIEC', COUNT(*) FROM LICHLAMVIEC UNION ALL
SELECT 'CHAMCONG', COUNT(*) FROM CHAMCONG UNION ALL
SELECT 'DONNGHIPHEP', COUNT(*) FROM DONNGHIPHEP UNION ALL
SELECT 'BANGLUONG', COUNT(*) FROM BANGLUONG;
GO