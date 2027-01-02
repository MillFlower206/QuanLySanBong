using System;

namespace DTO
{
    public class PhieuDatSanDTO
    {
        public int MaPhieuDat { get; set; }
        public int MaSan { get; set; }
        public string TenKhachHang { get; set; }
        public string SoDienThoai { get; set; }
        public DateTime NgayDat { get; set; }
        public TimeSpan GioBatDau { get; set; }
        public TimeSpan GioKetThuc { get; set; }
        public decimal GiaThue { get; set; }
        public string TrangThai { get; set; }
        public string GhiChu { get; set; }

        public PhieuDatSanDTO()
        {
            TenKhachHang = string.Empty;
            SoDienThoai = string.Empty;
            NgayDat = DateTime.Today;
            TrangThai = string.Empty;
            GhiChu = string.Empty;
        }
    }
}