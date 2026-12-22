USE PartShipmentDB;
GO

-- Cau 1
SELECT maNCC, tenNCC, thanhpho
FROM Nhacungcap

-- Cau 2
SELECT * FROM Phutung

-- Cau 3
SELECT * FROM Nhacungcap
WHERE thanhpho = 'London'

-- Cau 4
SELECT maPT,tenPT, mausac
FROM Phutung
WHERE thanhpho = 'Paris'

-- Cau 5
SELECT maPT, tenPT, khoiluong
FROM Phutung
WHERE khoiluong > 15

-- Cau 6
select maPT, tenPT, mausac
from Phutung
where khoiluong > 15 and mausac != 'red'

-- Cau 7
select maPT, tenPT, mausac
from Phutung
where khoiluong > 15 and mausac != 'red' and mausac != 'green'

-- Cau 8
select maPT, tenPT, khoiluong
from Phutung
where khoiluong > 15 and khoiluong < 20
order by tenPT ASC

-- Cau 9

select distinct P.* from Phutung P join Vanchuyen V
on P.maPT = V.maPT
where V.maNCC = 'S1'

-- Cau 10
select distinct N.* from Nhacungcap N join Vanchuyen V
on N.maNCC = V.maNCC
where V.maPT = 'P1'

-- Cau 11  11. Hiển thị thông tin nhà cung cấp ở thành phố London và có vận chuyển phụ tùng của thành phố London. Không hiển thị kết quả trùng. (Sử dụng phép kết)
select distinct N.* from Nhacungcap N join Vanchuyen V 
on N.maNCC = V.maNCC
join Phutung P on V.maPT = P.maPT
where N.thanhpho = 'London' and P.thanhpho = 'London'

-- Cau 12 
select distinct * from Phutung
where maPT IN (
    select maPT
    from vanchuyen
    where maNCC = 'S1'
)

-- Cau 13
select distinct * from Nhacungcap
where maNCC IN (
    select maNCC
    from Vanchuyen
    where maPT = 'P1'
)

-- Cau 14
SELECT *
FROM Phutung P
WHERE EXISTS (
    SELECT 1
    FROM Vanchuyen V
    WHERE V.maPT = P.maPT 
      AND V.maNCC = 'S1'
);

-- Cau 15
SELECT *
FROM Nhacungcap N
where exists (
    select 1
    from Vanchuyen V
    where V.maNCC = N.maNCC and V.maPT = 'P1'
)

-- Cau 16
SELECT DISTINCT N.*
FROM Nhacungcap N
WHERE N.thanhpho = 'London'
  AND N.maNCC IN (
      SELECT V.maNCC
      FROM Vanchuyen V
      JOIN Phutung P ON V.maPT = P.maPT
      WHERE P.thanhpho = 'London'
  )
-- Cau 17
