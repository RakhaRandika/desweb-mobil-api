import pool from "../../config/sql.js";

export const lihatRiwayatPembelian = async (req, res) => {
  const { id_user } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_riwayat_pembelian(?)", [
      id_user,
    ]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const lihatTotalBelanjaPelanggan = async (req, res) => {
  const { id_user } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_total_belanja_pelanggan(?)", [
      id_user,
    ]);
    res.json(rows[0][0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
export const melihatLaporanPenjualan = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL melihat_laporan_penjualan()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
export const tampilkanLaporanPenjualan = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL tampilkan_laporan_penjualan()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
