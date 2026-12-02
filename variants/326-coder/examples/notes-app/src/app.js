import express from "express";
import { listNotes, addNote } from "./noteService.js";

export const app = express();
app.use(express.json());

app.get("/", (req, res) => res.send("COMPSCI 326 notes app is running."));
app.get("/api/notes", async (req, res) => res.json(await listNotes()));
app.post("/api/notes", async (req, res) => {
  try {
    res.status(201).json(await addNote(req.body.text));
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});
