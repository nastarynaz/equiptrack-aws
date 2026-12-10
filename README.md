# EquipTrack · Cloud Computing Week 14

EquipTrack manages laboratory equipment. The browser creates, finds, updates and deletes records by UUID. Nginx serves the interface and proxies the Express API. MySQL stores records on a Docker named volume.

- [Architecture and trade-offs](docs/architecture.md)
- [AWS Academy deployment and cleanup](docs/deployment-plan.md)
- [Testing evidence and reproduction](evidence/README.md)

The Week 14 build ran on AWS Academy Cloud9-managed EC2 in `us-east-1`. The [AWS verification log](evidence/aws-week14.log) records passing CRUD, input and network checks, persistence, and recovery.

The 4:25 [Week 14 demo video](https://youtu.be/HF8pxw7zOIU) is available to anyone with its link. EquipTrack Cloud9 environments, managed EC2 instances and ECR repositories were removed after recording. See the [AWS cleanup verification](evidence/aws-cleanup.log).

## Local setup

Install Docker Engine with Docker Compose v2, OpenSSL, curl and Python 3. From the repository root, run:

```bash
bash scripts/run-stack.sh
```

Open `http://127.0.0.1:8080`. The startup script generates the database password into a Git-ignored `.env` on first run. Use `EQUIPTRACK_PORT` to override the host port. The Node.js dependency lockfile is in `backend-service/package-lock.json`. The Compose file defines the runtime dependencies, networks and persistent volume.

## API

| Method | Route | Successful response |
| --- | --- | --- |
| GET | `/health` | 200 and database reachability |
| POST | `/equipment` | 201 and the new record |
| GET | `/equipment/{id}` | 200 and the record |
| PUT | `/equipment/{id}` | 200 and the updated record |
| DELETE | `/equipment/{id}` | 204 with an empty body |

POST and PUT accept JSON with `name`, `category`, a non-negative integer `quantity`, and a `condition` of `Good`, `Damaged`, or `Maintenance`. Invalid input returns 400. A valid UUID for a missing item returns 404. The health endpoint returns 500 when the application cannot reach MySQL.

## Verification

```bash
bash scripts/smoke-test.sh http://127.0.0.1:8080
bash scripts/verify-week14.sh http://127.0.0.1:8080
```

Run the second command on a dedicated demo stack. It temporarily stops MySQL and recreates the Compose containers while retaining the named volume. It checks input validation, actual host port bindings, the same saved record across recreation, and health before, during and after a MySQL outage. It removes its temporary record.

For local cleanup, use `docker compose down` to retain the data volume. Use `docker compose down --volumes` after saving any needed records and evidence if the project volume should be deleted.
