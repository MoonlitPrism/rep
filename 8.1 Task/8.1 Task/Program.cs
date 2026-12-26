using System;
using System.Text;
class Program
{
    static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;
        int a = 10;
        int b = 30;
        a = 8;
        a += 3;
        int c = a + b;

        bool c_a = (c == a);
        Console.WriteLine($"c == a: {c_a}");

        bool c_0 = (c != 0);
        Console.WriteLine($"c != 0: {c_0}");

        bool a_b_10 = (a > 10) && (b > 10) && (c > 10);
        Console.WriteLine($"a, b, c > 10: {a_b_10}");

        bool any_10 = (a > 10) || (b > 10) || (c > 10);
        Console.WriteLine($"Хотя бы одна из a, b, c > 10: {any_10}");

        double h = Math.Pow(a, b);
        Console.WriteLine($"h = a^b = {h}");

        string t = "C# language";

        Console.WriteLine($"a = {a}, b = {b}, c = {c}, h = {h}, t = {t}");

        Console.WriteLine($"Тип a: {a.GetType()}");
        Console.WriteLine($"Тип b: {b.GetType()}");
        Console.WriteLine($"Тип c: {c.GetType()}");
        Console.WriteLine($"Тип h: {h.GetType()}");
        Console.WriteLine($"Тип t: {t.GetType()}");

        b -= 6;

        Console.WriteLine($"a = {a}, b = {b}, c = {c}, h = {h}, t = {t}");

        int absB = Math.Abs(b);
        Console.WriteLine($"Модуль b: {absB}");

        int integerPart = b / a;
        Console.WriteLine($"Целая часть от деления b на a: {integerPart}");

        double remainder = b % c;
        double roundedRemainder = Math.Round(remainder);
        Console.WriteLine($"Остаток от деления b на c (округлённый): {roundedRemainder}");
    }
}