using System;

namespace QuanLySanBong.DTO
{
    public class HoaDonDTO
    {
        public int MaHoaDon { get; set; }
        public int MaCTD { get; set; }
        public int MaTK { get; set; }
        public DateTime NgayThanhToan { get; set; }
        public decimal TienCocTru { get; set; }
        public string PhuongThucTT { get; set; }

        public HoaDonDTO()
        {
            NgayThanhToan = DateTime.Now;
            TienCocTru = 0m;
            PhuongThucTT = "Tiền mặt";
        }
    }
}
