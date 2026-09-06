const mongoose = require("mongoose");

const connectDB = async () => {
  try {
    const uri = process.env.MONGODB_URI;
    if (!uri) {
      throw new Error("MONGODB_URI is not defined in environment variables");
    }

    const conn = await mongoose.connect(uri, {
      serverSelectionTimeoutMS: 5000,
    });

    console.log(`✅ MongoDB Connected Successfully: ${conn.connection.host}`);
    console.log(`📁 Database Name: ${conn.connection.name}`);
  } catch (error) {
    console.error(`❌ MongoDB Connection Error: ${error.message}`);
    if (error.message && error.message.includes("whitelist")) {
      console.error(
        "\n👉 ACTION REQUIRED: Add your IP to MongoDB Atlas Network Access.\n" +
        "1. Go to https://cloud.mongodb.com\n" +
        "2. Click 'Network Access' under Security\n" +
        "3. Click 'Add IP Address' -> Select 'Allow Access from Anywhere' (0.0.0.0/0) -> Confirm\n"
      );
    }
  }
};

mongoose.connection.on("disconnected", () => {
  console.warn("⚠️ MongoDB connection disconnected");
});

mongoose.connection.on("reconnected", () => {
  console.log("🔄 MongoDB reconnected");
});

module.exports = connectDB;

