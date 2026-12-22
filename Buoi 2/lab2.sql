USE QLBH_2020
GO

--I. Ngôn ngữ định nghĩa dữ liệu (Data Definition Language): 
--2. Thêm vào thuộc tính GHICHU có kiểu dữ liệu varchar(20) cho quan hệ SANPHAM.
ALTER TABLE SANPHAM ADD GHICHU varchar(20)
--3. Thêm vào thuộc tính LOAIKH có kiểu dữ liệu là tinyint cho quan hệ KHACHHANG.
ALTER TABLE KHACHHANG ADD LOAIKH TINYINT
--4. Sửa kiểu dữ liệu của thuộc tính GHICHU trong quan hệ SANPHAM thành varchar(100). 
ALTER TABLE SANPHAM ALTER COLUMN GHICHU varchar(100)
--5. Xóa thuộc tính GHICHU trong quan hệ SANPHAM.
ALTER TABLE SANPHAM DROP COLUMN GHICHU
--6. Làm thế nào để thuộc tính LOAIKH trong quan hệ KHACHHANG có thể lưu các giá trị là: “Vang lai”, “Thuong xuyen”, “Vip”, ...
-- Sửa kiểu dữ liệu của LOAIKH
ALTER TABLE KHACHHANG ALTER COLUMN LOAIKH varchar(20)
ALTER TABLE KHACHHANG ADD CONSTRAINT CHK_LOAIKH CHECK (LOAIKH IN('Vang lai', 'Thuong xuyen', 'Vip'))
--7. Đơn vị tính của sản phẩm chỉ có thể là (“cay”,”hop”,”cai”,”quyen”,”chuc”) 
ALTER TABLE SANPHAM ADD CONSTRAINT CHK_DVT CHECK (DVT IN ('cay', 'hop', 'cai', 'quyen', 'chuc'))
--8. Giá bán của sản phẩm từ 500 đồng trở lên.
ALTER TABLE SANPHAM ADD CONSTRAINT CHK_GIABAN CHECK (GIA >= 500)
--9. Mỗi lần mua hàng, khách hàng phải mua ít nhất 1 sản phẩm.
ALTER TABLE CTHD ADD CONSTRAINT CHK_SL CHECK (SL>=1)
--10. Ngày khách hàng đăng ký là khách hàng thành viên phải lớn hơn ngày sinh của người đó.
ALTER TABLE KHACHHANG ADD CONSTRAINT CHK_NGDK_NGSINH CHECK (NGDK > NGSINH)
GO
-- TRIGGER
--11. Ngày mua hàng (NGHD) của một khách hàng thành viên sẽ lớn hơn hoặc bằng ngày khách hàng đó đăng ký thành viên (NGDK). 
CREATE TRIGGER trg_hd_CK
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT * 
        FROM inserted i JOIN KHACHHANG kh ON i.MAKH = kh.MAKH
        WHERE i.NGHD < kh.NGDK
        )
    BEGIN 
        PRINT N'Ngày mua phải lớn hơn hoặc bằng ngày đăng kí'
        ROLLBACK TRANSACTION
    END
END
GO

CREATE TRIGGER trg_kh
ON KHACHHANG
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT * 
        FROM inserted i JOIN HOADON hd ON i.MAKH = hd.MAKH
        WHERE hd.NGHD < i.NGDK
        )
    BEGIN 
        PRINT N'Ngày mua phải lớn hơn hoặc bằng ngày đăng kí'
        ROLLBACK TRANSACTION
    END
END
GO

--12. Ngày bán hàng (NGHD) của một nhân viên phải lớn hơn hoặc bằng ngày nhân viên đó vào làm.

CREATE TRIGGER TRG_HD_CHK
ON HOADON
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT *
        FROM inserted i JOIN NHANVIEN nv
        ON i.MANV = nv.MANV
        WHERE i.NGHD < nv.NGVL
    )
    BEGIN
        PRINT N'Ngày bán của một nhân viên phải lớn hơn họăc bằng ngày nhân viên đó vào làm'
        ROLLBACK TRANSACTION
    END
END
GO

CREATE TRIGGER TRG_NV
ON NHANVIEN
AFTER UPDATE
AS 
BEGIN
    IF EXISTS (
        SELECT *
        FROM inserted i JOIN HOADON hd
        ON i.MANV = hd.MANV
        WHERE hd.NGHD < i.NGVL
    )
    BEGIN
        PRINT N'Ngày bán của một nhân viên phải lớn hơn họăc bằng ngày nhân viên đó vào làm'
        ROLLBACK TRANSACTION
    END
END
GO

--13. Mỗi một hóa đơn phải có ít nhất một chi tiết hóa đơn.
CREATE TRIGGER CHK_CTHD
ON CTHD
AFTER UPDATE
AS
BEGIN 
    IF EXISTS (
        SELECT * FROM inserted i JOIN HOADON hd ON i.SOHD = hd.SOHD
        WHERE 
    )

