# EquipTrack architecture

[Open the architecture diagram](architecture.svg). Nginx serves the UI and proxies same-origin JSON requests to Express. Express connects to MySQL with the application database user and parameterized SQL. The frontend and API share the `edge` bridge. Only the API and MySQL join the internal `database` bridge. MySQL stores files in the `mysql-data` named volume.

## AWS deployment design

The project uses an AWS Academy Cloud9-managed EC2 instance and the provided VPC and subnet. Cloud9's authenticated IDE preview reaches Nginx on host loopback, port 8080. Express port 3000 and MySQL port 3306 stay inside Docker. The Cloud9-managed security group handles SSH. The EC2 host's storage backs the Docker named volume. Source is versioned in public GitHub, and the Week 14 procedure builds its images from source.

## Trade-offs

One EC2 host keeps the demo and deployment reproducible within the lab, with a single host as a failure point. MySQL on the host volume survives a Compose recreation and a database process outage. It requires separate backup and recovery planning for host or volume loss. A managed database could reduce administration and support independent recovery, with added service cost, network setup and lab permissions. The authenticated Cloud9 preview reduces public exposure and requires a lab session for live access.
