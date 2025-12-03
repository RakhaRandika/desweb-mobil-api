import pool from "../../config/sql.js";
import jwt from "jsonwebtoken";

const JWT_SECRET = process.env.JWT_SECRET || "your_secret_key_here";

export const registerPelanggan = async (req, res) => {
  const { name, email, password, no_telp, alamat } = req.body;
  try {
    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: "Nama, email, dan password wajib diisi!",
      });
    }
    const [rows] = await pool.query("CALL register_pelanggan(?, ?, ?, ?, ?)", [
      name,
      email,
      password,
      no_telp || null,
      alamat || null,
    ]);

    const result = rows[0][0];

    if (!result.success) {
      return res.status(400).json({
        success: false,
        message: result.pesan,
      });
    }

    const token = jwt.sign(
      {
        id_user: result.id_user,
        email: result.email,
        role: result.role,
      },
      JWT_SECRET,
      { expiresIn: "24h" }
    );

    res.status(201).json({
      success: true,
      message: result.pesan,
      data: {
        id_user: result.id_user,
        name: result.name,
        email: result.email,
        role: result.role,
      },
      token,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Terjadi kesalahan server",
      error: error.message,
    });
  }
};

// Login User (Admin, Pemilik, Pelanggan)
export const loginUser = async (req, res) => {
  const { email, password } = req.body;

  try {
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Email dan password wajib diisi!",
      });
    }

    const [rows] = await pool.query("CALL login_user(?, ?)", [email, password]);

    const result = rows[0][0];

    if (!result.success) {
      return res.status(401).json({
        success: false,
        message: result.pesan,
      });
    }

    const token = jwt.sign(
      {
        id_user: result.id_user,
        email: result.email,
        role: result.role,
      },
      JWT_SECRET,
      { expiresIn: "24h" }
    );

    res.json({
      success: true,
      message: result.pesan,
      data: {
        id_user: result.id_user,
        name: result.name,
        email: result.email,
        no_telp: result.no_telp,
        alamat: result.alamat,
        role: result.role,
      },
      token,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Terjadi kesalahan server",
      error: error.message,
    });
  }
};

export const getUserProfile = async (req, res) => {
  const { id_user } = req.user;

  try {
    const [rows] = await pool.query("CALL check_user_role(?)", [id_user]);

    if (rows[0].length === 0) {
      return res.status(404).json({
        success: false,
        message: "User tidak ditemukan",
      });
    }

    res.json({
      success: true,
      data: rows[0][0],
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Terjadi kesalahan server",
      error: error.message,
    });
  }
};
