# TECHNICAL SPECIFICATION v1.0
## Library Management System — Hệ thống Quản lý Thư viện

**Môn học:** Lập trình trực quan  
**Công nghệ:** C#, WPF (.NET 10), XAML, MVVM, SQL Server  
**Database library:** Microsoft.Data.SqlClient  
**Quản lý mã nguồn:** Git / GitHub  
**Thời gian thực hiện:** 3 tuần (21 ngày)  
**Thành viên:** 4 người

---

# 1. Mục đích tài liệu

Tài liệu này quy định những quy ước kỹ thuật chung mà cả nhóm cần tuân thủ trong quá trình phát triển.

Mục tiêu:

- Đảm bảo tất cả thành viên sử dụng cùng một kiến trúc.
- Tránh xung đột giữa các module khi tích hợp.
- Thống nhất cách tổ chức code, đặt tên và truy cập database.
- Giúp mỗi thành viên có thể phát triển module độc lập.
- Giảm thời gian sửa lỗi khi merge code.

**Nguyên tắc:** Mỗi thành viên có thể tự triển khai module của mình, nhưng phải tuân thủ các quy ước chung trong tài liệu này.

# 2. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Ngôn ngữ | C# |
| Framework | .NET 10 (`net10.0-windows`) |
| Desktop UI | WPF |
| Giao diện | XAML |
| Kiến trúc | MVVM |
| Database | Microsoft SQL Server |
| Database access | ADO.NET |
| SQL library | Microsoft.Data.SqlClient |
| Version control | Git / GitHub |
| UI styling | ResourceDictionary, Styles |

Không tự ý chuyển sang Entity Framework hoặc framework khác nếu chưa được cả nhóm thống nhất.

# 3. Cấu trúc Solution

Đề xuất sử dụng một WPF project duy nhất để đơn giản hóa việc tích hợp trong thời gian 3 tuần.

```text
LibraryManagement/
│
├── Models/
│   ├── Book.cs
│   ├── Category.cs
│   ├── Author.cs
│   ├── Publisher.cs
│   ├── Reader.cs
│   ├── LibraryCard.cs
│   ├── Employee.cs
│   ├── Loan.cs
│   └── LoanDetail.cs
│
├── Views/
│   ├── LoginView.xaml
│   ├── MainWindow.xaml
│   ├── DashboardView.xaml
│   ├── BooksView.xaml
│   ├── ReadersView.xaml
│   ├── CardsView.xaml
│   ├── LoansView.xaml
│   └── AccountsView.xaml
│
├── ViewModels/
│   ├── BaseViewModel.cs
│   ├── LoginViewModel.cs
│   ├── MainViewModel.cs
│   ├── DashboardViewModel.cs
│   ├── BooksViewModel.cs
│   ├── ReadersViewModel.cs
│   ├── CardsViewModel.cs
│   ├── LoansViewModel.cs
│   └── AccountsViewModel.cs
│
├── Services/
│   ├── DatabaseService.cs
│   ├── AuthService.cs
│   ├── BookService.cs
│   ├── ReaderService.cs
│   ├── CardService.cs
│   ├── LoanService.cs
│   └── AccountService.cs
│
├── Commands/
│   └── RelayCommand.cs
│
├── Resources/
│   ├── Colors.xaml
│   ├── Styles.xaml
│   └── Templates.xaml
│
├── Database/
│   ├── CreateDatabase.sql
│   └── SeedData.sql
│
├── Assets/
│   └── BookCovers/
│
├── docs/
│   └── TECHNICAL_SPECIFICATION.md
│
├── appsettings.json             (gitignored - lưu Connection String máy local)
├── appsettings.example.json     (commit mẫu cấu hình lên GitHub)
├── App.xaml
├── App.xaml.cs
└── MainWindow.xaml
```

Lưu ý:
- Không tạo thêm nhiều project riêng nếu chưa thực sự cần thiết.
- Mỗi module sử dụng chung `BaseViewModel`, `RelayCommand` và `DatabaseService`.
- Không tự ý đổi tên thư mục hoặc namespace chung.
- Không commit file `appsettings.json` lên GitHub; chỉ commit `appsettings.example.json`.

