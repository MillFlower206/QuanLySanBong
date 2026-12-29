using System.Data.SqlClient;

namespace QuanLySanBong.DAL
{
    public static class DbHelper
    {
        
        private static readonly string ConnectionString =
            @"Data Source=.;Initial Catalog=QuanLySanBong;Integrated Security=True;";

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }
    }
}
