# Dữ liệu và kịch bản demo MovieWeb

## Chuẩn bị

1. Chạy **toàn bộ** `script.sql`, rồi **toàn bộ** `seed-data.sql` trong SSMS, lưu/mở file bằng UTF-8.
2. Cả hai script và `src/java/util/DBContext.java` dùng database **MovieDB**. Kiểm tra lại server, cổng và tài khoản kết nối trên máy chạy ứng dụng.
3. Tự cung cấp một video MP4 mà bạn có quyền sử dụng, phát được trên trình duyệt, đặt tại **`C:/MovieVideos/demo-full.mp4`**. Các tập mẫu dùng chung video này để demo phát, tua và chuyển tập. Seed không tải hoặc tạo video. Có thể dùng thư mục dự phòng `<catalina.base>/movieweb-videos/` nếu Tomcat không đọc được thư mục trên.
4. **Không tạo `demo-full-missing.mp4`**: phim “Thiếu file video” dùng tên này để demo lỗi media.
5. Build và chạy ứng dụng. Mở hai trình duyệt/hồ sơ riêng để đăng nhập admin và user/staff đồng thời.

Seed tạo **19 tài khoản, 38 phim; 36 phim được duyệt**, bao phủ mọi thể loại có trong `script.sql`. Các tên phim/nội dung đều là dữ liệu hư cấu. Những phim có poster dùng ảnh có sẵn trong project; phim “Chưa có poster và diễn viên” cố ý không có poster, mô tả và diễn viên. Seed không sửa code hoặc che các lỗi giao diện mà dữ liệu biên có thể làm lộ ra.

## Tài khoản

Mật khẩu chung: **`Demo@123`**. Email của tài khoản không phải STAFF là `<username>@example.test`; STAFF không có email/họ tên.

| Tài khoản | Quyền, trạng thái | Dùng để demo |
|---|---|---|
| `mw_demo_admin` | ADMIN, ACTIVE | Quản trị, duyệt phim, quản lý tài khoản |
| `mw_demo_admin_spare` | ADMIN, ACTIVE | Admin thứ hai; thử cấm/xóa admin khác mà không mất tài khoản chính |
| `mw_demo_staff` | STAFF, ACTIVE | Chức năng staff, so sánh quyền với admin |
| `mw_demo_user` | USER, ACTIVE | Có phim đã lưu, yêu thích, lịch sử và đánh giá |
| `mw_demo_empty` | USER, ACTIVE | Hộp phim, lịch sử, đánh giá ban đầu trống |
| `mw_demo_review_a`, `mw_demo_review_b` | USER, ACTIVE | Nhiều người đánh giá cùng phim |
| `mw_demo_action` | USER, ACTIVE | Cấm, hủy cấm, vô hiệu hóa, xóa; có một phim chờ duyệt đã lưu |
| `mw_demo_selfdelete` | USER, ACTIVE | Tự xóa tài khoản có dữ liệu liên quan |
| `mw_demo_staff_action` | STAFF, ACTIVE | Đổi mật khẩu, dừng/kích hoạt, xóa staff |
| `mw_demo_user_banned` | USER, BANNED | Thông báo bị cấm, hủy cấm |
| `mw_demo_user_disabled` | USER, DISABLED | Đăng nhập bị từ chối, email bị chặn đăng ký lại |
| `mw_demo_user_deleted` | USER, DELETED | Không đăng nhập được; có thể dùng lại tên/email để đăng ký |
| `mw_demo_staff_banned` | STAFF, BANNED | Thông báo staff bị dừng, kích hoạt lại |
| `mw_demo_staff_disabled`, `mw_demo_staff_deleted` | STAFF, DISABLED / DELETED | Hiển thị và từ chối đăng nhập ở các trạng thái có trong schema |
| `mw_demo_admin_banned`, `mw_demo_admin_disabled`, `mw_demo_admin_deleted` | ADMIN, BANNED / DISABLED / DELETED | Hiển thị, đăng nhập và trạng thái của admin |

