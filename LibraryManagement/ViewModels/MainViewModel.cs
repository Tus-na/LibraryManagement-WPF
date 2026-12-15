using System.Windows.Input;
using LibraryManagement.Commands;

namespace LibraryManagement.ViewModels
{
    public class MainViewModel : BaseViewModel
    {
        private BaseViewModel _currentViewModel;
        public BaseViewModel CurrentViewModel
        {
            get => _currentViewModel;
            set => SetProperty(ref _currentViewModel, value);
        }

        public ICommand ShowDashboardCommand { get; }
        public ICommand ShowBooksCommand { get; }
        public ICommand ShowReadersCommand { get; }
        public ICommand ShowCardsCommand { get; }
        public ICommand ShowLoansCommand { get; }
        public ICommand ShowAccountsCommand { get; }

        public MainViewModel()
        {
            _currentViewModel = new DashboardViewModel();

            ShowDashboardCommand = new RelayCommand(_ => CurrentViewModel = new DashboardViewModel());
            ShowBooksCommand = new RelayCommand(_ => CurrentViewModel = new BooksViewModel());
            ShowReadersCommand = new RelayCommand(_ => CurrentViewModel = new ReadersViewModel());
            ShowCardsCommand = new RelayCommand(_ => CurrentViewModel = new CardsViewModel());
            ShowLoansCommand = new RelayCommand(_ => CurrentViewModel = new LoansViewModel());
            ShowAccountsCommand = new RelayCommand(_ => CurrentViewModel = new AccountsViewModel());
        }
    }
}