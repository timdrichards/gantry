// The only file that touches Mongoose.
import mongoose from "mongoose";

const Note = mongoose.model(
  "Note",
  new mongoose.Schema({ text: { type: String, required: true } }, { timestamps: true }),
);

export const getAll = () => Note.find().sort({ createdAt: -1 }).lean();
export const create = (text) => Note.create({ text });