Các trạng thái STAFF/DISABLED được seed để quan sát dữ liệu cũ/biên; giao diện hiện tại không cho thao tác vô hiệu hóa STAFF. Không coi việc seed được một trạng thái là ứng dụng có đầy đủ thao tác chuyển đến/ra trạng thái đó.

## Phim và dữ liệu liên quan

Seed in hai bảng kết quả chứa **UserKey/UserId** và **MovieKey/MovieId**. Key là số trong seed, **không phải ID thật**; dùng ID thật khi mở `/movie?id=...`, `/watch?id=...&ep=...` hoặc form quản trị. Có thể tìm ID lại bằng truy vấn:

```sql
USE MovieDB;
SELECT MovieId, Title, IsSeries, IsApproved, ReleaseStatus, Producer
FROM dbo.Movie WHERE LEFT(Title, 10) = N'[DemoFull]'
ORDER BY MovieId;
SELECT UserId, Username, Role, AccountStatus
FROM dbo.Users WHERE LEFT(Username, 8) = 'mw_demo_'
ORDER BY UserId;
```

| MovieKey | Dữ liệu | Kịch bản |
|---|---|---|
| 1–16 | 16 phim lẻ được duyệt | Phân trang phim lẻ, tìm kiếm, bộ lọc |
| 17–32 | 16 phim bộ được duyệt | Phân trang phim bộ; đủ sắp/đang/đã chiếu; 0, 3 hoặc 5 tập |
| 17 | Phim bộ sắp chiếu, 0 tập | Chi tiết vẫn xem được, trang xem trả 404 |
| 18 | Phim bộ đang chiếu, 5 tập | Chuyển tập, lịch sử đang ở tập 2 |
| 19 | Phim bộ hoàn thành, 3 tập | Lịch sử đang ở tập 3 |
| 33–34 | Phim lẻ/bộ chờ duyệt, có tập | Duyệt, bỏ duyệt; không công khai trước khi duyệt |
| 35 | Phim có tập trỏ tới file cố ý thiếu | Trang xem có player; yêu cầu file video trả 404 |
| 36 | Phim bộ đang chiếu nhưng chưa có tập | Trang xem trả 404; sau upload tập có thể xem |
| 37 | Không poster, mô tả, diễn viên | Trạng thái thiếu thông tin và bố cục hiển thị |
| 38 | Tiêu đề dài | Xuống dòng, bố cục card/chi tiết |

Hai phim từ BaseKey 16 (MovieKey 16 và 32) chứa `O'Brien <bản mẫu> & bạn bè`: kiểm tra dấu nháy, ký tự đặc biệt và hiển thị dạng văn bản. Đây là chuỗi bình thường, không phải mã HTML cần thực thi.

## Checklist demo

### Khách, đăng nhập và phân quyền

- Chưa đăng nhập: xem trang chủ, tìm kiếm, chi tiết, phim có tập; mở hộp phim/lịch sử/quản trị sẽ chuyển đến đăng nhập. Lịch sử chỉ lưu khi đăng nhập.
- Đăng nhập từng quyền bằng username; thử email với USER/ADMIN. STAFF dùng username vì không có email.
- Sai mật khẩu, tài khoản không tồn tại, BANNED, DISABLED và DELETED: kiểm tra thông báo; DELETED được xử lý như tài khoản không tồn tại.
- USER mở `/admin` nhận 404 theo code hiện tại. STAFF mở `/admin/staff` nhận 403; STAFF không có quyền xóa phim hoặc đổi mật khẩu staff khác.
- ADMIN không tự cấm/xóa chính mình qua màn quản lý. Dùng admin dự phòng để thử thao tác lên admin khác.

### Đăng ký, hồ sơ và quản lý tài khoản

