using System;
using System.Security.Cryptography;
using System.Text;

namespace WebsiteYTe.Code
{
    public static class Helper
    {
        public static string Hash(string salt, string password)
        {
            using (var sha = SHA256.Create())
                return BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(salt + password))).Replace("-", "");
        }
    }
}
