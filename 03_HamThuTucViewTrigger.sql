/* =====================================================
   File 03: View, hàm, thủ tục lưu trữ, trigger
   Sinh viên: Bùi Hoàng Việt - CD241326
   Chạy sau file 01 và 02
   ===================================================== */
USE QLNhanSu_BiaTuDo;
GO

-- Xóa đối tượng cũ (nếu có) để chạy lại được nhiều lần
DROP VIEW IF EXISTS dbo.v_LichLamViec;
DROP VIEW IF EXISTS dbo.v_NhanVienDayDu;
DROP PROCEDURE IF EXISTS dbo.sp_DuyetDon;
DROP PROCEDURE IF EXISTS dbo.sp_XacNhanChamCong;
DROP PROCEDURE IF EXISTS dbo.sp_TinhLuong;
DROP TRIGGER IF EXISTS dbo.trg_ChamCong_LyDoSua;
DROP TRIGGER IF EXISTS dbo.trg_NhanVien_KhongXoa;
DROP FUNCTION IF EXISTS dbo.fn_TongCong;
GO

/* ---------- VIEW ---------- */
-- View 1: lịch làm việc kèm tên nhân viên, tên ca, tình trạng công
CREATE VIEW dbo.v_LichLamViec AS
SELECT l.MaLich, l.NgayLam, nv.MaNV, nv.HoTen,
       c.TenCa, c.GioBatDau, c.GioKetThuc,
       cc.TinhTrangCong
FROM LICHLAMVIEC l
JOIN NHANVIEN nv ON nv.MaNV = l.MaNV
JOIN CALAM c     ON c.MaCa  = l.MaCa
LEFT JOIN CHAMCONG cc ON cc.MaLich = l.MaLich;
GO

-- View 2: hồ sơ nhân viên kèm chức vụ và bộ phận
CREATE VIEW dbo.v_NhanVienDayDu AS
SELECT nv.MaNV, nv.HoTen, nv.LienHe, nv.NgayVaoLam, nv.TrangThai,
       cv.TenChucVu, bp.TenBoPhan
FROM NHANVIEN nv
JOIN CHUCVU cv ON cv.MaCV = nv.MaCV
JOIN BOPHAN bp ON bp.MaBP = nv.MaBP;
GO

/* ---------- HÀM ---------- */
-- Tổng số công của 1 nhân viên trong 1 kỳ (dạng yyyy-MM)
-- Quy ước: mỗi ca đã được xác nhận (hoặc điều chỉnh) tính 1 công
CREATE FUNCTION dbo.fn_TongCong (@MaNV INT, @KyLuong CHAR(7))
RETURNS DECIMAL(6,2)
AS
BEGIN
    DECLARE @kq DECIMAL(6,2);
    SELECT @kq = COUNT(*)
    FROM LICHLAMVIEC l
    JOIN CHAMCONG cc ON cc.MaLich = l.MaLich
    WHERE l.MaNV = @MaNV
      AND CONVERT(CHAR(7), l.NgayLam, 126) = @KyLuong
      AND cc.TinhTrangCong IN (N'Đã xác nhận', N'Đã điều chỉnh');
    RETURN ISNULL(@kq, 0);
END;
GO

/* ---------- THỦ TỤC LƯU TRỮ ---------- */
-- Thủ tục 1: quản lý duyệt hoặc từ chối đơn nghỉ phép
CREATE PROCEDURE dbo.sp_DuyetDon
    @MaDon INT,
    @KetQua NVARCHAR(20)          -- N'Đã duyệt' hoặc N'Từ chối'
AS
BEGIN
    SET NOCOUNT ON;
    IF @KetQua NOT IN (N'Đã duyệt', N'Từ chối')
        THROW 50010, N'Kết quả chỉ được là "Đã duyệt" hoặc "Từ chối".', 1;
    IF NOT EXISTS (SELECT 1 FROM DONNGHIPHEP WHERE MaDon = @MaDon)
        THROW 50011, N'Không tìm thấy đơn nghỉ phép này.', 1;
    IF NOT EXISTS (SELECT 1 FROM DONNGHIPHEP WHERE MaDon = @MaDon AND TrangThaiDuyet = N'Chờ duyệt')
        THROW 50012, N'Đơn này đã được xử lý trước đó.', 1;

    UPDATE DONNGHIPHEP SET TrangThaiDuyet = @KetQua WHERE MaDon = @MaDon;

    SELECT d.MaDon, nv.HoTen, d.NgayNghi, d.LyDo, d.TrangThaiDuyet
    FROM DONNGHIPHEP d JOIN NHANVIEN nv ON nv.MaNV = d.MaNV
    WHERE d.MaDon = @MaDon;
END;
GO

