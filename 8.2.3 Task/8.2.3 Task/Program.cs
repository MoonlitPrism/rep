using System;
using System.Globalization;
using System.Text;

class Program
{
    static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        double a = 34.5, b = 11.0;
        double per = 2 * (a + b);
        double area = a * b;

        Console.WriteLine($"Периметр: {per} м");
        Console.WriteLine($"Площадь: {area} м²");

        void PrintConversions(double s)
        {
            Console.WriteLine($"Площадь в см²: {s * 10000}");
            Console.WriteLine($"Площадь в сотках: {s * 0.01}");
            Console.WriteLine($"Площадь в га: {s * 0.0001}");
            Console.WriteLine($"Площадь в км²: {s * 1e-6}");
            Console.WriteLine($"Площадь в дюймах²: {s * 1550}");
            Console.WriteLine($"Площадь в футах²: {s * 10.76}");
            Console.WriteLine($"Площадь в акрах: {s * 0.000237}");
            Console.WriteLine($"Площадь в милях²: {s * 3.86e-7}");
        }

        PrintConversions(area);

        Console.Write("Введите длины сторон поля через пробел: ");
        string[] p = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        double x = double.Parse(p[0]);
        double y = double.Parse(p[1]);
        double per2 = 2 * (x + y);
        double area2 = x * y;
        Console.WriteLine($"Периметр: {per2} м");
        Console.WriteLine($"Площадь: {area2} м²");
        PrintConversions(area2);
    }
}