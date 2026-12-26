namespace NotesSurname.Models;
internal class Note
{
    public string Text { get; set; } = string.Empty;
    public string FilePath { get; set; } =
        Path.Combine(FileSystem.AppDataDirectory, "notes.txt");
}