# notes-app

A tiny Express + Mongoose + Jest app, laid out like a 326 team project
(routes, service, repository), to try the workspace on day one.

```
cd ~/project/examples/notes-app
cp .env.example .env
npm install
npm test            # passes with MongoDB stopped
dc-up mongo
npm start           # http://localhost:3000
POST localhost:3000/api/notes -d '{"text":"hello"}'
GET  localhost:3000/api/notes
```
