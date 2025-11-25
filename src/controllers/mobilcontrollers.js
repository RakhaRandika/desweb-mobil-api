import pool from "../../config/sql.js";

// POST - Membeli mobil
export const membeliMobil = async (req, res) => {
  const { id_pelanggan, id_mobil, jumlah } = req.body;

  try {
    const [rows] = await pool.query("CALL membeli_mobil(?, ?, ?)", [
      id_pelanggan,
      id_mobil,
      jumlah,
    ]);

    res.json({
      message: rows[0][0].pesan,
      data: rows[0][0],
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// ...existing code...
export const tambahMobil = async (req, res) => {
  const { id_pemilik, merk, tipe, tahun, harga, deskripsi } = req.body;
  try {
    const [rows] = await pool.query("CALL tambah_mobil(?, ?, ?, ?, ?, ?)", [
      id_pemilik,
      merk,
      tipe,
      tahun,
      harga,
      deskripsi,
    ]);
    res.json({ message: "Mobil berhasil ditambahkan", data: rows[0] });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const lihatMobilTersedia = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL lihat_daftar_mobil_tersedia()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const lihatDetailMobil = async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_detail_mobil(?)", [id]);
    res.json(rows[0][0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const updateStatusMobil = async (req, res) => {
  const { id_mobil, status } = req.body;
  try {
    const [rows] = await pool.query("CALL update_status_mobil(?, ?)", [
      id_mobil,
      status,
    ]);
    res.json({ message: "Status mobil berhasil diupdate", data: rows[0] });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const lihatMobilPemilik = async (req, res) => {
  const { id_user } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_mobil_pemilik(?)", [id_user]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const lihatMobilTerjual = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL melihat_daftar_mobil_terjual()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

export const hapusMobil = async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query("CALL hapus_mobil(?)", [id]);
    res.json({ message: "Mobil berhasil dihapus", data: rows[0] });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
