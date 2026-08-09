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

## Deploy to AWS (EKS)

Infrastructure lives in [`../deploy-eks`](../deploy-eks); `03-frontend.yaml` in this repo is the
Kubernetes manifest (Deployment, Service, nginx ConfigMap).

```bash
cd ../deploy-eks && terraform output -raw ecr_login   # run the printed docker login
ECR=$(terraform output -raw ecr_frontend_url)

cd ../test-frontend
docker build --platform linux/amd64 -t $ECR:v1.0.0 .
docker push $ECR:v1.0.0

# point kustomization.yaml at that image, then apply with -k (not -f)
sed -i "s|newName: .*|newName: $ECR|" kustomization.yaml
kubectl apply -k .
```

The ECR URL lives only in `kustomization.yaml`; `03-frontend.yaml` carries the placeholder
`image: test-frontend`, rewritten by Kustomize's `images` transformer. **Apply with `-k`, not
`-f`** — `-f` skips the transformer and the pod fails with `ErrImagePull`. Preview the rendered
output with `kubectl kustomize .`.

Two things about the runtime image:

- It is based on `nginxinc/nginx-unprivileged`, which listens on **8080** as UID 101. The stock
  `nginx` image needs root to bind port 80 and will not start under the manifest's
  `runAsNonRoot: true`.
- **`vite.config.js`'s `server.proxy` does not apply in production** — it is a dev-server-only
  feature and never reaches the build output. In the cluster the ALB Ingress routes `/api` to the
  backend Service and everything else to this one, so the browser still sees a single origin and
  no CORS handling is needed.

`../deploy-eks/README.md` argues that a static build belongs on S3 + CloudFront rather than in a
pod; this path exists mainly to keep the whole stack visible in one cluster.
