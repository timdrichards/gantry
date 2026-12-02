// Runs once, the first time 326-db starts a fresh database.
// The same setup as gantry's services/mongo/init/01-init.js.
db = db.getSiblingDB("devdb");

db.createCollection("users");
db.users.createIndex({ email: 1 }, { unique: true });
