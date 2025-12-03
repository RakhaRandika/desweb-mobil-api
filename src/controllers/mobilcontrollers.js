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

// POST - Tambah mobil
export const tambahMobil = async (req, res) => {
  const { id_user, merk, tipe, tahun, harga, deskripsi } = req.body;
  try {
    const [rows] = await pool.query("CALL tambah_mobil(?, ?, ?, ?, ?, ?)", [
      id_user,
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

// GET - Lihat daftar mobil tersedia
export const lihatMobilTersedia = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL lihat_daftar_mobil_tersedia()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// GET - Lihat detail mobil
export const lihatDetailMobil = async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_detail_mobil(?)", [id]);
    res.json(rows[0][0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// PUT - Update status mobil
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

export const updateMobil = async (req, res) => {
  const { id_mobil } = req.params;
  const { merk, tipe, tahun, harga, deskripsi, status_mobil } = req.body;

  try {
    const [rows] = await pool.query("CALL update_mobil(?, ?, ?, ?, ?, ?, ?)", [
      id_mobil,
      merk,
      tipe,
      tahun,
      harga,
      deskripsi,
      status_mobil,
    ]);

    res.json(rows[0][0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET - Lihat mobil pemilik
export const lihatMobilPemilik = async (req, res) => {
  const { id_user } = req.params;
  try {
    const [rows] = await pool.query("CALL lihat_mobil_pemilik(?)", [id_user]);
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// GET - Lihat mobil terjual
export const lihatMobilTerjual = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL melihat_daftar_mobil_terjual()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// DELETE - Hapus mobil
export const hapusMobil = async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query("CALL hapus_mobil(?)", [id]);
    res.json({ message: "Mobil berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
