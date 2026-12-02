import { app } from "./app.js";
import { connect } from "./db.js";

const port = process.env.PORT || 3000;

await connect();
app.listen(port, () => console.log(`Listening on http://localhost:${port}`));
