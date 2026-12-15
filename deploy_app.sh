#!/bin/bash
set -e

echo 'if needed, downloading the hiv-somal app frontend and backend components'

# Clone if they don't exist yet, otherwise pull in parallel
#[ ! -d "frontend" ] && git clone git@github.com:org/frontend.git &
#[ ! -d "backend" ] && git clone git@github.com:org/backend.git &
[ ! -d "frontend" ] && git clone https://github.com/knowledgevis/hiv-somal-frontend.git & 
[ ! -d "frontend" ] && git clone https://github.com/curtislisle/hiv-somal-backend.git & 

# wait until the downloads are finished
wait

echo 'pulling any changes from the source repositories'
git -C frontend pull &
git -C backend pull &

# wait for pulls to complete
wait

# Build and start containers
echo 'building and starting the hiv-somal application'
docker compose up --build -d
