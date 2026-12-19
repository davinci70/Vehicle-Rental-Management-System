using BusinessLayer;
using Microsoft.Win32;
using System;

namespace VehicleRentalManagmentSystem.Global
{
    public class clsGlobal
    {
        public static clsUsers CurrentUser;

        private const string RegistryValuePath = @"HKEY_CURRENT_USER\Software\VehicleRentalManagementSystem";
        private const string RegistrySubKey = @"Software\VehicleRentalManagementSystem";

        public static void RememberUsername(string Username)
        {
            try
            {
                Registry.SetValue(RegistryValuePath, "Username", Username ?? "", RegistryValueKind.String);

                // older versions of the application stored the password here in plain text,
                // so remove any value they left behind
                using (RegistryKey Key = Registry.CurrentUser.OpenSubKey(RegistrySubKey, true))
                {
                    if (Key != null && Key.GetValue("Password") != null)
                        Key.DeleteValue("Password", false);
                }
            }
            catch (Exception)
            {
                // remembering the username is only a convenience, it must never block sign-in
            }
        }

        public static string GetStoredUsername()
        {
            try
            {
                return Registry.GetValue(RegistryValuePath, "Username", null) as string;
            }
            catch (Exception)
            {
                return null;
            }
        }
    }
}