# 4. Quy ước kiến trúc MVVM

Ứng dụng phải tuân thủ cách phân chia trách nhiệm sau:

| Thành phần | Trách nhiệm |
|---|---|
| Model | Đại diện cho dữ liệu và đối tượng nghiệp vụ |
| View | Hiển thị giao diện XAML |
| ViewModel | Quản lý trạng thái, Binding và Command |
| Service | Xử lý nghiệp vụ và truy vấn database |
| Command | Đóng gói hành động từ giao diện |

Luồng xử lý chuẩn:

```text
User Interaction
       |
       v
      View
       |
       | Data Binding / Command
       v
   ViewModel
       |
       v
    Service
       |
       v
 DatabaseService
       |
       v
   SQL Server
```

**Các quy tắc bắt buộc:**

1. Không viết câu lệnh SQL trong View hoặc code-behind.
2. Không xử lý nghiệp vụ phức tạp trực tiếp trong XAML.
3. ViewModel không tự mở kết nối SQL Server.
4. Service chịu trách nhiệm xử lý nghiệp vụ và dữ liệu.
5. ViewModel sử dụng `INotifyPropertyChanged` thông qua `BaseViewModel`.
6. Danh sách dữ liệu Binding sử dụng `ObservableCollection<T>` khi cần cập nhật giao diện.

# 5. Quy ước C# và đặt tên

Sử dụng PascalCase cho class, property và method.

Sử dụng camelCase cho biến cục bộ và tham số.

| Thành phần | Quy ước | Ví dụ |
|---|---|---|
| Class | PascalCase | `BookService` |
| Property | PascalCase | `BookName` |
| Method | PascalCase | `GetAllBooks()` |
| Local variable | camelCase | `bookList` |
| Parameter | camelCase | `bookId` |
| Interface | I + PascalCase | `IBookService` |
| Private field | _camelCase | `_bookService` |

Quy tắc bổ sung:

- Một class nên tập trung vào một trách nhiệm chính.
- Không đặt tên class hoặc method quá chung chung như `Data`, `Process`, `Handle`.
- Hạn chế viết tắt nếu không thực sự cần thiết.
- Không để code thừa hoặc đoạn code đã bị comment dài hạn trong bản merge chính.

# 6. Quy ước Model

Các module phải sử dụng chung Model. Thuộc tính trong Model dùng **tiếng Việt không dấu PascalCase** khớp trực tiếp với tên cột trong SQL Server (như `Employee.cs`).

Ví dụ:

```csharp
public class Book
{
    public int MaSach { get; set; }
    public string? ISBN { get; set; }
    public string TenSach { get; set; } = string.Empty;
    public int? NamXuatBan { get; set; }
    public decimal GiaBia { get; set; }
    public int SoLuongTong { get; set; }
    public int SoLuongCon { get; set; }
    public string? ViTriKe { get; set; }
    public string? HinhAnh { get; set; }
    public int MaTheLoai { get; set; }
    public int MaNXB { get; set; }
}
```

Các Model dự kiến:

| Model | Module | Bảng SQL |
|---|---|---|
| Employee | Tài khoản nhân viên | `NGUOIDUNG` |
| Book | Kho sách | `SACH` |
| Category | Danh mục | `THELOAI` |
| Author | Danh mục | `TACGIA` |
| Publisher | Danh mục | `NXB` |
| Reader | Độc giả | `DOCGIA` |
| LibraryCard | Thẻ thư viện | `THETHUVIEN` |
| Loan | Mượn/Trả | `PHIEUMUON` |
| LoanDetail | Chi tiết phiếu mượn | `CHITIET_PHIEUMUON` |
| Fine | Tiền phạt | `PHIEUPHAT` |

Tên thuộc tính và kiểu dữ liệu phải khớp với database schema `LibraryManagementDB` đã được cả nhóm duyệt.

Không tự ý tạo một class `Book` khác trong module của mình.

# 7. Quy ước Database

## 7.1. Quy tắc chung

