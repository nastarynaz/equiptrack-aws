# Week 14 testing evidence

The [local run](local-week14.log) passed on 10 December 2026. A separate [browser run](local-ui.log) verified create, lookup, edit and deletion. The [browser screenshot](local-ui.png) shows the saved edit. The [AWS run](aws-week14.log) also passed on the Cloud9-managed EC2 host using source commit `2da9d4c`. See the [AWS infrastructure checks](aws-infra.log) and [authenticated Cloud9 preview](aws-preview.png). The demo was recorded on 10 December 2026. After recording, the Week 14 containers were taken down and the project EC2 instance reached [Stopped](aws-ec2-stopped.png). The earlier EquipTrack EC2 instance was already stopped during the inventory check. Project EBS volumes and ECR repositories remain pending deletion.

To reproduce the verification on the dedicated AWS EquipTrack stack:

```bash
mkdir -p evidence
set -o pipefail
bash scripts/verify-week14.sh http://127.0.0.1:8080 2>&1 | tee evidence/week14-verification.log
```

| Check | Evidence |
| --- | --- |
| Functionality | HTTP 200 for health and the CRUD smoke test output |
| Input validation | HTTP 400 for Boolean quantity, malformed JSON, and invalid UUID |
| Network exposure | Docker port bindings. Nginx binds to loopback, while Express and MySQL have no published host ports |
| Persistence | Matching MySQL volume and unchanged equipment UUID and JSON through Compose down/up |
| Failure and recovery | Health changes from 200 to 500, then back to 200 after MySQL starts. The saved record remains readable |
| Cloud infrastructure | Capture the deployment host, relevant security group rules and storage, alongside the AWS test output |
| Cleanup | Capture the final resource states after the demo recording and before ending the lab |

Label test outputs with their execution environment. Review logs and screenshots for secrets before sharing.
