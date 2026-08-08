# test-frontend

React (Vite) app with a single form that submits a text value to [`test-backend`](../test-backend),
which stores it in PostgreSQL.

## Run

```bash
npm install
npm run dev
```

Open <http://localhost:5173>.

`test-backend` must be running on port 8080. Vite proxies `/api` to it, so the browser only ever
talks to `localhost:5173` and no CORS handling is needed in the browser.

## Configuration

| Variable | Default | Purpose |
| --- | --- | --- |
| `VITE_API_TARGET` | `http://localhost:8080` | Backend the dev-server proxy forwards `/api` to |

## Production build

```bash
npm run build     # outputs to dist/
npm run preview
```

Note that `npm run preview` serves the built assets only — it does not apply the dev-server proxy,
so point the app at the backend through your own reverse proxy when deploying.