- Sử dụng SQL Server.
- Tên bảng thống nhất theo schema do nhóm duyệt.
- Mỗi bảng cần có Primary Key.
- Khóa ngoại phải thể hiện đúng quan hệ giữa các bảng.
- Dữ liệu nhập từ người dùng phải được truyền bằng SQL Parameters.
- Không nối chuỗi dữ liệu người dùng trực tiếp vào câu SQL.

## 7.2. Schema chính thức (`LibraryManagementDB`)

| Nhóm | Bảng |
|---|---|
| Tài khoản | `NGUOIDUNG` |
| Kho sách | `SACH`, `THELOAI`, `TACGIA`, `SACH_TACGIA`, `NXB` |
| Độc giả | `DOCGIA`, `THETHUVIEN` |
| Mượn/Trả | `PHIEUMUON`, `CHITIET_PHIEUMUON` |
| Tiền phạt | `PHIEUPHAT` |

Các quy tắc thiết kế đã thống nhất:

- Một cuốn sách có thể có nhiều tác giả → dùng bảng trung gian `SACH_TACGIA(MaSach, MaTacGia)`.
- Quản lý số lượng theo đầu sách bằng 2 cột `SoLuongTong` và `SoLuongCon` trong bảng `SACH` (không tạo bảng `CUONSACH` cho từng bản sao vật lý).
- Một phiếu mượn có thể có nhiều đầu sách qua bảng `CHITIET_PHIEUMUON(MaPhieuMuon, MaSach)` (khóa chính ghép). Cột `TrangThai` (`DangMuon`, `DaTra`, `HuHong`, `Mat`) và `NgayTraThucTe` đặt ở `CHITIET_PHIEUMUON` để hỗ trợ trả lẻ từng cuốn.
- Tiền phạt lưu ở bảng `PHIEUPHAT` với khóa ngoại ghép `(MaPhieuMuon, MaSach)` tham chiếu tới `CHITIET_PHIEUMUON` để truy vết theo từng cuốn sách trả trễ (`TraTre`), hư hỏng (`HuHong`) hoặc mất (`MatSach`).
- Vai trò tài khoản `NGUOIDUNG.VaiTro`: `Admin`, `ThuThu`.
- Trạng thái thẻ thư viện `THETHUVIEN.TrangThai`: `HoatDong`, `Khoa`, `HetHan`.
- Trạng thái phiếu mượn `PHIEUMUON.TrangThai`: `DangMuon`, `DaTra`, `QuaHan`.

## 7.3. DatabaseService

Toàn bộ module sử dụng chung một `DatabaseService`.

Các chức năng cơ bản:

- Mở kết nối database.
- Thực thi câu lệnh SELECT.
- Thực thi INSERT, UPDATE, DELETE.
- Hỗ trợ SQL Parameters.
- Hỗ trợ SQL Transaction.

Ví dụ cách gọi SQL an toàn:

```csharp
string query = """
    SELECT *
    FROM SACH
    WHERE MaSach = @BookId
    """;

var parameters = new[]
{
    new SqlParameter("@BookId", bookId)
};
```

Không viết:

```csharp
string query = "SELECT * FROM SACH WHERE MaSach = "
               + bookId;
```

## 7.4. Transaction trong nghiệp vụ mượn/trả

Khi lập phiếu mượn, các thao tác sau phải nằm trong cùng một transaction:

1. Tạo phiếu mượn.
2. Thêm các chi tiết phiếu mượn.
3. Kiểm tra số lượng sách còn lại.
4. Trừ số lượng tồn kho.

Nếu bất kỳ thao tác nào thất bại, phải rollback toàn bộ.

Tương tự, khi trả sách cần thống nhất cách cập nhật trạng thái trả và số lượng tồn kho để tránh cộng kho nhiều lần.

# 8. Quy ước Service và giao tiếp giữa các module

Tất cả Service tuân theo cùng một cấu trúc (lấy theo `AuthService.cs`):

1. **Khởi tạo:** Nhận `DatabaseService` qua constructor (`public XxxService(DatabaseService dbService)`). Không tự `new DatabaseService()` hay mở `SqlConnection` trực tiếp.
2. **Interface:** Không bắt buộc tách `IXxxService` trong phạm vi 3 tuần (chỉ tách khi thực sự cần).
3. **Method bất đồng bộ (`*Async`) và kiểu trả về chuẩn:**
   - Lấy danh sách: `Task<List<T>>` (không có dữ liệu trả list rỗng).
   - Lấy 1 bản ghi / đăng nhập: `Task<T?>` (không tìm thấy trả `null`).
   - Thêm / Sửa / Xóa / Nghiệp vụ có validate: `Task<(bool Success, string Message)>`.
