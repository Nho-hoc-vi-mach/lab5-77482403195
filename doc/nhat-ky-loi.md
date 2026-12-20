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
- Kiem tra nao bat duoc: Assertion A1 va Scoreboard. Tong cong 291 loi, trong do co 75 lan vi pham A1.
- Tren dang song:
- Gia thuyet:Dong 44 trong mul16_l1.sv thieu dieu kien if (resp_ready) khi chuyen tu DONE ve IDLE.
- Xac nhan: So sanh voi RTL dung bang diff. Gui 308 yeu cau nhung chi nhan 233 ket qua, mat 75 ket qua. Nguyen nhan la FSM thoat DONE ma khong cho resp_ready.
## Ban 2

- Dong LOI dau tien: LOI A2 t=205000: sai giao thuc.
- Kiem tra nao bat duoc: Assertion A2, A3 va Scoreboard. Tong cong 348 loi, trong do co 179 loi A2 va 38 loi A3.
- Tren dang song:
- Gia thuyet: Dieu kien gan req_ready trong mul16_l2.sv bi sai, su dung state != CALC thay vi state == IDLE. DUT bao san sang nhan yeu cau khi dang tra ket qua.
- Xac nhan: Doi chieu RTL bang diff. Gui 308 yeu cau nhung chi nhan 139 ket qua, thieu 169 ket qua. Mo phong FAIL voi 348 loi.

## Ban 3

- Dong LOI dau tien:LOI A3 t=195000: sai do tre, age=16.
- Kiem tra nao bat duoc: Assertion A3 va Scoreboard. Tong cong 459 loi, trong do co 308 loi A3 va 151 loi Scoreboard..
- Tren dang song:
- Gia thuyet:Hang so LAST trong mul16_l3.sv bi gan W-2 thay vi W-1, lam bo nhan chi xu ly 15 bit va bo qua bit 15 cua b.
- Xac nhan:Doi chieu RTL bang diff. Phep nhan 3 x 32769 cho ket qua 0x00000003 thay vi 0x00018003. Mo phong FAIL voi 459 loi.

## Ban 4

- Dong LOI dau tien:LOI t=385000: ket qua thu 2 p=0x0000008f, mong doi 0x00000000.
- Kiem tra nao bat duoc: Scoreboard. Tong cong 307 loi. Cac Assertion A1-A4 khong phat hien loi.
- Tren dang song:
- Gia thuyet:File mul16_l4.sv thieu lenh acc <= '0' khi nhan yeu cau moi, lam ket qua cac phep nhan bi cong don.
- Xac nhan:Doi chieu RTL bang diff. Phep nhan 13 x 11 cho ket qua 143, phep nhan 0 x 0 tiep theo van cho ket qua 143. Mo phong FAIL voi 307 loi.
## Ban 5

- Dong LOI dau tien: LOI A1 t=3845000: khong giu ket qua.
- Kiem tra nao bat duoc: Assertion A1 va Scoreboard. Tong cong 148 loi, trong do co 74 loi A1 va 74 loi Scoreboard.
- Tren dang song:
- Gia thuyet: Dieu kien khoi tao Datapath trong mul16_l5.sv su dung state != CALC thay vi state == IDLE, lam thanh ghi acc bi xoa khi FSM dang o trang thai DONE.
- Xac nhan:Doi chieu RTL bang diff. Khi req_valid=1 trong trang thai DONE, acc co the bi xoa ve 0 truoc khi ket qua duoc chap nhan. Mo phong FAIL voi 148 loi.
