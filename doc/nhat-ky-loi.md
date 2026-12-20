# Nhat ky loi Lab 5

## Loi trong rtl/mul16.sv (buoc 2)

- Smoke test (make sim): PASS, không phát hiện được lỗi khi đầu vào thay đổi sau handshake.
- tb_mul16 (make sim TB_TOP=tb_mul16), dong LOI dau tien: LOI t=205000: ket qua thu 1 p=0x00000000, mong doi 0x0000008f. Tổng cộng 306 lỗi.
- Tren dang song: phep nhan nao, thoi diem, tin hieu nao khac voi dac ta:
- Vi sao smoke test khong thay:Smoke test giữ nguyên dữ liệu đầu vào trong quá trình tính toán nên không phát hiện lỗi sử dụng trực tiếp tín hiệu b.
- Dong RTL sai va cach sua:Dòng 57 sử dụng b[cnt], sửa thành mplier[0] để lấy bit thấp nhất của thanh ghi số nhân đã lưu. Sau khi sửa, Verilator PASS 308/308 phép nhân.

## 5 ban RTL cua giang vien

| Ban | Smoke test (make bug N=..)     | tb_mul16 (make bug N=.. TB_TOP=tb_mul16) |
|-----|--------------------------------|------------------------------------------|
| 1   |                 pass           |                  FAIL - 216 loi          |
| 2   |                 pass           |                  FAIL - 131 loi          |
| 3   |                 fail           |                  FAIL - 151 loi          |
| 4   |                 fail           |                  FAIL - 307 loi          |
| 5   |                 pass           |                  FAIL - 74 loi           |

tb Smoke chưa kiểm tra ba tình huống sau:

- Bộ nhân đã tính xong nhưng bên ngoài chưa sẵn sàng nhận kết quả (Backpressure).
- Bộ nhân đang tính toán nhưng bên ngoài đã đưa yêu cầu phép nhân mới.
- Bộ nhân đã nhận dữ liệu nhưng bên ngoài lại thay đổi giá trị đầu vào a, b trong quá trình CALC.

Kết luận: tb Smoke chỉ phát hiện được 2/5 bản RTL có lỗi và bỏ sót 3/5 bản. Vì vậy, cần xây dựng Testbench mới để kiểm tra.

Sau khi bổ sung Driver, Scoreboard và Backpressure ngẫu nhiên, testbench đã phát hiện được cả 5/5 bản RTL có lỗi. RTL chính sau khi sửa vẫn PASS 308/308 phép nhân.
Backpressure giúp kiểm tra khả năng giữ kết quả và giao thức truyền nhận khi bên nhận chưa sẵn sàng. Khả năng phát hiện các bản RTL lỗi tăng từ 2/5 lên 5/5.
## Ban 1
- Dong LOI dau tien: LOI A1 t=1475000: khong giu ket qua.
- Kiem tra nao bat duoc: Scoreboard va A1 (75 lan vi pham A1).
- Tren dang song:
- Gia thuyet:
- Xac nhan:
## Ban 2

- Dong LOI dau tien: LOI A2 t=205000: sai giao thuc.
- Kiem tra nao bat duoc:Scoreboard, A2 (179 lan) va A3 (38 lan).
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 3

- Dong LOI dau tien:LOI A3 t=195000: sai do tre, age=16.
- Kiem tra nao bat duoc:Scoreboard va A3 (308 lan).
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 4

- Dong LOI dau tien:LOI t=385000: ket qua thu 2 p=0x0000008f, mong doi 0x00000000.
- Kiem tra nao bat duoc:Scoreboard (307 loi), khong co vi pham A1-A4.
- Tren dang song:
- Gia thuyet:
- Xac nhan:
## Ban 5

- Dong LOI dau tien: LOI A1 t=3845000: khong giu ket qua.
- Kiem tra nao bat duoc:Scoreboard va A1 (74 lan vi pham A1).
- Tren dang song:
- Gia thuyet:
- Xac nhan:
