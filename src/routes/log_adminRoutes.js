import express from "express";
import { lihatLogAktivitas } from "../controllers/log_adminControllers.js";

const router = express.Router();

router.get("/aktivitas", lihatLogAktivitas);

export default router;
