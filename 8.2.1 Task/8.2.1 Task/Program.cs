using System;
using System.Linq;
using System.Text;

class Program
{
    static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        int a = 11, b = 24, c = 41;
        double h = Math.Pow(a, b);

        Console.Write("Введите in1: ");
        double in1 = double.Parse(Console.ReadLine());

        double[] vals = { a, b, c, h, in1 };
        double max = vals.Max();
        double min = vals.Min();
        Console.WriteLine($"Максимум: {max}");
        Console.WriteLine($"Минимум: {min}");

        Console.WriteLine("Двоичное представление:");
        foreach (var v in vals)
            Console.WriteLine($"{v} -> {Convert.ToString((long)v, 2)}");

        Console.WriteLine("Восьмеричное представление:");
        foreach (var v in vals)
            Console.WriteLine($"{v} -> {Convert.ToString((long)v, 8)}");

        double r = 18.947301;
        Console.WriteLine($"r = {Math.Round(r, 3)}");

        Console.Write("Введите два числа (a1 a2): ");
        string[] parts = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        double a1 = double.Parse(parts[0]);
        int a2 = int.Parse(parts[1]);
        double r_in = Math.Round(a1, a2);
        Console.WriteLine($"r_in = {r_in}");
    }
}