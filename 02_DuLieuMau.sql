/* File 02: Dữ liệu mẫu - chạy sau file 01 */
USE QLNS_BiaTuDo;
GO

INSERT INTO BOPHAN (TenBoPhan, MoTa) VALUES
(N'Quản lý',  N'Điều hành và duyệt các yêu cầu của nhân viên'),
(N'Phục vụ',  N'Phục vụ khách tại bàn'),
(N'Bếp',      N'Chế biến món ăn'),
(N'Thu ngân', N'Thanh toán và chấm công');

INSERT INTO CHUCVU (TenChucVu, MoTa, MaBP) VALUES
(N'Quản lý',       N'Quản lý nhà hàng', 1),
(N'Phục vụ bàn',   N'Order và phục vụ bàn', 2),
(N'Phục vụ bia',   N'Rót bia, mang bia ra bàn', 2),
(N'Bếp trưởng',    N'Phụ trách bếp', 3),
(N'Phụ bếp',       N'Hỗ trợ bếp', 3),
(N'Thu ngân',      N'Tính tiền cho khách', 4);

INSERT INTO NHANVIEN (HoTen, LienHe, NgayVaoLam, TrangThai, MaCV) VALUES
(N'Nguyễn Văn An',   '0901000001', '20240301', N'Đang làm', 1),
(N'Trần Thị Bình',   '0901000002', '20240315', N'Đang làm', 6),
(N'Lê Minh Cường',   '0901000003', '20240401', N'Đang làm', 2),
(N'Phạm Thu Dung',   '0901000004', '20240410', N'Đang làm', 2),
(N'Hoàng Văn Em',    '0901000005', '20240505', N'Đang làm', 3),
(N'Vũ Thị Hoa',      '0901000006', '20240520', N'Đang làm', 3),
(N'Đặng Quốc Hùng',  '0901000007', '20240601', N'Đang làm', 4),
(N'Bùi Thị Lan',     '0901000008', '20240701', N'Đang làm', 5),
(N'Ngô Văn Long',    '0901000009', '20240801', N'Đang làm', 5),
(N'Đỗ Thị Mai',      '0901000010', '20240901', N'Nghỉ việc', 2);

-- Mật khẩu mẫu 123456, lưu dạng băm SHA-256
INSERT INTO TAIKHOAN (TenDangNhap, MatKhau, VaiTro, MaNV) VALUES
('quanly',  CONVERT(VARCHAR(64), HASHBYTES('SHA2_256','123456'), 2), N'Quản lý', 1),
('thungan', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256','123456'), 2), N'Thu ngân', 2),
('cuong',   CONVERT(VARCHAR(64), HASHBYTES('SHA2_256','123456'), 2), N'Nhân viên', 3);

INSERT INTO CALAM (TenCa, GioBatDau, GioKetThuc) VALUES
(N'Ca 1', '10:00', '16:00'),
(N'Ca 2', '16:00', '22:00'),
(N'Ca 3', '18:00', '23:30');

INSERT INTO LICHLAMVIEC (NgayLam, MaNV, MaCa) VALUES
('20261221', 3, 2), ('20261221', 4, 2), ('20261221', 5, 3), ('20261221', 2, 2),
('20261222', 3, 2), ('20261222', 6, 3), ('20261222', 7, 2), ('20261222', 8, 2),
('20261223', 3, 2), ('20261223', 5, 3);

INSERT INTO CHAMCONG (GioVao, GioRa, TinhTrangCong, LyDoSua, MaLich) VALUES
('16:00', '22:05', N'Đủ công', NULL, 1),
('16:10', '22:00', N'Đi muộn', NULL, 2),
('18:00', '23:30', N'Đủ công', NULL, 3),
('16:00', '22:00', N'Đủ công', NULL, 4),
('16:00', '22:00', N'Đủ công', NULL, 5),
(NULL,    NULL,    N'Vắng',    N'Nhân viên báo ốm', 6),
('16:00', '21:00', N'Về sớm',  NULL, 7),
('16:00', '22:00', N'Đủ công', NULL, 8);

INSERT INTO DONNGHIPHEP (NgayNghi, LyDo, TrangThaiDuyet, MaNV) VALUES
('20261224', N'Việc gia đình',  N'Chờ duyệt', 3),
('20261225', N'Đi khám bệnh',   N'Đã duyệt',  4),
('20261226', N'Về quê',         N'Từ chối',   5),
('20261227', N'Có việc riêng',  N'Chờ duyệt', 6);

-- Mỗi công tính 200.000đ: TongLuong = SoCong*200000 + PhuCap + Thuong - KhauTru
INSERT INTO BANGLUONG (KyLuong, SoCong, PhuCap, Thuong, KhauTru, TongLuong, MaNV) VALUES
('2026-11', 26, 500000, 300000, 0,      6000000, 3),
('2026-11', 24, 500000, 0,      100000, 5200000, 4),
('2026-11', 25, 300000, 200000, 0,      5500000, 5);
GO
PRINT N'Đã thêm dữ liệu mẫu.';
