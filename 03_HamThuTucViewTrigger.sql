/* File 03: View, hàm, thủ tục, trigger - chạy sau file 02 */
USE QLNS_BiaTuDo;
GO

-- VIEW 1: nhân viên đầy đủ (bộ phận lấy qua chức vụ)
CREATE OR ALTER VIEW v_NhanVienDayDu AS
SELECT nv.MaNV, nv.HoTen, nv.LienHe, nv.NgayVaoLam, nv.TrangThai,
       cv.TenChucVu, bp.TenBoPhan
FROM NHANVIEN nv
JOIN CHUCVU cv ON cv.MaCV = nv.MaCV
JOIN BOPHAN bp ON bp.MaBP = cv.MaBP;
GO

-- VIEW 2: lịch làm việc kèm tình trạng chấm công
CREATE OR ALTER VIEW v_LichLamViec AS
SELECT ll.MaLich, ll.NgayLam, nv.HoTen, ca.TenCa, ca.GioBatDau, ca.GioKetThuc,
       ISNULL(cc.TinhTrangCong, N'Chưa chấm công') AS TinhTrangCong
FROM LICHLAMVIEC ll
JOIN NHANVIEN nv ON nv.MaNV = ll.MaNV
JOIN CALAM ca    ON ca.MaCa = ll.MaCa
LEFT JOIN CHAMCONG cc ON cc.MaLich = ll.MaLich;
GO

-- HÀM: tính tổng lương, mỗi công 200.000đ
CREATE OR ALTER FUNCTION fn_TinhTongLuong (@SoCong DECIMAL(5,1), @PhuCap DECIMAL(12,0),
                                  @Thuong DECIMAL(12,0), @KhauTru DECIMAL(12,0))
RETURNS DECIMAL(14,0)
AS
BEGIN
    RETURN @SoCong * 200000 + @PhuCap + @Thuong - @KhauTru;
END
GO

-- THỦ TỤC 1: duyệt hoặc từ chối đơn nghỉ phép
CREATE OR ALTER PROCEDURE sp_DuyetDon @MaDon INT, @DongY BIT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DONNGHIPHEP WHERE MaDon = @MaDon)
        THROW 50001, N'Không tìm thấy đơn nghỉ phép.', 1;
    IF EXISTS (SELECT 1 FROM DONNGHIPHEP WHERE MaDon = @MaDon AND TrangThaiDuyet <> N'Chờ duyệt')
        THROW 50002, N'Đơn này đã được xử lý.', 1;
    UPDATE DONNGHIPHEP
    SET TrangThaiDuyet = CASE WHEN @DongY = 1 THEN N'Đã duyệt' ELSE N'Từ chối' END
    WHERE MaDon = @MaDon;
END
GO

-- THỦ TỤC 2: lập bảng lương một nhân viên theo kỳ (yyyy-MM)
-- Đủ công = 1 công; Đi muộn, Về sớm = 0.5 công; Vắng = 0
CREATE OR ALTER PROCEDURE sp_LapBangLuong @MaNV INT, @KyLuong CHAR(7),
                                 @PhuCap DECIMAL(12,0) = 0,
                                 @Thuong DECIMAL(12,0) = 0,
                                 @KhauTru DECIMAL(12,0) = 0
AS
BEGIN
    DECLARE @SoCong DECIMAL(5,1);
    SELECT @SoCong = ISNULL(SUM(CASE cc.TinhTrangCong
                                  WHEN N'Đủ công' THEN 1.0
                                  WHEN N'Đi muộn' THEN 0.5
                                  WHEN N'Về sớm'  THEN 0.5
                                  ELSE 0 END), 0)
    FROM LICHLAMVIEC ll
    JOIN CHAMCONG cc ON cc.MaLich = ll.MaLich
    WHERE ll.MaNV = @MaNV AND CONVERT(CHAR(7), ll.NgayLam, 120) = @KyLuong;

    DECLARE @Tong DECIMAL(14,0) = dbo.fn_TinhTongLuong(@SoCong, @PhuCap, @Thuong, @KhauTru);

    IF EXISTS (SELECT 1 FROM BANGLUONG WHERE MaNV = @MaNV AND KyLuong = @KyLuong)
        UPDATE BANGLUONG
        SET SoCong = @SoCong, PhuCap = @PhuCap, Thuong = @Thuong,
            KhauTru = @KhauTru, TongLuong = @Tong
        WHERE MaNV = @MaNV AND KyLuong = @KyLuong;
    ELSE
        INSERT INTO BANGLUONG (KyLuong, SoCong, PhuCap, Thuong, KhauTru, TongLuong, MaNV)
        VALUES (@KyLuong, @SoCong, @PhuCap, @Thuong, @KhauTru, @Tong, @MaNV);
END
GO

-- TRIGGER 1: giờ ra phải sau giờ vào
CREATE OR ALTER TRIGGER trg_ChamCong_KiemTraGio ON CHAMCONG
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted
               WHERE GioVao IS NOT NULL AND GioRa IS NOT NULL AND GioRa <= GioVao)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, N'Giờ ra phải sau giờ vào.', 1;
    END
END
GO

-- TRIGGER 2: chỉ xếp lịch cho nhân viên đang làm
CREATE OR ALTER TRIGGER trg_Lich_NhanVienDangLam ON LICHLAMVIEC
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i JOIN NHANVIEN nv ON nv.MaNV = i.MaNV
               WHERE nv.TrangThai = N'Nghỉ việc')
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, N'Không thể xếp lịch cho nhân viên đã nghỉ việc.', 1;
    END
END
GO

-- TRIGGER 3: xóa nhân viên thì chỉ đổi trạng thái sang Nghỉ việc (giữ dữ liệu lịch sử)
CREATE OR ALTER TRIGGER trg_NhanVien_KhongXoa ON NHANVIEN
INSTEAD OF DELETE
AS
BEGIN
    UPDATE NHANVIEN SET TrangThai = N'Nghỉ việc'
    WHERE MaNV IN (SELECT MaNV FROM deleted);
END
GO

-- Chạy thử
SELECT * FROM v_NhanVienDayDu;
SELECT * FROM v_LichLamViec;
SELECT dbo.fn_TinhTongLuong(26, 500000, 300000, 0) AS TongLuongThu;
IF EXISTS (SELECT 1 FROM DONNGHIPHEP WHERE MaDon = 1 AND TrangThaiDuyet = N'Chờ duyệt')
    EXEC sp_DuyetDon @MaDon = 1, @DongY = 1;
EXEC sp_LapBangLuong @MaNV = 3, @KyLuong = '2026-12', @PhuCap = 500000;
SELECT * FROM BANGLUONG;
GO