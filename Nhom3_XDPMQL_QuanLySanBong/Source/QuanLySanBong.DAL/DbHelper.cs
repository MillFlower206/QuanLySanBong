using System.Data.SqlClient;

namespace QuanLySanBong.DAL
{
    public static class DbHelper
    {
        // Đổi Data Source=. thành tên SQL Server máy bạn nếu cần (vd: .\SQLEXPRESS)
        private static readonly string ConnectionString =
            @"Data Source=.;Initial Catalog=QuanLySanBong;Integrated Security=True;";

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }
    }
}