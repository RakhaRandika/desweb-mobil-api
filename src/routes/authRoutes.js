import express from "express";
import {
  registerPelanggan,
  loginUser,
  getUserProfile,
} from "../controllers/authControllers.js";

import { verifyToken } from "../middleware/auth.js";

const router = express.Router();

router.post("/register", registerPelanggan);
router.post("/login", loginUser);

router.get("/profile", verifyToken, getUserProfile);

export default router;
