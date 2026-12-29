using System.Configuration;
using System.Data.SqlClient;

namespace DAL
{
    internal static class DbHelper
    {
        public static string ConnectionString
        {
            get
            {
                var setting = ConfigurationManager.ConnectionStrings["SanBongConnection"];
                if (setting != null && !string.IsNullOrEmpty(setting.ConnectionString))
                    return setting.ConnectionString;

                return "Server=.;Database=QuanLySanBong;Integrated Security=True;";
            }
        }

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }
    }
}