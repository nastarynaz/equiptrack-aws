# Week 14 testing evidence

The [local run](local-week14.log) passed on 10 December 2026. A separate [browser run](local-ui.log) verified create, lookup, edit and deletion. The [browser screenshot](local-ui.png) shows the saved edit. The [AWS run](aws-week14.log) also passed on the Cloud9-managed EC2 host using source commit `2da9d4c`. See the [AWS infrastructure checks](aws-infra.log) and [authenticated Cloud9 preview](aws-preview.png). The demo was recorded on 10 December 2026 and published as an [unlisted video](https://youtu.be/HF8pxw7zOIU). Afterward, both EquipTrack Cloud9 environments and their managed EC2 instances were deleted, and the project ECR repositories were removed. The [AWS cleanup log](aws-cleanup.log) records the final console checks. No EquipTrack EBS volume or snapshot remained. The unrelated course `MonolithicAppServer` was left untouched.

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
| Cleanup | [AWS cleanup verification](aws-cleanup.log) |

Label test outputs with their execution environment. Review logs and screenshots for secrets before sharing.
