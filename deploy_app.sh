#!/bin/bash -v
#set -e

echo 'if needed, downloading the hiv-somal app frontend and backend components'

# Clone if they don't exist yet, otherwise pull in parallel
#[ ! -d "frontend" ] && git clone git@github.com:org/frontend.git &
#[ ! -d "backend" ] && git clone git@github.com:org/backend.git &
[ ! -d "frontend" ] && git clone https://github.com/knowledgevis/hiv-somal-frontend.git 
[ ! -d "backend" ] && git clone https://github.com/curtislisle/hiv-somal-backend.git 


echo 'pulling any changes from the source repositories'
git -C hiv-somal-frontend pull 
git -C hiv-somal-backend pull 


# Build and start containers
echo 'building the hiv-somal application'
# girder needs to build from its own directory
cd ./hiv-somal-backend
echo 'building backend'
sudo docker build -t hiv-somal-backend .
cd ../hiv-somal-frontend
echo 'building frontend'
sudo docker build -t hiv-somal-frontend .
echo 'starting containers'
sudo docker compose up  -d
