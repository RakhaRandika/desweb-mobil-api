import express from "express";
import {
  membeliMobil,
  tambahMobil,
  lihatMobilTersedia,
  lihatDetailMobil,
  updateStatusMobil,
  lihatMobilPemilik,
  lihatMobilTerjual,
  hapusMobil,
  updateMobil,
} from "../controllers/mobilcontrollers.js";

const router = express.Router();

router.get("/tersedia", lihatMobilTersedia);
router.get("/detail/:id", lihatDetailMobil);
router.get("/terjual", lihatMobilTerjual);
router.get("/pemilik/:id_user", lihatMobilPemilik);
router.post("/membeli", membeliMobil);
router.post("/tambah", tambahMobil);
router.put("/status", updateStatusMobil);
router.put("/update/:id_mobil", updateMobil);
router.delete("/hapus/:id", hapusMobil);

export default router;
