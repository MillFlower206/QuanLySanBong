using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using DTO;

namespace DAL
{
    public class SanBongDAL
    {
        private const string SpGetAll = "sp_SanBong_GetAll";
        private const string SpInsert = "sp_SanBong_Insert";
        private const string SpUpdate = "sp_SanBong_Update";
        private const string SpDelete = "sp_SanBong_Delete";

        public List<SanBongDTO> MapDataTableToList(DataTable dt)
        {
            var result = new List<SanBongDTO>();
            if (dt == null || dt.Rows.Count == 0)
                return result;

            foreach (DataRow row in dt.Rows)
            {
                var item = new SanBongDTO();
                item.MaSan = row["MaSan"] == DBNull.Value ? 0 : Convert.ToInt32(row["MaSan"]);
                item.TenSan = row["TenSan"] == DBNull.Value ? string.Empty : row["TenSan"].ToString();
                item.LoaiSan = row["LoaiSan"] == DBNull.Value ? string.Empty : row["LoaiSan"].ToString();
                item.GiaTheoGio = row["GiaTheoGio"] == DBNull.Value ? 0m : Convert.ToDecimal(row["GiaTheoGio"]);
                item.TrangThai = row["TrangThai"] == DBNull.Value ? string.Empty : row["TrangThai"].ToString();

                if (dt.Columns.Contains("MoTa") && row["MoTa"] != DBNull.Value)
                    item.MoTa = row["MoTa"].ToString();
                else
                    item.MoTa = string.Empty;

                result.Add(item);
            }

            return result;
        }

        public List<SanBongDTO> GetAll()
        {
            var dt = new DataTable();

            using (var conn = DbHelper.GetConnection())
            using (var cmd = new SqlCommand(SpGetAll, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                using (var adapter = new SqlDataAdapter(cmd))
                {
                    conn.Open();
                    adapter.Fill(dt);
                }
            }

            return MapDataTableToList(dt);
        }

        public bool Insert(SanBongDTO sb)
        {
            if (sb == null) throw new ArgumentNullException("sb");

            using (var conn = DbHelper.GetConnection())
            using (var cmd = new SqlCommand(SpInsert, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@TenSan", SqlDbType.NVarChar, 100).Value = sb.TenSan ?? string.Empty;
                cmd.Parameters.Add("@LoaiSan", SqlDbType.NVarChar, 50).Value = sb.LoaiSan ?? string.Empty;

                var pGia = cmd.Parameters.Add("@GiaTheoGio", SqlDbType.Decimal);
                pGia.Precision = 18;
                pGia.Scale = 2;
                pGia.Value = sb.GiaTheoGio;

                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = sb.TrangThai ?? string.Empty;
                cmd.Parameters.Add("@MoTa", SqlDbType.NVarChar, 255).Value =
                    string.IsNullOrEmpty(sb.MoTa) ? (object)DBNull.Value : sb.MoTa;

                conn.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }

        public bool Update(SanBongDTO sb)
        {
            if (sb == null) throw new ArgumentNullException("sb");

            using (var conn = DbHelper.GetConnection())
            using (var cmd = new SqlCommand(SpUpdate, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@MaSan", SqlDbType.Int).Value = sb.MaSan;
                cmd.Parameters.Add("@TenSan", SqlDbType.NVarChar, 100).Value = sb.TenSan ?? string.Empty;
                cmd.Parameters.Add("@LoaiSan", SqlDbType.NVarChar, 50).Value = sb.LoaiSan ?? string.Empty;

                var pGia = cmd.Parameters.Add("@GiaTheoGio", SqlDbType.Decimal);
                pGia.Precision = 18;
                pGia.Scale = 2;
                pGia.Value = sb.GiaTheoGio;

                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = sb.TrangThai ?? string.Empty;
                cmd.Parameters.Add("@MoTa", SqlDbType.NVarChar, 255).Value =
                    string.IsNullOrEmpty(sb.MoTa) ? (object)DBNull.Value : sb.MoTa;

                conn.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }

        public bool Delete(int maSan)
        {
            using (var conn = DbHelper.GetConnection())
            using (var cmd = new SqlCommand(SpDelete, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@MaSan", SqlDbType.Int).Value = maSan;

                conn.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }
    }
}