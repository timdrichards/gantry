import * as repo from "./noteRepository.js";

export async function listNotes() {
  return repo.getAll();
}

export async function addNote(text) {
  const trimmed = String(text ?? "").trim();
  if (!trimmed) throw new Error("Note text is required");
  return repo.create(trimmed);
}
