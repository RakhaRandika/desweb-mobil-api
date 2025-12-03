import express from "express";
import dotenv from "dotenv";
import authRoutes from "./routes/authRoutes.js";
import mobilRoutes from "./routes/mobilRoutes.js";
import transaksiRoutes from "./routes/transaksiRoutes.js";
import logAdminRoutes from "./routes/log_adminRoutes.js";

dotenv.config();

const app = express();
app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    message: "API Beli Mobil",
    endpoints: {
      auth: "/api/auth",
      mobil: "/api/mobil",
      transaksi: "/api/transaksi",
      logAdmin: "/api/log-admin",
    },
  });
});

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/api/auth", authRoutes);
app.use("/api/mobil", mobilRoutes);
app.use("/api/transaksi", transaksiRoutes);
app.use("/api/log-admin", logAdminRoutes);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
