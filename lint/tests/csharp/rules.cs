using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization.Formatters.Binary;
using System.Security.Cryptography;

public class RulesSample
{
    public void Deserialization()
    {
        // ruleid: insecure-binary-formatter
        var fmt = new BinaryFormatter();
        // ok: insecure-binary-formatter
        var obj = new object();
    }

    public void Crypto(Aes aes)
    {
        // ruleid: cipher-mode-ecb
        aes.Mode = CipherMode.ECB;
        // ok: cipher-mode-ecb
        aes.Mode = CipherMode.CBC;

        // ruleid: weak-hash-md5
        var h1 = MD5.Create();
        // ruleid: weak-hash-md5
        var h2 = SHA1.Create();
        // ok: weak-hash-md5
        var h3 = SHA256.Create();
    }

    public bool Checks(List<int> items, int a, int b)
    {
        // ruleid: self-comparison
        var same = a == a;
        // ok: self-comparison
        var diff = a == b;
        // ruleid: count-equals-zero
        var empty = items.Count() == 0;
        // ok: count-equals-zero
        var any = !items.Any();
        return same && diff && empty && any;
    }

    public void Exceptions()
    {
        try
        {
            Deserialization();
        }
        // ruleid: empty-catch-block
        catch (Exception ex) {}

        try
        {
            Deserialization();
        }
        // ok: empty-catch-block
        catch (Exception ex)
        {
            Console.WriteLine(ex);
        }
    }
}
