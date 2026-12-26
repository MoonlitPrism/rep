using NotesSurname.Models;

namespace NotesSurname.Views;

public partial class About : ContentPage
{
    private readonly Models.About _model = new();
    public About()
    {
        InitializeComponent();
        BindingContext = _model;
    }

    private async void OnOpenSiteClicked(object sender, EventArgs e)
    {
        await Launcher.Default.OpenAsync(_model.Url);
    }
}