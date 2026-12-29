using System.Data;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data.SqlClient;
using System.Configuration;
namespace QLSanBong.DAL
{
    public class DataProvider
    {
        // Lấy chuỗi kết nối từ App.config
        private static string connectionString =
            ConfigurationManager.ConnectionStrings["QanLySanBong"].ConnectionString;

        // Tạo kết nối SQL Server
        public static SqlConnection GetConnection()
        {
            return new SqlConnection(connectionString);
        }

        // Lấy dữ liệu từ SQL Server
        public static DataTable ExecuteQuery(
            string tenThuTuc,
            params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();

            using (SqlConnection conn = GetConnection())
            {
                using (SqlCommand cmd = new SqlCommand(tenThuTuc, conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }

                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        adapter.Fill(dt);
                    }
                }
            }

            return dt;
        }

        // Thêm, sửa, xóa dữ liệu
        public static int ExecuteNonQuery(
            string tenThuTuc,
            params SqlParameter[] parameters)
        {
            using (SqlConnection conn = GetConnection())
            {
                using (SqlCommand cmd = new SqlCommand(tenThuTuc, conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }

                    conn.Open();

                    return cmd.ExecuteNonQuery();
                }
            }
        }

        // Lấy một giá trị duy nhất
        public static object ExecuteScalar(
            string tenThuTuc,
            params SqlParameter[] parameters)
        {
            using (SqlConnection conn = GetConnection())
            {
                using (SqlCommand cmd = new SqlCommand(tenThuTuc, conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }

                    conn.Open();

                    return cmd.ExecuteScalar();
                }
            }
        }
    }
}
