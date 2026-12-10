# Deploy EquipTrack in AWS Academy

## Start the lab

Open the AWS Academy Workbench in Vocareum, start the lab, and follow the AWS link. Verify the Academy session and region `us-east-1`. Open the existing project environment `EquipTrack-SSH` in Cloud9. The Week 12 lab permitted this Cloud9-managed SSH environment and denied direct EC2 launch and Cloud9 SSM access. Check the current session before relying on those permissions.

## Build and start

Use an isolated folder for Week 14 on the project Cloud9 host. Docker Engine and Compose v2 must be available.

```bash
cd ~/environment
git clone --branch week14 https://github.com/nastarynaz/equiptrack-aws.git equiptrack-week14
cd equiptrack-week14
git rev-parse --short HEAD
bash scripts/run-stack.sh
docker compose ps
curl --fail --silent --show-error http://127.0.0.1:8080/health
```

If the folder already exists, run `git pull --ff-only` inside it before rebuilding. If another project stack occupies the port, choose a free loopback port, set `EQUIPTRACK_PORT` and use that port consistently in preview and test commands. Do not change the inbound security group to open the application port. Use the Cloud9 authenticated preview and the host terminal. The stack generates a local database password in the ignored `.env`.

## Save evidence

Follow the [testing evidence guide](../evidence/README.md). Record the branch commit, AWS region, instance status, verified access rules and associated storage. Save the logs outside AWS before cleanup. Keep AWS credential panels and secret environment files out of screenshots.

## Clean up after the demo recording

1. Confirm the video and evidence have been saved outside the lab. If retaining any project data, export it before deleting its volume.
2. In the project folder, use `docker compose down` to stop the stack. Use `docker compose down --volumes` only if the project data has been exported or can be discarded.
3. Review project-owned Cloud9 environments and associated EC2 instances, including any retained Week 12 resources. Delete confirmed disposable project environments and verify their managed instances terminate. Check whether any project EBS volumes or snapshots remain. Review any project ECR repositories and public IP allocations. Remove confirmed disposable resources with ongoing charges. Preserve resources provided by the course or used by other projects.
4. Save final Console evidence for the project resource states and end the Academy lab when no other coursework depends on its session.

## Cleanup performed for the Week 14 submission

On 10 December 2026 after recording, both project Cloud9 environments (`EquipTrack` and `EquipTrack-SSH`) were deleted. Their managed EC2 instances (`i-006068bc2468316bc` and `i-09a8e54e32b298e12`) reached `Terminated`. The `equiptrack-frontend` and `equiptrack-backend` ECR repositories were deleted. The EC2 Volumes console showed no remaining project volumes; the only volume in the region was attached to the unrelated course `MonolithicAppServer`. The Snapshots console showed no snapshots. See the [cleanup verification log](../evidence/aws-cleanup.log).
