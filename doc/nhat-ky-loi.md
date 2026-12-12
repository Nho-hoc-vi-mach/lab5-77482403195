# Nhat ky loi Lab 5

## Loi trong rtl/mul16.sv (buoc 2)

- Smoke test (make sim):
- tb_mul16 (make sim TB_TOP=tb_mul16), dong LOI dau tien:
- Tren dang song: phep nhan nao, thoi diem, tin hieu nao khac voi dac ta:
- Vi sao smoke test khong thay:
- Dong RTL sai va cach sua:

## 5 ban RTL cua giang vien

| Ban | Smoke test (make bug N=..) | tb_mul16 (make bug N=.. TB_TOP=tb_mul16) |
|-----|--------------------------------|------------------------------------------|
| 1   |                 pass           |                                 |
| 2   |                 pass           |                                 |
| 3   |                 fail           |                                          |
| 4   |                 fail           |                                          |
| 5   |                 pass           |                                          |

tb Smoke chưa kiểm tra ba tình huống sau:

- Bộ nhân đã tính xong nhưng bên ngoài chưa sẵn sàng nhận kết quả (Backpressure).
- Bộ nhân đang tính toán nhưng bên ngoài đã đưa yêu cầu phép nhân mới.
- Bộ nhân đã nhận dữ liệu nhưng bên ngoài lại thay đổi giá trị đầu vào a, b trong quá trình CALC.

Kết luận: tb Smoke chỉ phát hiện được 2/5 bản RTL có lỗi và bỏ sót 3/5 bản. Vì vậy, cần xây dựng Testbench mới để kiểm tra.
## Ban 1

- Dong LOI dau tien:
- Kiem tra nao bat duoc (scoreboard / A1 / A2 / A3 / A4):
- Tren dang song: thoi diem, tin hieu sai, gia tri:
- Gia thuyet (dong RTL nao sai, vi sao):
- Xac nhan:

## Ban 2

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 3

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 4

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 5

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:
