namespace VehicleRentalManagmentSystem.Global
{
    public static class clsDataViewFilter
    {
        // Escapes the two characters that break a DataView LIKE pattern, so text typed
        // into a filter box can never turn into invalid filter syntax.
        public static string EscapeLike(string Value)
        {
            if (string.IsNullOrEmpty(Value))
                return "";

            return Value.Replace("'", "''").Replace("[", "[[]");
        }
    }
}
