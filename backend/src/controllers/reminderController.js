const mongoose = require("mongoose");
const Reminder = require("../models/Reminder");

// @desc    Get all reminders
// @route   GET /api/reminders
// @access  Public
const getReminders = async (req, res) => {
  try {
    const reminders = await Reminder.find().sort({ dueDate: 1 });
    res.status(200).json(reminders);
  } catch (error) {
    console.error("Error fetching reminders:", error);
    res.status(500).json({ message: "Failed to fetch reminders", error: error.message });
  }
};

// @desc    Create a reminder
// @route   POST /api/reminders
// @access  Public
const createReminder = async (req, res) => {
  try {
    const { name, amount, type, dueDate } = req.body;

    if (!name || amount === undefined || !type || !dueDate) {
      return res.status(400).json({ message: "Please provide all required fields: name, amount, type, dueDate" });
    }

    const numAmount = Number(amount);
    if (isNaN(numAmount) || numAmount <= 0) {
      return res.status(400).json({ message: "Amount must be a positive number" });
    }

    if (!["Credit", "Debit"].includes(type)) {
      return res.status(400).json({ message: "Type must be either 'Credit' or 'Debit'" });
    }

    const parsedDueDate = new Date(dueDate);
    if (isNaN(parsedDueDate.getTime())) {
      return res.status(400).json({ message: "Invalid dueDate format" });
    }

    const reminder = await Reminder.create({
      name: name.trim(),
      amount: numAmount,
      type,
      dueDate: parsedDueDate,
    });

    res.status(201).json(reminder);
  } catch (error) {
    console.error("Error creating reminder:", error);
    res.status(400).json({ message: "Failed to create reminder", error: error.message });
  }
};

// @desc    Update a reminder
// @route   PUT /api/reminders/:id
// @access  Public
const updateReminder = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Invalid reminder ID format" });
    }

    const reminder = await Reminder.findById(id);
    if (!reminder) {
      return res.status(404).json({ message: "Reminder not found" });
    }

    const { name, amount, type, dueDate } = req.body;

    if (name !== undefined) reminder.name = name.trim();
    if (amount !== undefined) {
      const numAmount = Number(amount);
      if (isNaN(numAmount) || numAmount <= 0) {
        return res.status(400).json({ message: "Amount must be a positive number" });
      }
      reminder.amount = numAmount;
    }
    if (type !== undefined) {
      if (!["Credit", "Debit"].includes(type)) {
        return res.status(400).json({ message: "Type must be either 'Credit' or 'Debit'" });
      }
      reminder.type = type;
    }
    if (dueDate !== undefined) {
      const parsedDueDate = new Date(dueDate);
      if (isNaN(parsedDueDate.getTime())) {
        return res.status(400).json({ message: "Invalid dueDate format" });
      }
      reminder.dueDate = parsedDueDate;
    }

    const updated = await reminder.save();
    res.status(200).json(updated);
  } catch (error) {
    console.error("Error updating reminder:", error);
    res.status(400).json({ message: "Failed to update reminder", error: error.message });
  }
};

// @desc    Delete a reminder
// @route   DELETE /api/reminders/:id
// @access  Public
const deleteReminder = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Invalid reminder ID format" });
    }

    const reminder = await Reminder.findById(id);
    if (!reminder) {
      return res.status(404).json({ message: "Reminder not found" });
    }

    await reminder.deleteOne();
    res.status(200).json({ id, message: "Reminder removed successfully" });
  } catch (error) {
    console.error("Error deleting reminder:", error);
    res.status(500).json({ message: "Failed to delete reminder", error: error.message });
  }
};

module.exports = {
  getReminders,
  createReminder,
  updateReminder,
  deleteReminder,
};