- Đăng ký mới bằng tên/email chưa có; thử tên ngắn, ký tự không hợp lệ, email sai, thiếu họ tên, mật khẩu ngắn và xác nhận không khớp.
- Thử tên `mw_demo_user` và email `mw_demo_user@example.test`: trùng danh tính. Email `mw_demo_user_disabled@example.test` phải bị chặn đăng ký.
- Dùng `mw_demo_user_deleted` / `mw_demo_user_deleted@example.test` để đăng ký lại: danh tính DELETED được phép tái sử dụng. Thao tác này làm seed không còn chạy lại nguyên trạng; xem phần cuối.
- Sửa hồ sơ USER: hợp lệ, trùng tên/email, tên/họ tên/email sai; STAFF chỉ đổi username.
- Cấm/hủy cấm `mw_demo_action`; vô hiệu hóa/xóa thực hiện cuối. Mở sẵn phiên USER ở trình duyệt khác, thao tác cấm từ admin rồi tải lại trang để quan sát phiên bị hủy.
- Đổi mật khẩu `mw_demo_staff_action`: phiên STAFF đang mở phải đăng nhập lại, mật khẩu cũ không dùng được. Thử mật khẩu mới ngắn, rồi mật khẩu hợp lệ; tiếp tục dừng/kích hoạt/xóa staff.
- `mw_demo_selfdelete` có thư viện, lịch sử và đánh giá: tự xóa sẽ đổi trạng thái thành DELETED và thoát phiên. Code hiện tại xóa mềm, không xóa vật lý các bản ghi liên quan.

### Danh sách, tìm kiếm và bộ lọc

- Tìm `DemoFull` hoặc `Hanh trinh`: có nhiều trang; tìm `Binh minh` để thử tìm không dấu. Tìm chuỗi không có, ví dụ `khongco_987654`, để thử kết quả rỗng.
- Tìm kiếm thường: 6 phim/trang. Nâng cao và danh mục phim lẻ/bộ: 12 phim/trang; mỗi loại có hơn 12 phim. Lọc Hành Động cũng có nhiều trang.
- Thử năm 2001–2016, phim lẻ/bộ, trạng thái và các nhóm hình thức, xuất xứ, yếu tố. Mỗi thể loại trong schema có ít nhất một phim được duyệt.
- Producer có ba giá trị `MovieWeb Demo Full / Việt`, `/ Nhật`, `/ Âu Mĩ`; thử `Viet` không dấu và kết hợp nhiều bộ lọc.
- Kết hợp `Phim lẻ` + `upcoming` trả rỗng: schema không cho phim lẻ sắp chiếu. Thử năm `abc`, trước 1900, trạng thái/genre sai để nhận lỗi bộ lọc.
- Thử `page=0`, `page=abc`, `page=999`: code giới hạn về trang hợp lệ. Kiểm tra bộ lọc vẫn được giữ khi chuyển trang.
- Trang quản trị có cả hai phim chờ duyệt; trang công khai không có. ViewCount và CreatedAt khác nhau để quan sát thứ tự thống kê/phim mới.

### Xem phim, đánh giá, thư viện và lịch sử

- `mw_demo_user`: đã yêu thích MovieKey 1 và 18, chỉ lưu 19 và 17; những phim còn lại chưa lưu. Thử thêm/bỏ lưu, thêm/bỏ yêu thích và tải lại trang.
- `mw_demo_empty`: cả lịch sử và hộp phim trống. Xem một tập rồi quay lại kiểm tra có bản ghi mới.
- MovieKey 1 ban đầu có 3 đánh giá **5, 2, 3**, hiển thị trung bình **3.3**. USER chính đã đánh giá 5; đổi điểm để kiểm tra cập nhật thay vì thêm lượt mới.
- MovieKey 2 có 2 đánh giá **1, 4**, trung bình **2.5**; USER chính chưa đánh giá. MovieKey 4 chưa có lượt đánh giá.
- Lịch sử USER chính theo thứ tự: 18 (2 giờ trước), 19 (24 giờ), 1 (72 giờ). Xem tập mới của 18 cập nhật bản ghi cũ; mỗi user/phim chỉ có một dòng lịch sử.
- Mở nhiều tập của cùng phim trong một phiên: lượt xem tăng một lần/phim/phiên. Phiên mới có thể tăng tiếp.
- `mw_demo_action` lưu phim chờ duyệt 34: bị ẩn khỏi hộp phim cho đến khi được duyệt; bỏ duyệt làm ẩn trở lại.
- Thử phim không tồn tại, ID không phải số, tập `999` hoặc `abc`, phim sắp chiếu/chưa có tập và phim thiếu file media.
- Với video thật: phát, tạm dừng, tua; kiểm tra request Range trả 206. Range không hợp lệ phải trả 416. Seed không thể tự kiểm tra codec/khả năng phát của video bạn cung cấp.