4. **Cách viết SQL & mapping:**
   - Viết SQL bằng raw string literal (`"""..."""`) và luôn truyền tham số qua `SqlParameter[]`.
   - Tách hàm `private static Model MapRowToModel(DataRow row)` để tái sử dụng giữa các hàm truy vấn.
   - Nghiệp vụ tác động nhiều bảng (lập phiếu mượn, trả sách, trừ/cộng kho) bắt buộc dùng `DatabaseService.ExecuteTransactionAsync`.
5. **Xử lý lỗi:** Không nuốt lỗi im lặng. Lỗi nghiệp vụ/validation trả `(false, "Thông báo rõ ràng")`; lỗi SQL/hệ thống để exception nổi lên hoặc bắt tại ViewModel để hiển thị thông báo.

Ví dụ mẫu:

```csharp
public class BookService
{
    private readonly DatabaseService _dbService;

    public BookService(DatabaseService dbService)
    {
        _dbService = dbService;
    }

    public async Task<List<Book>> GetAllBooksAsync() { /* ... */ }
    public async Task<Book?> GetBookByIdAsync(int maSach) { /* ... */ }
    public async Task<(bool Success, string Message)> AddBookAsync(Book book) { /* ... */ }
    public async Task<(bool Success, string Message)> UpdateBookAsync(Book book) { /* ... */ }
    public async Task<(bool Success, string Message)> DeleteBookAsync(int maSach) { /* ... */ }

    private static Book MapRowToModel(DataRow row) { /* ... */ }
}
```

**Nguyên tắc giao tiếp:**

- Không truy cập trực tiếp ViewModel của module khác.
- Không gọi SQL trực tiếp từ module khác.
- Khi cần dữ liệu của module khác, gọi Service hoặc phương thức nghiệp vụ đã thống nhất.
- Không thay đổi chữ ký phương thức chung mà không thông báo cho thành viên liên quan.

# 9. Quy ước Git / GitHub

## 9.1. Các nhánh

```text
main
  |
  └── dev
       |
       ├── feature/auth
       ├── feature/books
       ├── feature/readers
       └── feature/loans
```

| Branch | Mục đích |
|---|---|
| main | Phiên bản ổn định để demo/nộp |
| dev | Nhánh tích hợp chung |
| feature/auth | Đăng nhập, tài khoản |
| feature/books | Kho sách |
| feature/readers | Độc giả, thẻ |
| feature/loans | Mượn, trả, thống kê |

## 9.2. Quy tắc commit

Sử dụng các tiền tố:

| Prefix | Ý nghĩa |
|---|---|
| feat | Thêm chức năng |
| fix | Sửa lỗi |
| refactor | Tái cấu trúc code |
| style | Chỉnh sửa giao diện/format |
| docs | Cập nhật tài liệu |
| test | Thêm hoặc sửa kiểm thử |

Ví dụ:

```text
feat: add book CRUD
fix: correct loan quantity update
refactor: separate database service
style: update sidebar layout
docs: update ERD diagram
```

## 9.3. Quy trình làm việc

1. Pull nhánh `dev` mới nhất.
2. Tạo hoặc cập nhật branch feature của mình.
3. Phát triển và kiểm thử module.
4. Commit code với nội dung rõ ràng.
5. Push branch lên GitHub.
6. Tạo Pull Request vào `dev`.
7. Nhóm trưởng hoặc thành viên được phân công review.
8. Merge sau khi kiểm tra thành công.

**Không commit trực tiếp vào `main`.**

# 10. Phân chia trách nhiệm

