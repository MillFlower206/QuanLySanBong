using System;

namespace DTO
{
    public class HoaDonDTO
    {
        public int MaHoaDon { get; set; }
        public int MaPhieuDat { get; set; }
        public DateTime NgayLap { get; set; }
        public decimal TienSan { get; set; }
        public decimal PhuPhi { get; set; }
        public decimal GiamGia { get; set; }
        public decimal TongTien { get; set; }
        public string PhuongThucThanhToan { get; set; }
        public string TrangThai { get; set; }

        public HoaDonDTO()
        {
            NgayLap = DateTime.Now;
            PhuongThucThanhToan = string.Empty;
            TrangThai = string.Empty;
        }
    }
}