import express from "express";
import {
  backupLogAdmin,
  lihatLogAktivitas,
} from "../controllers/log_adminControllers.js";

const router = express.Router();

router.post("/backup", backupLogAdmin);
router.get("/aktivitas", lihatLogAktivitas);

export default router;
