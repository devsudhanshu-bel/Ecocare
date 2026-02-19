const mongoose = require("mongoose");

const authConnection = mongoose.createConnection(process.env.AUTH_MONGODB_URI);
const dataConnection = mongoose.createConnection(process.env.DATA_MONGODB_URI);

authConnection.on("connected", () => console.log("Auth MongoDB Connected"));
dataConnection.on("connected", () => console.log("Data MongoDB Connected"));

authConnection.on("error", (err) =>
  console.error(`Auth DB Error: ${err.message}`),
);
dataConnection.on("error", (err) =>
  console.error(`Data DB Error: ${err.message}`),
);

const connectDB = async () => {
  try {
    await Promise.all([authConnection.asPromise(), dataConnection.asPromise()]);
  } catch (error) {
    console.error(`Database Connection Error: ${error.message}`);
    process.exit(1);
  }
};

module.exports = {
  connectDB,
  getAuthConnection: () => authConnection,
  getDataConnection: () => dataConnection,
};