| Thành viên | Module | Trách nhiệm chính |
|---|---|---|
| Đỗ Hoàng Anh Tú | Kiến trúc & Auth | Solution, Git, MVVM, MainWindow, đăng nhập, tài khoản, phân quyền |
| Phạm Quang Bôn | Kho sách | CRUD sách, danh mục, ảnh bìa, tìm kiếm, UI/UX |
| Trịnh Gia Huy | Độc giả & Thẻ | CRUD độc giả, thẻ thư viện, điều kiện mượn, lịch sử, validation |
| Hoàng | Mượn/Trả & Thống kê | Phiếu mượn, Transaction, trả sách, tiền phạt, Dashboard, xuất báo cáo |

Các Model, Service và Database schema dùng chung phải được thống nhất trước khi từng module triển khai độc lập.

# 11. Quy trình tích hợp và kiểm thử

Không chờ đến tuần 3 mới tích hợp.

Các mốc đề xuất:

- Ngày 1–2: Tạo Solution, ERD, database và quy chuẩn chung.
- Ngày 3–4: Chạy thử CRUD mẫu và kết nối database.
- Ngày 5–7: Tích hợp các module cơ bản.
- Ngày 8–10: Tích hợp tìm kiếm, điều kiện mượn và lập phiếu.
- Ngày 11–14: Tích hợp trả sách, tiền phạt và Dashboard.
- Ngày 15–21: Kiểm thử, sửa lỗi, báo cáo và chuẩn bị bảo vệ.

## Luồng kiểm thử chính

1. Đăng nhập bằng tài khoản nhân viên.
2. Tạo hồ sơ độc giả.
3. Cấp thẻ thư viện.
4. Thêm sách vào kho.
5. Lập phiếu mượn nhiều sách.
6. Kiểm tra số lượng tồn kho sau khi mượn.
7. Trả sách và tính tiền phạt nếu quá hạn.
8. Kiểm tra Dashboard cập nhật dữ liệu.

# 12. Các quy tắc bắt buộc trước khi merge

- [ ] Code build thành công.
- [ ] Không có lỗi XAML hoặc Binding nghiêm trọng.
- [ ] Không có truy vấn SQL trong View/code-behind.
- [ ] Sử dụng đúng Model chung.
- [ ] Không tự ý sửa database schema.
- [ ] Không để lộ connection string hoặc thông tin đăng nhập.
- [ ] Các thao tác dữ liệu có xử lý lỗi.
- [ ] Không làm hỏng chức năng của module khác.
- [ ] Đã kiểm tra chức năng trước khi tạo Pull Request.

# 13. Những nội dung đã thống nhất

1. **ERD và schema:** Thống nhất tên bảng, tên cột, kiểu dữ liệu theo danh sách bảng tại Mục 7.2.
2. **Quản lý số lượng sách:** Quản lý theo đầu sách (`SoLuongTong`, `SoLuongCon`), không tách bảng `CuonSach` vật lý.
3. **Quy tắc mượn sách:** Mỗi độc giả mượn tối đa **3 cuốn/lần** (tính cả sách đang mượn chưa trả), thời hạn mượn mặc định **14 ngày**, thẻ thư viện còn hạn và không có sách quá hạn.
4. **Công thức tính tiền phạt:** Phạt quá hạn **5.000 VNĐ/cuốn/ngày**; phạt mất hoặc hư hỏng sách **100% giá bìa**.
5. **Chữ ký phương thức Service:** Các Service dùng chung phương thức bất đồng bộ (`*Async`) qua `DatabaseService` (`ExecuteQueryAsync`, `ExecuteNonQueryAsync`, `ExecuteTransactionAsync`).
6. **Cách lưu ảnh bìa sách:** Lưu file ảnh trong thư mục `Assets/BookCovers/` và lưu đường dẫn tương đối trong database.
7. **Quyền hạn tài khoản:** **Admin** có toàn quyền (gồm quản lý tài khoản nhân viên và xóa dữ liệu); **Thủ thư** thao tác nghiệp vụ sách, độc giả, mượn/trả, xem Dashboard (ẩn menu quản lý tài khoản và không được xóa dữ liệu).

---

**Phiên bản:** 1.0  
**Trạng thái:** Approved v1.0  
**Nguyên tắc cập nhật:** Mọi thay đổi ảnh hưởng đến Model, Database, Service hoặc kiến trúc phải được thông báo và thống nhất trước khi áp dụng.