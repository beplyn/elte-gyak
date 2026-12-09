namespace LegnagyobbElorejelzesekAtlaga;

class Program
{
    static int[,] data = null!;
    static int m = 0;

    static void Beolv2(int n)
    {
        for (int i = 0; i < n; i++)
        {
            string[] sor = Console.ReadLine()!.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            for (int j = 0; j < m; j++)
            {
                int.TryParse(sor[j], out data[i, j]);
            }
        }
    }

    static void Beolv1(out int n, out int m, out int k)
    {
        string[] sor = Console.ReadLine()!.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        int.TryParse(sor[0], out n);
        int.TryParse(sor[1], out m);
        int.TryParse(sor[2], out k);
    }

    static double Atlag(int x)
    {
        int osszeg = 0;
        for (int i = 0; i < m; i++)
            osszeg += data[x, i];

        return (double)osszeg / m;
    }

    static void Main(string[] args)
    {
        int n, k;
        Beolv1(out n, out m, out k);

        data = new int[n, m];
        Beolv2(n);

        int telepules = 0;
        for (int i = 1; i < n; i++)
            if (Atlag(i) > Atlag(telepules))
                telepules = i;

        Console.WriteLine(telepules + 1);
    }
}
