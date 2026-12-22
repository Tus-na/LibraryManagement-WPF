using System;
using System.Diagnostics;
using System.Threading.Tasks;
using System.Windows.Input;
using LibraryManagement.Commands;
using LibraryManagement.Services;

namespace LibraryManagement.ViewModels
{
    public class LoginViewModel : BaseViewModel
    {
        private readonly AuthService _authService;
        private string _username = string.Empty;
        private string _errorMessage = string.Empty;
        private bool _isBusy;

        public string Username
        {
            get => _username;
            set => SetProperty(ref _username, value);
        }

        public string ErrorMessage
        {
            get => _errorMessage;
            set => SetProperty(ref _errorMessage, value);
        }

        public bool IsBusy
        {
            get => _isBusy;
            set
            {
                if (SetProperty(ref _isBusy, value))
                {
                    CommandManager.InvalidateRequerySuggested();
                }
            }
        }

        public ICommand LoginCommand { get; }

        public Action? LoginSucceeded { get; set; }

        public LoginViewModel(AuthService authService)
        {
            _authService = authService ?? throw new ArgumentNullException(nameof(authService));
            LoginCommand = new AsyncRelayCommand(LoginAsync, _ => !IsBusy);
        }

        private async Task LoginAsync(object? parameter)
        {
            if (IsBusy) return;

            ErrorMessage = string.Empty;
            string password = parameter as string ?? string.Empty;

            if (string.IsNullOrWhiteSpace(Username) ||
                string.IsNullOrWhiteSpace(password))
            {
                ErrorMessage = "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.";
                return;
            }

            IsBusy = true;

            try
            {
                var user = await _authService.LoginAsync(Username.Trim(), password);
                if (user == null)
                {
                    ErrorMessage = "Tên đăng nhập hoặc mật khẩu không chính xác.";
                    return;
                }

                LoginSucceeded?.Invoke();
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"Login error: {ex}");
                ErrorMessage = "Không thể đăng nhập. Vui lòng thử lại.";
            }
            finally
            {
                IsBusy = false;
            }
        }
    }
}
