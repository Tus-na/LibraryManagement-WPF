using System.Windows;
using LibraryManagement.ViewModels;

namespace LibraryManagement.Views
{
    public partial class LoginView : Window
    {
        public LoginView()
        {
            InitializeComponent();
            DataContextChanged += LoginView_DataContextChanged;
        }

        private void LoginView_DataContextChanged(object sender, DependencyPropertyChangedEventArgs e)
        {
            if (e.OldValue is LoginViewModel oldVm)
            {
                oldVm.LoginSucceeded = null;
            }

            if (e.NewValue is LoginViewModel newVm)
            {
                newVm.LoginSucceeded = () =>
                {
                    DialogResult = true;
                    Close();
                };
            }
        }

        private void LoginButton_Click(object sender, RoutedEventArgs e)
        {
            if (DataContext is LoginViewModel vm && vm.LoginCommand.CanExecute(PwdBox.Password))
            {
                vm.LoginCommand.Execute(PwdBox.Password);
            }
        }
    }
}