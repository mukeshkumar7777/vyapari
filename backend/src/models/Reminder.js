const mongoose = require("mongoose");

const reminderSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, "Please add a name"],
      trim: true,
    },
    amount: {
      type: Number,
      required: [true, "Please add an amount"],
    },
    type: {
      type: String,
      required: [true, "Please specify type (Credit/Debit)"],
      enum: ["Credit", "Debit"],
    },
    dueDate: {
      type: Date,
      required: [true, "Please add a due date"],
    },
  },
  {
    timestamps: true,
  }
);

reminderSchema.index({ dueDate: 1 });

module.exports = mongoose.model("Reminder", reminderSchema);
