import pool from "../../config/sql.js";

export const lihatLogAktivitas = async (req, res) => {
  try {
    const [rows] = await pool.query("CALL lihat_log_aktivitas()");
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// export const backupLogAdmin = async (req, res) => {
//   const { id_admin } = req.body;
//   try {
//     await pool.query("CALL backup_log_admin(?)", [id_admin]);
//     res.json({ message: "Backup log admin berhasil" });
//   } catch (error) {
//     res.status(500).json({ error: error.message });
//   }
// };
