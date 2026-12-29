using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data.SqlClient;

namespace QLSanBong.DAL
{
    public class TestConnection
    {
        public static string KiemTraKetNoi()
        {
            try
            {
                using (SqlConnection conn = DataProvider.GetConnection())
                {
                    conn.Open();

                    return "Kết nối database QuanLySanBong thành công!";
                }
            }
            catch (Exception ex)
            {
                return "Kết nối thất bại: " + ex.Message;
            }
        }
    }
}