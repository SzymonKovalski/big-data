# Big Data

## 🚀 Getting Started

### 1. Start Docker Containers

```bash
docker build -f Dockerfile.geofeed -t geofeed .
docker build -f Dockerfile.jupyter -t jupyter:pyspark-3.5.5 .
docker-compose up
```

This command will launch the necessary services for the project.
To enable location data collection, set STATE=collection in the geofeed service definition in docker-compose.yml

### 2. Connect to Jupyter

You can connect to the running Jupyter server using [Visual Studio Code's Jupyter integration](https://code.visualstudio.com/docs/datascience/jupyter-notebooks#_connect-to-a-remote-jupyter-server) or your preferred browser.

## 🌳 Project structure

```bash
│   .gitignore # Files to ignore
│   README.md # This file
│   docker-compose.yml # Docker configuration for cluster setup
│   Dockerfile.geofeed # Dockerfile for location data ingestion service
│   Dockerfile.jupyter # Dockerfile for Jupyter Notebook host
├───scripts # Notebooks
└───config # Cluster configuration files
```
