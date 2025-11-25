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
} from "../controllers/mobilcontrollers.js";

const router = express.Router();

router.post("/membeli", membeliMobil);
router.post("/tambah", tambahMobil);
router.get("/tersedia", lihatMobilTersedia);
router.get("/terjual", lihatMobilTerjual);
router.get("/detail/:id", lihatDetailMobil);
router.get("/pemilik/:id_user", lihatMobilPemilik);
router.put("/status", updateStatusMobil);
router.delete("/hapus/:id", hapusMobil);

export default router;
