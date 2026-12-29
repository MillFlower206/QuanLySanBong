using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using QuanLySanBong.DTO;

namespace QuanLySanBong.DAL
{
    public class SanBongDAL
    {
        private const string SpGetAll = "usp_SanBong_GetAll";
        private const string SpInsert = "usp_SanBong_Insert";
        private const string SpUpdate = "usp_SanBong_Update";
        private const string SpDelete = "usp_SanBong_Delete";

        public List<SanBongDTO> MapDataTableToList(DataTable dt)
        {
            var result = new List<SanBongDTO>();
            if (dt == null || dt.Rows.Count == 0)
                return result;

            foreach (DataRow row in dt.Rows)
            {
                var item = new SanBongDTO
                {
                    MaSan = row["MaSan"] == DBNull.Value ? 0 : Convert.ToInt32(row["MaSan"]),
                    TenSan = row["TenSan"] == DBNull.Value ? string.Empty : row["TenSan"].ToString(),
                    LoaiSan = row["LoaiSan"] == DBNull.Value ? string.Empty : row["LoaiSan"].ToString(),
                    TrangThai = row["TrangThai"] == DBNull.Value ? string.Empty : row["TrangThai"].ToString(),
                    GhiChu = (dt.Columns.Contains("GhiChu") && row["GhiChu"] != DBNull.Value)
                        ? row["GhiChu"].ToString()
                        : string.Empty
                };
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
                cmd.Parameters.Add("@LoaiSan", SqlDbType.NVarChar, 50).Value = sb.LoaiSan ?? "Sân 5 người";
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = sb.TrangThai ?? "Hoạt động";
                cmd.Parameters.Add("@GhiChu", SqlDbType.NVarChar, 255).Value =
                    string.IsNullOrEmpty(sb.GhiChu) ? (object)DBNull.Value : sb.GhiChu;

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
                cmd.Parameters.Add("@LoaiSan", SqlDbType.NVarChar, 50).Value = sb.LoaiSan ?? "Sân 5 người";
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = sb.TrangThai ?? "Hoạt động";
                cmd.Parameters.Add("@GhiChu", SqlDbType.NVarChar, 255).Value =
                    string.IsNullOrEmpty(sb.GhiChu) ? (object)DBNull.Value : sb.GhiChu;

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
