import express from "express";
import dotenv from "dotenv";
// import usersRoutes from "./routes/usersRoutes.js";
import mobilRoutes from "./routes/mobilRoutes.js";
// import rolesRoutes from "./routes/rolesRoutes.js";
// import userRolesRoutes from "./routes/user_rolesRoutes.js";
import transaksiRoutes from "./routes/transaksiRoutes.js";
import logAdminRoutes from "./routes/log_adminRoutes.js";

dotenv.config();

const app = express();
app.use(express.json());

// Root endpoint
app.get("/", (req, res) => {
  res.json({
    message: "Hello",
    subject: "Manajemen Basis Data",
  });
});

// app.use("/api/users", usersRoutes);
app.use("/api/mobil", mobilRoutes);
// app.use("/api/roles", rolesRoutes);
// app.use("/api/user-roles", userRolesRoutes);
app.use("/api/transaksi", transaksiRoutes);
app.use("/api/log-admin", logAdminRoutes);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
