namespace MauiApp_9;

public partial class MainPage : ContentPage
{
    int count = 0;

    public MainPage()
    {
        InitializeComponent();
    }

    private void OnCounterClicked(object sender, EventArgs e)
    {
        count += 10;
        CounterLabel.Text = count.ToString();
    }
}