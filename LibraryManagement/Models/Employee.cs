using System;
using System.Collections.Generic;
using System.Text;

namespace LibraryManagement.Models
{
    public class Employee
    {
        public int MaNguoiDung { get; set; }
        public string TenDangNhap { get; set; } = string.Empty;
        public string MatKhauHash { get; set; } = string.Empty;
        public string HoTen { get; set; } = string.Empty;
        public string? Email { get; set; }
        public string? SoDienThoai { get; set; }
        public string VaiTro { get; set; } = string.Empty;
        public bool TrangThai { get; set; }
    }
}
