using NotesSurname.Models;

namespace NotesSurname.Views;

public partial class Notes : ContentPage
{
    private readonly Models.Note _model = new();

    public Notes()
    {
        InitializeComponent();
        BindingContext = _model;
        LoadNote();
    }

    private void LoadNote()
    {
        if (File.Exists(_model.FilePath))
            _model.Text = File.ReadAllText(_model.FilePath);
    }

    private void OnSaveClicked(object sender, EventArgs e)
    {
        File.WriteAllText(_model.FilePath, _model.Text);
        OutputLabel.Text = _model.Text;
    }

    private void OnDeleteClicked(object sender, EventArgs e)
    {
        if (File.Exists(_model.FilePath))
            File.Delete(_model.FilePath);

        _model.Text = string.Empty;
        OutputLabel.Text = string.Empty;
    }
}