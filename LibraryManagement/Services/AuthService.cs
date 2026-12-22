using System.Data;
using LibraryManagement.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.SqlClient;

namespace LibraryManagement.Services
{
    public class AuthService
    {
        private readonly DatabaseService _dbService;
        private readonly PasswordHasher<Employee> _passwordHasher = new();

        public static Employee? CurrentUser { get; private set; }

        public AuthService(DatabaseService dbService)
        {
            _dbService = dbService;
        }

        public async Task<Employee?> LoginAsync(string username, string password)
        {
            const string query = """
                SELECT MaNguoiDung, TenDangNhap, MatKhauHash, HoTen, Email, SoDienThoai, VaiTro, TrangThai
                FROM NguoiDung
                WHERE TenDangNhap = @Username AND TrangThai = 1
                """;

            var parameters = new[]
            {
                new SqlParameter("@Username", username.Trim())
            };

            DataTable result = await _dbService.ExecuteQueryAsync(query, parameters);
            if (result.Rows.Count == 0)
                return null;

            DataRow row = result.Rows[0];
            var user = new Employee
            {
                MaNguoiDung = Convert.ToInt32(row["MaNguoiDung"]),
                TenDangNhap = row["TenDangNhap"].ToString() ?? string.Empty,
                MatKhauHash = row["MatKhauHash"].ToString() ?? string.Empty,
                HoTen = row["HoTen"].ToString() ?? string.Empty,
                Email = row["Email"] as string,
                SoDienThoai = row["SoDienThoai"] as string,
                VaiTro = row["VaiTro"].ToString() ?? string.Empty,
                TrangThai = Convert.ToBoolean(row["TrangThai"])
            };

            var verifyResult = _passwordHasher.VerifyHashedPassword(user, user.MatKhauHash, password);
            if (verifyResult == PasswordVerificationResult.Failed)
                return null;

            if (verifyResult == PasswordVerificationResult.SuccessRehashNeeded)
            {
                await UpdatePasswordHashAsync(user.MaNguoiDung, _passwordHasher.HashPassword(user, password));
            }

            user.MatKhauHash = string.Empty;
            CurrentUser = user;
            return user;
        }

        public async Task<(bool Success, string Message)> ChangePasswordAsync(string oldPassword, string newPassword)
        {
            if (CurrentUser == null)
                return (false, "Bạn chưa đăng nhập.");

            if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 6)
                return (false, "Mật khẩu mới phải có ít nhất 6 ký tự.");

            const string selectQuery = """
                SELECT MatKhauHash
                FROM NguoiDung
                WHERE MaNguoiDung = @MaNguoiDung AND TrangThai = 1
                """;

            var selectParams = new[]
            {
                new SqlParameter("@MaNguoiDung", CurrentUser.MaNguoiDung)
            };

            DataTable result = await _dbService.ExecuteQueryAsync(selectQuery, selectParams);
            if (result.Rows.Count == 0)
                return (false, "Không tìm thấy tài khoản.");

            string currentHash = result.Rows[0]["MatKhauHash"].ToString() ?? string.Empty;
            var verifyResult = _passwordHasher.VerifyHashedPassword(CurrentUser, currentHash, oldPassword);
            if (verifyResult == PasswordVerificationResult.Failed)
                return (false, "Mật khẩu hiện tại không đúng.");

            string newHash = _passwordHasher.HashPassword(CurrentUser, newPassword);
            await UpdatePasswordHashAsync(CurrentUser.MaNguoiDung, newHash);
            return (true, "Đổi mật khẩu thành công.");
        }

        public string HashPassword(Employee user, string password)
        {
            return _passwordHasher.HashPassword(user, password);
        }

        public static void Logout() => CurrentUser = null;
        
        private async Task UpdatePasswordHashAsync(int maNguoiDung, string newHash)
        {
            const string query = """
                UPDATE NguoiDung
                SET MatKhauHash = @MatKhauHash
                WHERE MaNguoiDung = @MaNguoiDung
                """;
            var parameters = new[]
            {
                new SqlParameter("@MatKhauHash", newHash),
                new SqlParameter("@MaNguoiDung", maNguoiDung)
            };
            await _dbService.ExecuteNonQueryAsync(query, parameters);
        }
    }
}
