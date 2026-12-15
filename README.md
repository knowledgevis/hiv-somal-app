Main compose file for the HIV-SOMAL Experiment Management App
NIAID IDSS-RTB
SOM (Standardized Organoid Modeling) Project

To install the app:

1. clone this repository
2. cd hiv-somal-app
3. create .env based on env.example and change user and password
4. chmod +x deploy_app.sh
5. ./deploy_app.sh

(the following should be executed automatically by the shell)
1. clone https://github.com/Knowledgevis/hiv-somal-frontend
2. clone https://github.com/curtislisle/hiv-somal_backend
3. sudo docker compose up

## MongoDB backups

The `mongo-backup` service runs daily at **03:00 UTC**. It uses Docker exec
to run `mongodump` inside the `mongodb` container with `GIRDER_MONGO_URI`
from `.env`, backing up the database selected by that URI.

Each compressed archive is first written to
`/tmp/hiv_somal_mongo_backup_<datetime>.archive.gz` inside `mongodb`.
After the dump succeeds, it is copied to `/mongo_backups` using a `.partial`
filename, then renamed when the copy completes. The temporary file is removed.
The backup directory is mounted from `/mnt/s3fs/mongo_backups` on the host.
Ensure the S3FS mount is available and this directory is writable before
starting the services.

Set `MONGO_BACKUP_COUNT` in `.env` to the number of completed archives to keep
(default: `5`). Retention runs only after a successful backup and removes the
oldest matching archives, leaving unrelated files untouched. A value of `0`
keeps no archives. Temporary files are cleaned up on ordinary failures.

The scheduler mounts the Docker socket to execute commands in `mongodb`;
this grants it host-level Docker privileges. Only use a trusted scheduler
image and backup script.

Apply configuration changes with `docker compose up -d`. To run a backup
immediately or inspect the scheduler logs:

```sh
docker compose exec mongo-backup sh /usr/local/bin/mongo-backup.sh
docker compose logs mongo-backup
```