--II. Ngôn ngữ thao tác dữ liệu (Data Manipulation Language):
--2. Tạo quan hệ SANPHAM1 chứa toàn bộ dữ liệu của quan hệ SANPHAM. Tạo quan hệ KHACHHANG1 chứa toàn bộ dữ liệu của quan hệ KHACHHANG.
SELECT * INTO SANPHAM1 FROM SANPHAM 
SELECT * INTO KHACHHANG1 FROM KHACHHANG
--3. Cập nhật giá tăng 5% đối với những sản phẩm do “Thai Lan” sản xuất (cho quan hệ SANPHAM1)
UPDATE SANPHAM1
SET GIA = GIA * 1.05
WHERE NUOCSX = 'Thai Lan'
--4. Cập nhật giá giảm 5% đối với những sản phẩm do “Trung Quoc” sản xuất có giá từ 10.000 trở xuống (cho quan hệ SANPHAM1).
UPDATE SANPHAM1
SET GIA = GIA * 0.95
WHERE NUOCSX = 'Trung Quoc' AND GIA <= 10000
--5. Cập nhật giá trị LOAIKH là “Vip” đối với những khách hàng đăng ký thành viên trước ngày 1/1/2007 
--có doanh số từ 10.000.000 trở lên hoặc khách hàng đăng ký thành viên từ 1/1/2007 trở về sau có doanh số từ 2.000.000 trở lên (cho quan hệ KHACHHANG1).
UPDATE KHACHHANG1
SET LOAIKH = 'Vip'
WHERE (NGDK < '1/1/2007' AND DOANHSO >= 10000000) OR (NGDK >= '1/1/2007' AND DOANHSO >= 2000000 )

--III. Ngôn ngữ truy vấn dữ liệu: 

--1. In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” sản xuất. 
SELECT MASP, TENSP
FROM SANPHAM
WHERE NUOCSX = 'Trung Quoc'
--2. In ra danh sách các sản phẩm (MASP, TENSP) có đơn vị tính là “cay”, ”quyen”. 
SELECT MASP, TENSP
FROM SANPHAM
WHERE DVT IN ('cay', 'quyen');
--3. In ra danh sách các sản phẩm (MASP,TENSP) có mã sản phẩm bắt đầu là “B” và kết  thúc là “01”. 
SELECT MASP, TENSP
FROM SANPHAM
WHERE MASP LIKE 'B%01'
--4. In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quốc” sản xuất có giá từ 30.000  đến 40.000. 
SELECT MASP, TENSP
FROM SANPHAM
WHERE NUOCSX = 'Trung Quoc' AND (GIA BETWEEN 30000 AND 40000)
--5. In ra danh sách các sản phẩm (MASP,TENSP) do “Trung Quoc” hoặc “Thai Lan” sản  xuất có giá từ 30.000 đến 40.000.
SELECT MASP, TENSP
FROM SANPHAM
WHERE (NUOCSX = 'Trung Quoc' OR NUOCSX = 'Thai Lan') AND (GIA BETWEEN 30000 AND 40000)
--6. In ra các số hóa đơn, trị giá hóa đơn bán ra trong ngày 1/1/2007 và ngày 2/1/2007.
SELECT SOHD, TRIGIA
FROM HOADON
WHERE NGHD IN ('1/1/2007', '2/1/2007')
--7. In ra các số hóa đơn, trị giá hóa đơn trong tháng 1/2007, sắp xếp theo ngày (tăng dần) và trị giá của hóa đơn (giảm dần).
SELECT SOHD, TRIGIA
FROM HOADON
WHERE MONTH(NGHD) = 1 AND YEAR(NGHD) = 2007
ORDER BY NGHD ASC, TRIGIA DESC
--8. In ra danh sách các khách hàng (MAKH, HOTEN) đã mua hàng trong ngày 1/1/2007.
SELECT DISTINCT KH.MAKH, KH.HOTEN
FROM KHACHHANG KH JOIN HOADON HD ON KH.MAKH = HD.MAKH
WHERE NGHD = '1/1/2007'
--9. In ra số hóa đơn, trị giá các hóa đơn do nhân viên có tên "Nguyen Van B" lập trong ngày 28/10/2006.
SELECT SOHD, TRIGIA
FROM HOADON HD JOIN NHANVIEN NV
ON HD.MANV = NV.MANV
WHERE NV.HOTEN = 'Nguyen Van B' AND NGHD = '28/10/2006'
--10. In ra danh sách các sản phẩm (MASP,TENSP) được khách hàng có tên "Nguyen Van A" mua trong tháng 10/2006.
SELECT SP.MASP, TENSP
FROM SANPHAM SP JOIN CTHD C ON SP.MASP = C.MASP 
JOIN HOADON HD ON C.SOHD = HD.SOHD 
JOIN KHACHHANG KH ON KH.MAKH = HD.MAKH
WHERE KH.HOTEN = 'Nguyen Van A' AND MONTH(NGHD) = 10 AND YEAR(NGHD) = 2006