-- Thủ tục 2: quản lý xác nhận bản ghi chấm công (cần đủ giờ vào và giờ ra)
CREATE PROCEDURE dbo.sp_XacNhanChamCong
    @MaChamCong INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM CHAMCONG
                   WHERE MaChamCong = @MaChamCong
                     AND TinhTrangCong = N'Chờ xác nhận'
                     AND GioVao IS NOT NULL AND GioRa IS NOT NULL)
        THROW 50040, N'Không có bản ghi chờ xác nhận hợp lệ (cần đủ giờ vào và giờ ra).', 1;

    UPDATE CHAMCONG SET TinhTrangCong = N'Đã xác nhận' WHERE MaChamCong = @MaChamCong;
END;
GO

-- Thủ tục 3: tổng hợp bảng lương theo kỳ
-- Tổng lương = Số công * Lương 1 công + Phụ cấp + Thưởng - Khấu trừ
CREATE PROCEDURE dbo.sp_TinhLuong
    @KyLuong CHAR(7),                              -- ví dụ '2026-12'
    @LuongMotCong DECIMAL(12,0) = 200000           -- mức giả định, nhà hàng cần xác nhận
AS
BEGIN
    SET NOCOUNT ON;
    IF @KyLuong NOT LIKE '[2-9][0-9][0-9][0-9]-[0-1][0-9]'
        THROW 50030, N'Kỳ lương phải có dạng yyyy-MM, ví dụ 2026-12.', 1;

    -- Thêm bảng lương cho nhân viên đang làm, có công trong kỳ, chưa có dòng lương
    INSERT INTO BANGLUONG (KyLuong, SoCong, MaNV)
    SELECT @KyLuong, dbo.fn_TongCong(nv.MaNV, @KyLuong), nv.MaNV
    FROM NHANVIEN nv
    WHERE nv.TrangThai = N'Đang làm'
      AND dbo.fn_TongCong(nv.MaNV, @KyLuong) > 0
      AND NOT EXISTS (SELECT 1 FROM BANGLUONG bl
                      WHERE bl.MaNV = nv.MaNV AND bl.KyLuong = @KyLuong);

    -- Cập nhật số công và tổng lương của kỳ
    UPDATE BANGLUONG
    SET SoCong    = dbo.fn_TongCong(MaNV, @KyLuong),
        TongLuong = ROUND(dbo.fn_TongCong(MaNV, @KyLuong) * @LuongMotCong, 0)
                    + PhuCap + Thuong - KhauTru
    WHERE KyLuong = @KyLuong;

    SELECT bl.MaBangLuong, nv.HoTen, bl.KyLuong, bl.SoCong,
           bl.PhuCap, bl.Thuong, bl.KhauTru, bl.TongLuong
    FROM BANGLUONG bl JOIN NHANVIEN nv ON nv.MaNV = bl.MaNV
    WHERE bl.KyLuong = @KyLuong
    ORDER BY nv.HoTen;
END;
GO

/* ---------- TRIGGER ---------- */
-- Trigger 1: sửa công ("Đã điều chỉnh") bắt buộc phải ghi lý do
CREATE TRIGGER dbo.trg_ChamCong_LyDoSua
ON CHAMCONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted
               WHERE TinhTrangCong = N'Đã điều chỉnh'
                 AND (LyDoSua IS NULL OR LTRIM(RTRIM(LyDoSua)) = N''))
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50002, N'Sửa dữ liệu chấm công phải ghi rõ lý do.', 1;
    END
END;
GO

-- Trigger 2: không xóa nhân viên, chỉ chuyển trạng thái "Nghỉ việc" để lưu lịch sử
CREATE TRIGGER dbo.trg_NhanVien_KhongXoa
ON NHANVIEN
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE NHANVIEN SET TrangThai = N'Nghỉ việc'
    WHERE MaNV IN (SELECT MaNV FROM deleted);
END;
GO

/* ---------- CHẠY THỬ (bôi đen từng dòng rồi bấm F5) ----------
SELECT * FROM v_LichLamViec ORDER BY NgayLam, MaNV;
SELECT * FROM v_NhanVienDayDu;
SELECT dbo.fn_TongCong(6, '2026-12') AS TongCong_NV6;
EXEC sp_DuyetDon @MaDon = 1, @KetQua = N'Đã duyệt';
EXEC sp_DuyetDon @MaDon = 1, @KetQua = N'Đã duyệt';   -- lần 2 phải báo lỗi "đã xử lý"
EXEC sp_XacNhanChamCong @MaChamCong = 7;               -- báo lỗi vì chưa có giờ ra
EXEC sp_TinhLuong @KyLuong = '2026-12';
UPDATE CHAMCONG SET TinhTrangCong = N'Đã điều chỉnh', LyDoSua = NULL WHERE MaChamCong = 7;  -- trigger chặn
DELETE FROM NHANVIEN WHERE MaNV = 11;                  -- không xóa, chỉ đổi trạng thái
SELECT MaNV, HoTen, TrangThai FROM NHANVIEN WHERE MaNV = 11;
----------------------------------------------------------- */