// Runs with no database: the repository is mocked, the course's pattern.
import { jest } from "@jest/globals";

jest.unstable_mockModule("../src/noteRepository.js", () => ({
  getAll: jest.fn(async () => [{ text: "first" }]),
  create: jest.fn(async (text) => ({ text })),
}));

const { listNotes, addNote } = await import("../src/noteService.js");

test("lists notes from the repository", async () => {
  expect(await listNotes()).toEqual([{ text: "first" }]);
});

test("trims and saves a note", async () => {
  expect(await addNote("  hi  ")).toEqual({ text: "hi" });
});

test("rejects an empty note", async () => {
  await expect(addNote("   ")).rejects.toThrow("required");
});
