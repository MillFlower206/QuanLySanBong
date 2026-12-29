namespace QuanLySanBong.DTO
{
    public class BangGiaDTO
    {
        public int MaBangGia { get; set; }
        public int MaKhungGio { get; set; }
        public string LoaiNgay { get; set; }
        public decimal DonGia { get; set; }

        // Thuộc tính hiển thị khi thủ tục GetAll có JOIN với bảng KhungGio
        public string TenKhungGio { get; set; }
    }
}