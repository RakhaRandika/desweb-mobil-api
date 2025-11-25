import express from "express";
import {
  lihatRiwayatPembelian,
  lihatTotalBelanjaPelanggan,
  melihatLaporanPenjualan,
  tampilkanLaporanPenjualan,
} from "../controllers/transaksiControllers.js";

const router = express.Router();

router.get("/riwayat/:id_user", lihatRiwayatPembelian);
router.get("/total-belanja/:id_user", lihatTotalBelanjaPelanggan);
router.get("/laporan", melihatLaporanPenjualan);
router.get("/laporan-view", tampilkanLaporanPenjualan);

export default router;
