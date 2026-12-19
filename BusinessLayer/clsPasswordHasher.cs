using System;
using System.Globalization;
using System.Security.Cryptography;

namespace BusinessLayer
{
    public static class clsPasswordHasher
    {
        // stored format: PBKDF2$SHA256$<iterations>$<salt base64>$<hash base64>
        private const string Scheme = "PBKDF2";
        private const string Algorithm = "SHA256";
        private const int Iterations = 100000;
        private const int SaltSize = 16;
        private const int HashSize = 32;

        public static bool IsHash(string Value)
        {
            if (string.IsNullOrEmpty(Value))
                return false;

            string[] Parts = Value.Split('$');

            if (Parts.Length != 5 || Parts[0] != Scheme || Parts[1] != Algorithm)
                return false;

            int IterationCount;
            if (!int.TryParse(Parts[2], NumberStyles.Integer, CultureInfo.InvariantCulture, out IterationCount) || IterationCount < 1000)
                return false;

            try
            {
                Convert.FromBase64String(Parts[3]);
                Convert.FromBase64String(Parts[4]);
            }
            catch (FormatException)
            {
                return false;
            }

            return true;
        }

        public static string Hash(string Password)
        {
            byte[] Salt = new byte[SaltSize];

            using (RandomNumberGenerator Rng = RandomNumberGenerator.Create())
                Rng.GetBytes(Salt);

            byte[] Hash = Derive(Password, Salt, Iterations);

            return string.Join("$", Scheme, Algorithm,
                Iterations.ToString(CultureInfo.InvariantCulture),
                Convert.ToBase64String(Salt),
                Convert.ToBase64String(Hash));
        }

        // Verifies a password against a stored value. Values that are not in the hashed
        // format are treated as plain text left over from older versions; NeedsRehash is
        // set so the caller can replace them with a hash.
        public static bool Verify(string Password, string StoredValue, out bool NeedsRehash)
        {
            NeedsRehash = false;

            if (string.IsNullOrEmpty(StoredValue))
                return false;

            Password = Password ?? string.Empty;

            if (!IsHash(StoredValue))
            {
                bool Matches = string.Equals(Password, StoredValue, StringComparison.Ordinal);
                NeedsRehash = Matches;
                return Matches;
            }

            string[] Parts = StoredValue.Split('$');
            int IterationCount = int.Parse(Parts[2], CultureInfo.InvariantCulture);
            byte[] Salt = Convert.FromBase64String(Parts[3]);
            byte[] Expected = Convert.FromBase64String(Parts[4]);
            byte[] Actual = Derive(Password, Salt, IterationCount);

            bool IsMatch = FixedTimeEquals(Expected, Actual);

            if (IsMatch && IterationCount < Iterations)
                NeedsRehash = true;

            return IsMatch;
        }

        private static byte[] Derive(string Password, byte[] Salt, int IterationCount)
        {
            using (Rfc2898DeriveBytes Pbkdf2 = new Rfc2898DeriveBytes(Password ?? string.Empty, Salt, IterationCount, HashAlgorithmName.SHA256))
                return Pbkdf2.GetBytes(HashSize);
        }

        private static bool FixedTimeEquals(byte[] Left, byte[] Right)
        {
            if (Left == null || Right == null || Left.Length != Right.Length)
                return false;

            int Difference = 0;

            for (int i = 0; i < Left.Length; i++)
                Difference |= Left[i] ^ Right[i];

            return Difference == 0;
        }
    }
}
