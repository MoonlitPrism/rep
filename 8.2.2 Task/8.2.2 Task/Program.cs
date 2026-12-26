using System.Text;

using System.Text;

class Program
{
    static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        Console.WriteLine("Введите информацию по 2 товарам:");

        int[] numbers = new int[2];
        double[] weights = new double[2];

        for (int i = 0; i < 2; i++)
        {
            Console.Write("Введите номер товара и его вес в граммах (через пробел): ");
            string[] p = Console.ReadLine().Split(' ', StringSplitOptions.RemoveEmptyEntries);
            numbers[i] = int.Parse(p[0]);
            weights[i] = double.Parse(p[1]);
            double kg = weights[i] / 1000.0;
            Console.WriteLine($"Товар номер {numbers[i]} весом {weights[i]} г ({kg} кг) поступил на склад");
        }

        double totalG = weights[0] + weights[1];
        double totalKg = totalG / 1000.0;
        Console.WriteLine($"На складе 2 товара (с номерами {numbers[0]}, {numbers[1]}) с общим весом {totalG} г ({totalKg} кг)");
    }
}