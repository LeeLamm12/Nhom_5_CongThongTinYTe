using System;
using System.Security.Cryptography;
using System.Text;

namespace WebsiteYTe.Code
{
    public static class Helper
    {
        public static DateTime Now { get { return DateTime.Now; } }
        public static DateTime Today { get { return DateTime.Today; } }

        public static string Hash(string salt, string password)
        {
            using (var sha = SHA256.Create())
                return BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(salt + password))).Replace("-", "");
        }

        public static string SafeScanPath(string path)
        {
            if (string.IsNullOrWhiteSpace(path) || path.Contains("..") || path.Contains("\\"))
                return "~/Content/image-placeholder.svg";
            if (path.StartsWith("~/Uploads/xray/", StringComparison.OrdinalIgnoreCase) || IsSampleScanPath(path))
                return path;
            return "~/Content/image-placeholder.svg";
        }

        public static bool IsSampleScanPath(string path)
        {
            return !string.IsNullOrWhiteSpace(path)
                && !path.Contains("..")
                && !path.Contains("\\")
                && (path.StartsWith("~/Uploads/mau_", StringComparison.OrdinalIgnoreCase)
                    || path.StartsWith("~/Uploads/X-Ray", StringComparison.OrdinalIgnoreCase));
        }
    }
}