### Thêm, sửa, duyệt, upload và xóa phim

- Dùng phim chờ duyệt 33–34 để sửa, duyệt và bỏ duyệt; quan sát trang công khai thay đổi. STAFF cũng có luồng duyệt phim theo code hiện tại.
- Thêm phim với tên/năm/trạng thái/thể loại hợp lệ; thử tên rỗng/quá dài, năm sai, producer quá dài, sai thể loại và chọn phim lẻ sắp chiếu.
- Upload poster JPG/PNG/WebP hợp lệ; thử nội dung không phải ảnh, file quá 5 MB. Upload video MP4/WebM/MKV, nhiều file một lần; thử đuôi không hợp lệ và số tập 0/không phải số.
- Dùng 34 để upload lại cùng số tập (cập nhật), thêm tập, xóa tập có trong lịch sử. Upload thực tế tạo file riêng trong thư mục Tomcat.
- Các tập mẫu dùng chung một file; xóa tập mẫu không nên xóa file video đang được nhiều tập tham chiếu. Thử xóa file upload cuối cùng bằng một phim/tập bạn tạo qua giao diện.
- ADMIN xóa một phim có thư viện, đánh giá, tập và lịch sử, ví dụ MovieKey 1; kiểm tra dữ liệu con được xử lý. STAFF thử xóa phim phải bị từ chối.
- Gửi POST thiếu/sai CSRF ở các luồng có kiểm tra token phải bị từ chối. Đây là thao tác kiểm thử request, seed không tự tạo được tình huống HTTP này.

## Chạy lại và chuẩn bị buổi demo tiếp theo

Chạy lại khi chưa thay đổi dữ liệu mẫu không tạo thêm bản ghi trùng. Seed có transaction; lỗi ở giữa sẽ rollback toàn bộ dữ liệu được thêm trong lần đó. Không tự reset mật khẩu, trạng thái, số lượt xem hoặc dữ liệu người dùng đã sửa.

Nếu tài khoản mẫu đổi username/email/password/quyền/trạng thái, phim mẫu đổi loại/trạng thái/producer, hoặc xuất hiện danh tính trùng, seed sẽ báo lỗi thay vì ghi đè. Khi chỉ duyệt phim, xem, đánh giá hoặc sửa thông tin khác, seed giữ dữ liệu hiện có, nhưng sẽ bổ sung lại những liên kết/tập/lịch sử mẫu đã bị xóa. Vì vậy **chạy lại seed không phải khôi phục nguyên trạng**.

Để lặp buổi demo: dùng database dành riêng cho demo và sao lưu sau khi chạy schema + seed lần đầu; khôi phục bản sao đó khi cần. Trên database mới, chạy lại schema + seed. Tự chuẩn bị lại các file media nếu đã bị thay đổi; sao lưu database không chứa file video/poster ngoài database. Không xóa database đang có dữ liệu thật để reset demo.

Đây là bộ dữ liệu và checklist cho các nhánh nghiệp vụ hiện tại. Lỗi mất kết nối database, quyền ghi ổ đĩa, hết dung lượng, upload bị gián đoạn, đồng thời nhiều request và mọi biến thể dữ liệu đầu vào cần kiểm thử riêng bằng môi trường/request tương ứng; seed SQL không mô phỏng toàn bộ những lỗi đó.
