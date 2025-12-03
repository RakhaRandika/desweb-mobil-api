import jwt from "jsonwebtoken";

const JWT_SECRET = process.env.JWT_SECRET || "your_secret_key_here";

// Middleware untuk verifikasi token
export const verifyToken = (req, res, next) => {
  const token = req.headers.authorization?.split(" ")[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: "Token tidak ditemukan. Silakan login!",
    });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: "Token tidak valid atau expired!",
    });
  }
};

// Middleware untuk cek role Admin
export const isAdmin = (req, res, next) => {
  if (req.user.role !== "Admin") {
    return res.status(403).json({
      success: false,
      message: "Akses ditolak! Hanya Admin yang diizinkan.",
    });
  }
  next();
};

// Middleware untuk cek role Pemilik
export const isPemilik = (req, res, next) => {
  if (req.user.role !== "Pemilik") {
    return res.status(403).json({
      success: false,
      message: "Akses ditolak! Hanya Pemilik yang diizinkan.",
    });
  }
  next();
};

// Middleware untuk cek role Pelanggan
export const isPelanggan = (req, res, next) => {
  if (req.user.role !== "Pelanggan") {
    return res.status(403).json({
      success: false,
      message: "Akses ditolak! Hanya Pelanggan yang diizinkan.",
    });
  }
  next();
};

// Middleware untuk cek role Admin atau Pemilik
export const isAdminOrPemilik = (req, res, next) => {
  if (req.user.role !== "Admin" && req.user.role !== "Pemilik") {
    return res.status(403).json({
      success: false,
      message: "Akses ditolak! Hanya Admin atau Pemilik yang diizinkan.",
    });
  }
  next();
};
